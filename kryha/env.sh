# SPDX-License-Identifier: GPL-2.0-only
src=$(dirname "$here")
root=$(dirname "$src")
out=$root/out/sm8635
jobs=${JOBS:-$(nproc)}
expected_release=6.1.194-Kryha-v1.0
if [[ ! -d "$src/arch/arm64/boot/dts/vendor/qcom" ]]; then
    echo "Run kryha/prepare.sh first to fetch the device trees." >&2
    exit 1
fi
export ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu-
export TARGET_PRODUCT=aospa_peridot TARGET_BOARD_PLATFORM=pineapple
export LOCALVERSION="" KBUILD_BUILD_VERSION=1 KBUILD_BUILD_USER=nobody KBUILD_BUILD_HOST=android-build
export KBUILD_BUILD_TIMESTAMP='Thu Dec 17 18:38:35 UTC 2026'
export TZ=UTC LC_ALL=C PYTHONHASHSEED=0 TMPDIR="$root/tmp"
unset BUILD_NUMBER
if [[ $(basename "$src") != sm8635 ]]; then
    echo "Clone the kernel into a directory named sm8635." >&2
    exit 1
fi
mkdir -p "$out" "$TMPDIR"
args=(-j"$jobs" O="$out" ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu-
      CLANG_TRIPLE=aarch64-linux-gnu- TARGET_PRODUCT="$TARGET_PRODUCT"
      TARGET_BOARD_PLATFORM="$TARGET_BOARD_PLATFORM" KCFLAGS="-ffile-prefix-map=$root=.")
if [[ -n ${DTC_EXT:-} ]]; then args+=(DTC_EXT="$DTC_EXT"); fi
if [[ -n ${KRYHA_PUBLIC_CERT:-} ]]; then
    mkdir -p "$out/certs"
    openssl x509 -in "$KRYHA_PUBLIC_CERT" -out "$out/certs/r5-public.pem"
    args+=(CONFIG_MODULE_SIG_KEY=certs/r5-public.pem)
fi
kernel_make() { make -C "$src" "${args[@]}" "$@"; }
