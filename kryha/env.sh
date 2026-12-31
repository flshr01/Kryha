# SPDX-License-Identifier: GPL-2.0-only
src=$(dirname "$here")
root=$(dirname "$src")
out=$root/out/sm8635
soc=$root/out/soc-repo
dt=$root/out/src-dt
expected_release=6.12.123-android16-7-Kryha-v2.0.2
export ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu-
export TARGET_PRODUCT=aospa_peridot TARGET_BOARD_PLATFORM=pineapple
export LOCALVERSION=-Kryha-v2.0.2 KBUILD_BUILD_VERSION=1
export KBUILD_BUILD_USER=nobody KBUILD_BUILD_HOST=android-build
export KBUILD_BUILD_TIMESTAMP='Tue Dec 29 17:05:22 UTC 2026'
export SOURCE_DATE_EPOCH=1798563922 TZ=UTC LC_ALL=C PYTHONHASHSEED=0
unset BUILD_NUMBER
mkdir -p "$out"
args=(-j"${JOBS:-$(nproc)}" O="$out" CONFIG_EXTRA_FIRMWARE_DIR="$here/firmware")
kernel_make() { make -C "$src" "${args[@]}" "$@"; }
