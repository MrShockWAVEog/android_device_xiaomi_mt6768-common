#!/usr/bin/env python3
"""Build Leicam from the exact ROM inputs in the device and vendor trees."""
import argparse
import hashlib
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

from patch_vendor import patch


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--desktop-layout', action='store_true')
    parser.add_argument('--out', type=Path, default=Path.cwd())
    args = parser.parse_args()
    camera = Path(__file__).resolve().parent
    source = camera.parent / 'prebuilt/Leica67'
    root = camera.parent.parent
    files = {p.relative_to(camera / 'leicam').as_posix(): p
             for p in (camera / 'leicam').rglob('*') if p.is_file()}
    for line in (source / 'SHA256SUMS').read_text().splitlines():
        digest, name = line.split('  ', 1)
        path = source / name
        if hashlib.sha256(path.read_bytes()).hexdigest() != digest:
            raise ValueError(f'Unexpected ROM payload or missing LFS object: {name}')
        if name.endswith('.xml'):
            folder = 'permissions' if name.startswith('privapp-') else 'sysconfig'
            files[f'system/etc/{folder}/{name}'] = path
        else:
            files[f'system/priv-app/Leica6x/{name.replace("Leica67.apk", "Leica6x.apk")}'] = path
    for device, family in [('merlinx', 'merlin'), ('lancelot', 'lancelot')]:
        vendor = (root / f'proprietary_vendor_xiaomi_{device}' if args.desktop_layout
                  else root.parent.parent / 'vendor/xiaomi' / device)
        for lib in ['libmibokeh_mt6768.so', 'libarcsoft_supernight.so']:
            path = vendor / 'proprietary/vendor/lib64' / lib
            data = path.read_bytes()
            if patch(data, lib, family) != data:
                raise ValueError(f'Vendor camera fix required in {path}')
            folder = 'common' if lib.startswith('libmibokeh') else device
            files[f'engines/{folder}/{lib}'] = path
    args.out.mkdir(parents=True, exist_ok=True)
    output = args.out / 'Leicam 6.7 Mt6768 v2.0.12.zip'
    with ZipFile(output, 'w', ZIP_DEFLATED, compresslevel=1) as archive:
        for name, path in sorted(files.items()):
            archive.write(path, name)
    with ZipFile(output) as archive:
        bad = archive.testzip()
        if bad:
            raise ValueError(f'Corrupt ZIP entry: {bad}')
    print(output)


if __name__ == '__main__':
    main()
