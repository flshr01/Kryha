#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd -P)
source "$here/env.sh"
[[ -s $out/Module.symvers && -s $soc/Kbuild ]] || {
    echo "Run kryha/prepare.sh and kryha/build.sh first." >&2
    exit 1
}
grep -Fxq "$expected_release" "$out/include/config/kernel.release"

build_modules() { kernel_make RESOLVE_BTFIDS_FLAGS=--fatal_warnings "$@" modules; }
flags=-fstrict-flex-arrays=1
wled=$soc/drivers/video/backlight
sym=$soc/Module.symvers
MAKEFILES="$here/notices.mk" build_modules M="$soc" CONFIG_SCHED_WALT=m KCFLAGS="$flags"
build_modules M="$wled" KCFLAGS="$flags" KBUILD_EXTRA_SYMBOLS="$sym"
build_modules M="$soc/vendor/wlan/qcacld-3.0" DYNAMIC_SINGLE_CHIP=qca6750 \
    WLAN_CTRL_NAME=wlan CONFIG_CNSS_OUT_OF_TREE=y CONFIG_IPA_OUT_OF_TREE=y \
    KCFLAGS="$flags -DCONFIG_SCHED_WALT_MODULE=1 -DCONFIG_SCHED_WALT_NR_CPUS=8 -DWALT_GET_CPU_TAKEN_SUPPORT -I$soc/include" \
    KBUILD_EXTRA_SYMBOLS="$sym"
build_modules M="$soc/qcom/opensource/camera-kernel" BOARD_PLATFORM=pineapple \
    KERNEL_ROOT="$src" KCFLAGS="$flags" KBUILD_EXTRA_SYMBOLS="$sym $wled/Module.symvers"
