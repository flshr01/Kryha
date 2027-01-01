#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-only
"""Stage peridot kernel files in a new directory."""
import argparse
import hashlib
import json
from pathlib import Path
from shutil import copyfile, copytree
import subprocess
import tempfile

here = Path(__file__).resolve().parent
out = here.parents[1] / "out"
kernel = out / "sm8635"
soc = out / "soc-repo"
release = "6.12.123-android16-7-Kryha-v2.0.3"
release_patches = (
    "0062-peridot-usb-c-audio.patch",
    "0063-fsa4480-mux-lifetime-lpd.patch",
    "0064-usb-audio-qmi-stream-ownership.patch",
    "0065-icnss2-peridot-id.patch",
    "0066-pineapple-fs19xx.patch",
    "0067-usb-audio-release-sgt.patch",
    "0069-aw86927-quiet-regular-logs.patch",
    "0070-peridot-fs19xx-quin-tdm-s16.patch",
    "0071-peridot-kgsl-qos-max-freq-reset.patch",
    "0072-peridot-snd-event-fix-alloc-leaks.patch",
    "0073-peridot-fastrpc-quiet-success-logs.patch",
)
trees = {
    "": kernel,
    "soc.": soc,
    "camera.": soc / "qcom/opensource/camera-kernel",
    "wlan.": soc / "vendor/wlan/qcacld-3.0",
    "wled.": soc / "drivers/video/backlight",
}


def modules():
    found = {}
    for tree in trees.values():
        for name in (tree / "modules.order").read_text().splitlines():
            path = (tree / name).with_suffix(".ko")
            if path.name in found or not path.is_file():
                raise SystemExit(f"Duplicate or missing module {path}")
            found[path.name] = path
    return found


def stage_modules(dest, unsigned):
    plan = here / "modules"
    groups = json.loads((plan / "plan.json").read_text())
    selected = set().union(*groups.values())
    if len(selected) != 362 or sum(map(len, groups.values())) != 496:
        raise SystemExit("Unexpected module plan")
    built = modules()
    key = kernel / "certs/signing_key.pem"
    cert = kernel / "certs/signing_key.x509"
    copyfile(cert, dest / "module-public.der")
    copytree(plan, dest / "plan")
    with tempfile.TemporaryDirectory(dir=out) as tmp:
        for name in sorted(selected):
            path = Path(tmp) / name
            subprocess.run(["llvm-strip", "--strip-debug", "-o", path, built[name]], check=True)
            if b"vermagic=" + release.encode() + b" " not in path.read_bytes():
                raise SystemExit(f"Wrong vermagic in {name}")
            if not unsigned:
                subprocess.run([kernel / "scripts/sign-file", "sha256", key, cert, path], check=True)
        for part, names in groups.items():
            copytree(plan / part, dest / part)
            for name in names:
                copyfile(Path(tmp) / name, dest / part / name)


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path)
    parser.add_argument("--unsigned", action="store_true", help="Skip module signing")
    parser.add_argument("--rom", type=Path, help="Read Android.bp and kernel-headers from pineapple-kernel")
    args = parser.parse_args()
    version = kernel / "include/config/kernel.release"
    if version.read_text().strip() != release:
        raise SystemExit("Wrong kernel release")
    image = kernel / "arch/arm64/boot/Image"
    config = subprocess.check_output([here.parent / "scripts/extract-ikconfig", image])
    if config != (here / "peridot.config").read_bytes() or config != (kernel / ".config").read_bytes():
        raise SystemExit("Wrong kernel config")

    dest = args.destination
    dest.mkdir()
    copyfile(image, dest / "Image")
    copyfile(version, dest / "kernel.release")
    copyfile(kernel / "System.map", dest / "System.map")
    for name in (".config", "config", "ikconfig"):
        (dest / name).write_bytes(config)
    for prefix, tree in trees.items():
        copyfile(tree / "Module.symvers", dest / (prefix + "Module.symvers"))
    subprocess.run(["llvm-objcopy", "--dump-section", f".BTF={dest / 'vmlinux.btf'}",
                    kernel / "vmlinux", "/dev/null"], check=True)
    copytree(out / "dtbs", dest / "dtbs")
    (dest / "patches").mkdir()
    for name in release_patches:
        copyfile(here / "patches" / name, dest / "patches" / name)
    stage_modules(dest, args.unsigned)
    if args.rom:
        copyfile(args.rom / "Android.bp", dest / "Android.bp")
        copytree(args.rom / "kernel-headers", dest / "kernel-headers")
    files = sorted((p for p in dest.rglob("*") if p.is_file()), key=bytes)
    (dest / "SHA256SUMS").write_text("".join(f"{digest(p)}  ./{p.relative_to(dest)}\n" for p in files))
    print(f"Staged {len(files)} files under {dest}")


if __name__ == "__main__":
    main()
