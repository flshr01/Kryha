#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$here/../.." && pwd -P)

prepare_tree() {
    local name=$1 revision=$2 expected=$3
    local dir="$root/$name"
    shift 3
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
    if ! git -C "$dir" diff --cached --quiet; then
        echo "Staged changes in $name. Use a separate checkout." >&2
        return 1
    fi
    if git -C "$dir" diff --quiet; then
        git -C "$dir" apply --check --whitespace=error "$@"
        git -C "$dir" apply --whitespace=error "$@"
    fi
    git -C "$dir" diff --check
    # Compare tracked sources without staging anything in the user's index.
    local actual
    actual=$(
        cd "$dir"
        export GIT_INDEX_FILE="$scratch/index"
        git read-tree HEAD
        git add -u
        git write-tree
    )
    if [[ "$actual" != "$expected" ]]; then
        echo "$name differs from the release tree ($actual). Use a clean checkout." >&2
        return 1
    fi
    echo "$name $actual"
}

scratch=$(mktemp -d)
trap 'rm -r -- "$scratch"' EXIT

prepare_tree sm8635-devicetrees d4c946acbfe6d6dcf51e46d4f01df610bfb12ab9 \
    071be9c2f7c5619178d8a5f2f5169791b8de596b \
    "$here/patches/rcu-after-boot.patch" "$here/patches/gpu-corners-experimental.patch"
prepare_tree sm8635-modules 3f05dcf5fc90e38a2a8bc941ff1c5442e52038e6 \
    95440803f7023e48e422cd15a6fa895cdfef39a3 \
    "$here/patches/modules.patch" "$here/patches/peridot-rmnet1.patch" \
    "$here/patches/goodix-fw-errors-v2.patch"
