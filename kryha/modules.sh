#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd -P)
source "$here/env.sh"

modules="$root/sm8635-modules"
stage="$root/out/staging"
[[ -d "$modules/qcom/opensource" && -s "$out/Module.symvers" ]] || {
    echo "Run kryha/prepare.sh and kryha/build.sh first." >&2
    exit 1
}
grep -Fxq "$expected_release" "$out/include/config/kernel.release"
kernel_make INSTALL_MOD_PATH="$stage" INSTALL_MOD_STRIP=1 modules_install

# Build providers before consumers that import their Module.symvers.
EXT_MODULES=(
    qcom/opensource/mmrm-driver
    qcom/opensource/mm-drivers/hw_fence
    qcom/opensource/mm-drivers/msm_ext_display
    qcom/opensource/mm-drivers/sync_fence
    qcom/opensource/securemsm-kernel
    qcom/opensource/audio-kernel
    qcom/opensource/synx-kernel
    qcom/opensource/camera-kernel
    qcom/opensource/datarmnet-ext/mem
    qcom/opensource/dataipa/drivers/platform/msm
    qcom/opensource/datarmnet/core
    qcom/opensource/datarmnet-ext/aps
    qcom/opensource/datarmnet-ext/offload
    qcom/opensource/datarmnet-ext/shs
    qcom/opensource/datarmnet-ext/perf
    qcom/opensource/datarmnet-ext/perf_tether
    qcom/opensource/datarmnet-ext/sch
    qcom/opensource/datarmnet-ext/wlan
    qcom/opensource/display-drivers/msm
    qcom/opensource/dsp-kernel
    qcom/opensource/eva-kernel
    qcom/opensource/video-driver
    qcom/opensource/graphics-kernel
    qcom/opensource/wlan/platform
    qcom/opensource/wlan/qcacld-3.0/.qca6750
    qcom/opensource/bt-kernel
    qcom/opensource/spu-kernel
    qcom/opensource/mm-sys-kernel/ubwcp
    qcom/opensource/touch-drivers
    nxp/opensource/driver
)

for mod in "${EXT_MODULES[@]}"; do
    echo "Building $mod"
    target=(-C "$modules/$mod" "${args[@]}" M="../sm8635-modules/$mod"
            KERNEL_SRC="$src" OUT_DIR="$out")
    make "${target[@]}"
    make "${target[@]}" INSTALL_MOD_PATH="$stage" INSTALL_MOD_STRIP=1 \
        KERNEL_UAPI_HEADERS_DIR="$out" modules_install
done
echo "Staged modules under $stage"
