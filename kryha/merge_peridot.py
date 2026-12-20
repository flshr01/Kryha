#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-only
"""Feed the Lineage DT merger a checked, stable traversal of SM8635 techpacks."""
import hashlib
import importlib.util
from pathlib import Path

here = Path(__file__).resolve().parent
path = here / 'tools/merge_dtbs.py'
if hashlib.sha256(path.read_bytes()).hexdigest() != '72f0ae9714e00a98501b5dfd21af056e7bcb69c9541b7e9d61f8b895a6ce69e8':
    raise SystemExit('Unexpected Lineage merge_dtbs.py, review its parser first')
spec = importlib.util.spec_from_file_location('lineage_merge_dtbs', path)
merge = importlib.util.module_from_spec(spec)
spec.loader.exec_module(merge)


def ordered(folder):
    root = Path(folder)
    paths = {}
    for line in (here/'techpack.order').read_text().splitlines():
        sha, rel = line.split(maxsplit=1)
        if rel in paths or '..' in Path(rel).parts or Path(rel).is_absolute():
            raise SystemExit(f'Invalid DT path {rel}')
        paths[rel] = sha
    present = {str(p.relative_to(root)) for p in root.rglob('*') if p.suffix in ('.dtb', '.dtbo')}
    if len(paths) != 215 or set(paths) != present:
        raise SystemExit(f'SM8635 techpack set changed {present ^ set(paths)}')
    dtbs = []
    for rel, sha in paths.items():
        p = root/rel
        if hashlib.sha256(p.read_bytes()).hexdigest() != sha:
            raise SystemExit(f'Changed techpack {rel}')
        dt = merge.DeviceTree(str(p))
        dtbs.append((dt.list_props('/__symbols__'), dt.list_props('/__fixups__'), str(p)))
    graph = merge.create_adjacency(dtbs)
    order = merge.graphlib.TopologicalSorter(graph).static_order()
    return [merge.DeviceTree(f) for f in order if f]


if __name__ == '__main__':
    merge.parse_tech_dt_files = ordered
    merge.main()
