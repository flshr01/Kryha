#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd -P)
source "$here/env.sh"
dtc=$out/scripts/dtc/dtc
[[ -x "$dtc" && -d "$dt/qcom" ]] || {
    echo "Run kryha/prepare.sh and kryha/build.sh first." >&2
    exit 1
}
for tool in cpp fdtget fdtput fdtoverlay fdtoverlaymerge ufdt_apply_overlay mkdtimg; do
    command -v "$tool" >/dev/null || { echo "Missing $tool" >&2; exit 1; }
done
work=$(mktemp -d "$root/out/dtbs.XXXXXXXX")
trap 'rm -r -- "$work"' EXIT
cd "$work"
mkdir base tech merged dts
cp -r "$dt/qcom" dts/
python3 - <<'PY'
from pathlib import Path
p=Path('dts/qcom/cliffs.dtsi')
s=p.read_text()
# Keep PAD27 as the electrical reference. The symbol muxes select CXO.
i=s.index('ufsphy_mem: ufsphy_mem@1d80000 {')
j=s.index('};',i)
phy=s[i:j]
assert phy.count('"tx_sym0_phy_clk";') == phy.count('<&ufs_phy_tx_symbol_0_clk>;') == 1
phy=phy.replace('"tx_sym0_phy_clk";','"tx_sym0_phy_clk", "h8_mux_parent";')
phy=phy.replace('<&ufs_phy_tx_symbol_0_clk>;','<&ufs_phy_tx_symbol_0_clk>, <&rpmhcc RPMH_CXO_CLK>;')
s=s[:i]+phy+s[j:]
# /soc is 1/1, SRAM is 2/2, the SCMI child starts at bus offset 0.
i=s.index('mmio_sram: mmio-sram@17D09400 {')
j=s.index('};',i)
ram=s[i:j]
reg='reg = <0x0 0x17D09400 0x0 0x400>;'
ranges='ranges = <0x0 0x0 0x0 0x17D09400 0x0 0x400>;'
assert ram.count(reg)==2 and ram.count(ranges)==1
ram=ram.replace(reg,'reg = <0x17d09400 0x400>;',1).replace(reg,'reg = <0 0 0 0x400>;')
ram=ram.replace(ranges,'ranges = <0 0 0x17d09400 0 0x400>;\n\t\tno-memory-wc;')
s=s[:i]+ram+s[j:]
node='qcom_cedev: qcedev@1de0000 {'
assert s.count(node)==1
before,after=s.split(node)
body=after.split('};',1)[0]
assert 'compatible = "qcom,qcedev"' in body and 'qcom,no-clk-gating' not in body
s=before+node+'\n\t\tqcom,no-clk-gating;'+after
# Peridot BAM: restore the complete 6.1 SM8635 4K register map on 6.12.
sps='qcom,sps {\n\t\tcompatible = "qcom,msm-sps-4k";\n\t\tqcom,pipe-attr-ee;'
assert s.count(sps)==1 and s.count('"qcom,msm-sps-4k"')==1
s=s.replace(sps,sps.replace('msm-sps-4k','msm-sps-v1_7-4k'),1)
for a,b in [
 ('cpufreq.default_governor=performance','cpufreq.default_governor=schedutil android_arch_task_struct_size=512'),
 ('rcupdate.rcu_expedited=1','rcupdate.rcu_expedited=1 rcupdate.rcu_normal_after_boot=1')]:
    assert s.count(a)==1
    s=s.replace(a,b)
# Derive EPSS ranges from this board rather than another Snapdragon's topology.
import re
mm=re.search(r'cpufreq_hw: qcom,cpufreq-hw [{]\s*compatible = "qcom,cpufreq-epss";\s*reg = ([^;]+);\s*reg-names = ([^;]+);',s)
assert mm and mm[1]=='<0x17d91000 0x1000>, <0x17d92000 0x1000>, <0x17d93000 0x1000>'
assert mm[2]=='"freq-domain0", "freq-domain1", "freq-domain2"'
assert re.findall(r'qcom,freq-domain = <&cpufreq_hw (\d+)>;',s)==list('00011112')
frag='''
	walt {
		#address-cells = <1>;
		#size-cells = <1>;
		ranges;

		cycle-counter@17d91000 {
			compatible = "qcom,epss";
			reg = %s;
			reg-names = %s;
		};
	};

''' % (mm[1],mm[2])
s=s[:mm.start()-1]+frag+s[mm.start()-1:]
# This module set has no Cliffs debug clock driver. Its unused measurement
# inputs otherwise hold five clock providers in fw_devlink sync_state.
s += '\n&debugcc { status = "disabled"; };\n'
p.write_text(s)
PY

compile() {
    local -a shim=()
    if [[ $1 == qcom/peridot-sm8635-overlay ]]; then
        shim=(-include "$here/peridot-pmic.h")
    fi
    mkdir -p "$(dirname "$2")"
    cpp -nostdinc -I"$soc/include" -I"$src/include" -I"$soc/vendor/audio/include" \
        -I"$soc/qcom/opensource/camera-kernel" -I"$soc/vendor/synx" -I"$work/dts" \
        -I"$dt" -I"$here/extra" "${shim[@]}" -undef -D__DTS__ -x assembler-with-cpp "dts/$1.dts" |
        "$dtc" -@ -I dts -O dtb -o "$2" 2>> "$root/out/dtc.log"
}
: > "$root/out/dtc.log"
for target in cliffs.dtb cliffs7.dtb peridot-sm8635-overlay.dtbo; do
    compile "qcom/${target%.*}" "base/$target"
done
while read -r _ rel; do
    compile "${rel%.*}" "tech/$rel"
done < "$here/techpack.order"
python3 -B "$here/merge_peridot.py" --base base --techpack tech --out merged --loglevel error
cd merged
overlays=(*.dtbo)
[[ ${#overlays[@]} == 2 ]]
for i in 0 1; do
    name=cliffs
    if ((i)); then name=cliffs7; fi
    ufdt_apply_overlay "$name.dtb" "${overlays[i]}" "../$name.ufdt.dtb"
    fdtoverlay -i "$name.dtb" -o "../$name.flat.dtb" "${overlays[i]}"
    for d in "../$name.flat.dtb" "../$name.ufdt.dtb"; do
        fdtget "$d" /chosen bootargs | grep -qw 'android_arch_task_struct_size=512'
        fdtget "$d" /chosen bootargs | grep -qw 'rcupdate.rcu_normal_after_boot=1'
        test "$(fdtget -t s "$d" /soc/qcom,sps compatible)" = qcom,msm-sps-v1_7-4k
        test "$(fdtget -t s "$d" /soc/clock-controller@0 status)" = disabled
        test "$(fdtget -t x "$d" /soc/walt/cycle-counter@17d91000 reg)" = "$(fdtget -t x "$d" /soc/qcom,cpufreq-hw reg)"
    done
done
mkdtimg create dtbo.raw.img --page_size=4096 "${overlays[@]}"
cat cliffs.dtb cliffs7.dtb >dtb
mkdir -p "$root/out/dtbs"
cp cliffs.dtb cliffs7.dtb dtb dtbo.raw.img "$root/out/dtbs/"
sha256sum cliffs.dtb cliffs7.dtb dtb dtbo.raw.img
cp dtbo.raw.img "$root/out/dtbs/dtbo.img"
cd "$root/out/dtbs"
avbtool add_hash_footer --image dtbo.img --partition_name dtbo --partition_size 25165824 \
    --hash_algorithm sha256 --salt 0bd8c4141d28cb1c12702e3aa2fcdaf1ed250a4b1275a7fe4050ac63f90e01b7 \
    --prop com.android.build.dtbo.fingerprint:POCO/aospa_peridot/peridot:17/CQ2A.261111.001-CP2A.260605.016/eng.nobody:user/release-keys
avbtool verify_image --image dtbo.img
