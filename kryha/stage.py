#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-only
"""Stage peridot kernel artifacts in a new directory, without touching the ROM."""
import argparse
from pathlib import Path
import shutil
import subprocess
import tempfile

here = Path(__file__).resolve().parent
out = here.parents[1] / "out"
kernel = out / "sm8635"
release = "6.1.194-Kryha-v1.0"


def index_modules(names, modules, destinations):
    with tempfile.TemporaryDirectory(dir=out) as tmp:
        tree = Path(tmp) / "lib/modules" / release
        tree.mkdir(parents=True)
        for name in names:
            shutil.copyfile(modules[name], tree / name)
        (tree / "modules.order").write_text("".join(n + "\n" for n in sorted(names)))
        for name in ("modules.builtin", "modules.builtin.modinfo"):
            shutil.copyfile(kernel / name, tree / name)
        result = subprocess.run(["depmod", "-b", tmp, "-ae", "-F", kernel / "System.map", release],
                                capture_output=True, text=True, check=True)
        if result.stdout or result.stderr:
            raise SystemExit(result.stdout + result.stderr)
        for path in tree.glob("modules.*"):
            for dest in destinations:
                shutil.copyfile(path, dest / path.name)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path)
    parser.add_argument("--unsigned", action="store_true", help="Skip module signing for comparisons")
    args = parser.parse_args()
    if (kernel / "include/config/kernel.release").read_text().strip() != release:
        raise SystemExit("Wrong kernel release")
    modules = {}
    for path in (out / "staging/lib/modules" / release).rglob("*.ko"):
        if path.name in modules:
            raise SystemExit(f"Duplicate staged module {path.name}")
        modules[path.name] = path
    if len(modules) != 461:
        raise SystemExit("Expected 461 built modules")
    key = kernel / "certs/signing_key.pem"
    cert = kernel / "certs/signing_key.x509"
    if not args.unsigned:
        # Only sign with the local build key that matches the kernel.
        public = subprocess.check_output(["openssl", "pkey", "-in", key, "-pubout"])
        if public != subprocess.check_output(["openssl", "x509", "-inform", "DER",
                                             "-in", cert, "-pubkey", "-noout"]):
            raise SystemExit("Certificate and local signing key differ")
    dest = args.destination
    dest.mkdir()
    shutil.copyfile(kernel / "arch/arm64/boot/Image", dest / "Image")
    for name in ("System.map", "Module.symvers"):
        shutil.copyfile(kernel / name, dest / name)
    (dest / "dtbs").mkdir()
    for name in ("cliffs.dtb", "cliffs7.dtb", "dtbo.img"):
        shutil.copyfile(out / "dtbs" / name, dest / "dtbs" / name)

    selected = {}
    groups = {}
    for part, count in (("vendor_ramdisk", 308), ("vendor_dlkm", 282), ("system_dlkm", 60)):
        source = here / "modules" / part
        target = dest / part
        target.mkdir()
        for path in source.glob("modules.*"):
            shutil.copyfile(path, target / path.name)
        load = "modules.load.recovery" if part == "vendor_ramdisk" else "modules.load"
        names = (source / load).read_text().splitlines()
        if len(names) != count or len(set(names)) != count or not set(names) <= modules.keys():
            raise SystemExit(f"Invalid module list for {part}")
        groups[part] = names
        for name in names:
            path = target / name
            if name in selected:
                shutil.copyfile(selected[name], path)
                continue
            shutil.copyfile(modules[name], path)
            if not args.unsigned:
                subprocess.run([kernel / "scripts/sign-file", "sha256", key, cert, path], check=True)
            selected[name] = path
    if len(selected) != 447:
        raise SystemExit("Unexpected number of selected modules")
    index_modules(selected, selected, [dest / "vendor_ramdisk", dest / "vendor_dlkm"])
    index_modules(groups["system_dlkm"], selected, [dest / "system_dlkm"])


if __name__ == "__main__":
    main()
