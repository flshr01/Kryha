#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd -P)
source "$here/env.sh"

kernel_make gki_defconfig
for config in "$src"/arch/arm64/configs/vendor/{pineapple,peridot}_GKI.config "$here/peridot.config"; do
    (cd "$out" && "$src/scripts/kconfig/merge_config.sh" -m -O "$out" "$out/.config" "$config")
    kernel_make olddefconfig
done
for setting in QCOM_RUN_QUEUE_STATS=m SCHED_WALT=m MODULE_SIG_SHA256=y MODULE_SIG_PROTECT=y \
               RCU_NOCB_CPU=y RCU_LAZY=y CFI_CLANG=y MODVERSIONS=y; do
    grep -Fxq "CONFIG_$setting" "$out/.config" || { echo "Missing $setting" >&2; exit 1; }
done
grep -Fxq '# CONFIG_RCU_LAZY_DEFAULT_OFF is not set' "$out/.config"
kernel_make Image dtbs modules
grep -Fxq "$expected_release" "$out/include/config/kernel.release"
cat "$out/include/config/kernel.release"
