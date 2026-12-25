#!/usr/bin/env python3
"""Build the installable KernelSU module zip.

Windows PowerShell 5.1 Compress-Archive writes backslashes in zip paths, which
the KernelSU installer extracts as flat files. This script always writes forward
slashes, and checks the module files first.
"""

import argparse
import json
import re
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent
CONFIG_DIR = "system/vendor/etc/advance_thermal_mitigation"
CONFIGS = [f"{CONFIG_DIR}/atmc.json", f"{CONFIG_DIR}/atmc_ind.json"]
MODULE_FILES = ["module.prop", "customize.sh", *CONFIGS]
REMOVED_KEY = "wifi_ap_temperature"
ZIP_TIMESTAMP = (2020, 1, 1, 0, 0, 0)  # Fixed, so equal input gives an equal zip.


class BuildError(Exception):
    pass


def read_module_files():
    files = {}
    for name in MODULE_FILES:
        try:
            data = (ROOT / name).read_bytes()
        except OSError as error:
            raise BuildError(f"{name}: cannot read file: {error.strerror}") from error
        if data.startswith(b"\xef\xbb\xbf"):
            raise BuildError(f"{name}: expected UTF-8 without BOM, found a BOM")
        if b"\r" in data:
            raise BuildError(f"{name}: expected LF line endings, found CR")
        files[name] = data
    return files


def check_configs(files):
    for name in CONFIGS:
        try:
            json.loads(files[name])
        except ValueError as error:
            raise BuildError(f"{name}: invalid JSON: {error}") from error
        if REMOVED_KEY.encode() in files[name]:
            raise BuildError(f"{name}: '{REMOVED_KEY}' must be removed")


def read_version(module_prop):
    lines = module_prop.decode("utf-8").splitlines()
    props = dict(line.split("=", 1) for line in lines if "=" in line)
    version = props.get("version", "")
    if not re.fullmatch(r"v\d+\.\d+\.\d+", version):
        raise BuildError(f"module.prop: expected version like v1.0.0, found '{version}'")
    return version


def write_zip(files, output):
    output.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(output, "w") as archive:
        for name, data in files.items():
            info = zipfile.ZipInfo(name, ZIP_TIMESTAMP)
            info.compress_type = zipfile.ZIP_DEFLATED
            info.create_system = 3  # Unix, so the file mode below is used.
            info.external_attr = 0o100644 << 16
            archive.writestr(info, data)


def main():
    parser = argparse.ArgumentParser(description="Build the installable KernelSU module zip.")
    parser.add_argument("-o", "--output", type=Path, help="zip path (default: next to this script)")
    parser.add_argument("--version", action="store_true", help="print the module version and exit")
    args = parser.parse_args()

    try:
        files = read_module_files()
        version = read_version(files["module.prop"])
        if args.version:
            print(version)
            return 0
        check_configs(files)
        output = args.output or ROOT / f"nothing-hotspot-thermal-fix-{version}.zip"
        write_zip(files, output)
    except (BuildError, OSError) as error:
        print(f"error: {error}", file=sys.stderr)
        return 1
    print(f"Built {output}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
