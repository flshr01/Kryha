#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$here/../.." && pwd -P)

prepare_tree() {
    local name=$1 revision=$2
    local dir="$root/$name"
    shift 2
    if [[ ! -e "$dir" ]]; then
        git init -q "$dir"
        git -C "$dir" remote add origin "https://github.com/LineageOS/android_kernel_xiaomi_$name.git"
        git -C "$dir" fetch --depth=1 --no-tags origin "$revision"
        git -C "$dir" switch -q --detach "$revision"
    fi
    if [[ ! -d "$dir/.git" && ! -f "$dir/.git" ]] ||
       [[ $(git -C "$dir" rev-parse HEAD) != "$revision" ]]; then
        echo "Expected $name at $revision. Check $dir." >&2
        return 1
    fi
    if git -C "$dir" apply --reverse --check "$@" 2>/dev/null; then
        echo "$name is already patched"
        return
    fi
    if [[ -n $(git -C "$dir" status --porcelain --untracked-files=no) ]]; then
        echo "Local changes in $name. Use a separate checkout." >&2
        return 1
    fi
    git -C "$dir" apply --check --whitespace=error "$@"
    git -C "$dir" apply --whitespace=error "$@"
    git -C "$dir" diff --check
}

prepare_tree sm8635-devicetrees d4c946acbfe6d6dcf51e46d4f01df610bfb12ab9 \
    "$here/patches/rcu-after-boot.patch"
prepare_tree sm8635-modules 3f05dcf5fc90e38a2a8bc941ff1c5442e52038e6 \
    "$here/patches/modules.patch" "$here/patches/peridot-rmnet1.patch"
