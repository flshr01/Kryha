#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd -P)
source "$here/env.sh"
kernel_make rustavailable
cp "$here/peridot.config" "$out/.config"
kernel_make olddefconfig prepare
cmp "$here/peridot.config" "$out/.config"
grep -Fxq "$expected_release" "$out/include/config/kernel.release"
kernel_make Image modules
cmp "$here/peridot.config" "$out/.config"
grep -Fx "$expected_release" "$out/include/config/kernel.release"
