#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd -P)
root=$(dirname "$(dirname "$here")")
cd "$root"
dtc="$root/out/sm8635/scripts/dtc/dtc"
[[ -x "$dtc" ]] || { echo "Run kryha/build.sh first." >&2; exit 1; }
export PYTHONHASHSEED=0 LC_ALL=C
for tool in cpp fdtget fdtput fdtoverlay fdtoverlaymerge ufdt_apply_overlay mkdtimg; do
    command -v "$tool" >/dev/null || { echo "Missing $tool" >&2; exit 1; }
done
mkdir -p out/dtbs
work=$(mktemp -d "$root/out/dtbs.XXXXXXXX")
trap 'rm -r -- "$work"' EXIT
mkdir "$work"/{base,tech,merged}
qcom=sm8635-modules/qcom/opensource
compile() {
    mkdir -p "$(dirname "$2")"
    cpp -nostdinc -I sm8635/include -I "$qcom/audio-kernel/include" \
        -I "$qcom/camera-kernel" -I "$qcom/synx-kernel" -I sm8635-devicetrees \
        -undef -D__DTS__ -x assembler-with-cpp "sm8635-devicetrees/$1.dts" |
        "$dtc" -@ -q -q -q -I dts -O dtb -o "$2"
}
for target in cliffs.dtb cliffs7.dtb peridot-sm8635-overlay.dtbo; do
    compile "qcom/${target%.*}" "$work/base/$target"
done
while read -r _ rel; do
    compile "${rel%.*}" "$work/tech/$rel"
done < "$here/techpack.order"

# Use the release directory names for deterministic overlay sorting.
cd "$work"
python3 -B "$here/merge_peridot.py" --base base --techpack tech --out merged --loglevel error
cd merged
overlays=(*.dtbo)
[[ ${#overlays[@]} == 2 ]]
for i in 0 1; do
    soc=cliffs
    if ((i)); then soc=cliffs7; fi
    fdtget "$soc.dtb" /chosen bootargs | grep -qw 'rcupdate.rcu_normal_after_boot=1'
    ufdt_apply_overlay "$soc.dtb" "${overlays[i]}" /dev/null
done
mkdtimg create dtbo.img --page_size=4096 "${overlays[@]}"
cp cliffs.dtb cliffs7.dtb dtbo.img "$root/out/dtbs/"
sha256sum cliffs.dtb cliffs7.dtb dtbo.img
