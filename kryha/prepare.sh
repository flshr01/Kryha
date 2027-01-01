#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail
export LC_ALL=C

here=$(cd "$(dirname "$0")" && pwd -P)
root=$(dirname "$(dirname "$here")")
vendor=$root/sm8635-vendor
soc=f778406c0e5379dc8491e2298767c47a30816488
dt=7a3f83e256a6f6bc30ebb59ab88dd26da78eb772
repo=https://github.com/redzrush101/android_kernel_xiaomi_sm8635
mkdir -p "$root/out"
cd "$root/out"
export GIT_CEILING_DIRECTORIES="$root"
if [[ -e soc-repo || -L soc-repo || -L src-dt ]]; then
    echo "Use a fresh output directory." >&2
    exit 1
fi

if [[ ! -e $vendor ]]; then
    git init --bare -q "$vendor"
    git -C "$vendor" fetch --depth=1 --no-tags "$repo.git" "$soc"
fi
if [[ ! -e src-dt ]]; then
    git init -q src-dt
    git -C src-dt fetch --depth=1 --no-tags "$repo-devicetrees.git" "$dt"
    git -C src-dt switch -q --detach "$dt"
fi
test "$(git -C src-dt rev-parse HEAD)" = "$dt"
test "$(git -C "$vendor" rev-parse "$soc:soc-repo")" = 6d9c22ea631d543ce57da03aa79c1fbe8483582c

check_sources() {
    local actual
    actual=$(find "$1" -name .git -prune -o -type f -print0 |
             sort -z | xargs -0 sha256sum | sha256sum)
    echo "$1 ${actual%% *}"
    [[ ${actual%% *} == "$2" ]] || { echo "Unexpected sources in $1" >&2; exit 1; }
}

check_sources src-dt 6e0c042822e0c29fee1a86d05a464c4bec1f56971ddaab7e8376605360079639
git -C "$vendor" archive "$soc" soc-repo | tar -xf -
cp -r "$here/ports/." soc-repo/
while read -r patch; do
    file=$here/patches/$patch
    echo "Applying $patch"
    git apply --check --whitespace=error-all "$file"
    git apply --whitespace=error-all "$file"
    git apply --reverse --check --whitespace=error-all "$file"
done < "$here/series"
check_sources soc-repo 9fe08dcc8225c6f53bd87c847e53d5fb7c2cca43301b5e73e8cb074722e02b97
check_sources src-dt c6f145e839169ef0c3a4bc27ccd7936225fba7eb3810bf561756221b2fb18c95
wlan=soc-repo/vendor/wlan/qcacld-3.0
test "$(readlink "$wlan/cmn")" = ../qca-wifi-host-cmn
test "$(readlink "$wlan/api")" = ../fw-api
test "$(readlink "$wlan/repo_paths.bzl")" = ../../../../kleaf/repo_paths.bzl
