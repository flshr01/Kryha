#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd -P)
source "$here/env.sh"

if [[ -e "$src/.scmversion" ]]; then
    grep -Fxq -- '-Kryha-v1.0' "$src/.scmversion" || {
        echo "Unexpected .scmversion, use a clean checkout." >&2
        exit 1
    }
else
    printf '%s\n' '-Kryha-v1.0' > "$src/.scmversion"
fi
cp "$here/peridot.config" "$out/.config"
kernel_make olddefconfig prepare
cmp "$here/peridot.config" "$out/.config"
grep -Fxq "$expected_release" "$out/include/config/kernel.release"
# The release was built from this patched kernel snapshot.
kernel_make module_scmversion=gb7661cafc56c-dirty Image modules
cmp "$here/peridot.config" "$out/.config"
grep -Fx "$expected_release" "$out/include/config/kernel.release"
