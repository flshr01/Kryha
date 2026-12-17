# SPDX-License-Identifier: GPL-2.0-only
src=$(dirname "$here")
root=$(dirname "$src")
out=$root/out/sm8635
jobs=${JOBS:-$(nproc)}
suffix=$(sed -n 's/^CONFIG_LOCALVERSION="\(.*\)"$/\1/p' "$here/peridot.config")
expected_release="6.1.194${suffix:?Missing CONFIG_LOCALVERSION}"
if [[ ! -d "$src/arch/arm64/boot/dts/vendor/qcom" ]]; then
    echo "Run kryha/prepare.sh first to fetch the device trees." >&2
    exit 1
fi
export ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu-
export TARGET_PRODUCT=aospa_peridot TARGET_BOARD_PLATFORM=pineapple
export LOCALVERSION="" KBUILD_BUILD_VERSION=1 KBUILD_BUILD_USER=flshr01 KBUILD_BUILD_HOST=kryha
export TZ=UTC LC_ALL=C
unset BUILD_NUMBER
if [[ $(basename "$src") != sm8635 ]]; then
    echo "Clone the kernel into a directory named sm8635." >&2
    exit 1
fi
mkdir -p "$out"
args=(-j"$jobs" O="$out" ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu-
      CLANG_TRIPLE=aarch64-linux-gnu- TARGET_PRODUCT="$TARGET_PRODUCT"
      TARGET_BOARD_PLATFORM="$TARGET_BOARD_PLATFORM" KCFLAGS="-ffile-prefix-map=$root=.")
if [[ -n ${DTC_EXT:-} ]]; then args+=(DTC_EXT="$DTC_EXT"); fi
kernel_make() { make -C "$src" "${args[@]}" "$@"; }
