#!/usr/bin/env python3
"""Validate a Portable Study Package without executing its contents."""

from __future__ import annotations

import argparse
import hashlib
import json
import stat
import sys
import zipfile
from pathlib import Path, PurePosixPath

from portable_package_common import parse_relative_path, sensitive_matches


def fail(message: str) -> None:
    raise SystemExit(f"error: {message}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path)
    args = parser.parse_args()
    archive_path = args.archive.expanduser()
    if not archive_path.is_file():
        fail("archive does not exist or is not a regular file")

    try:
        with zipfile.ZipFile(archive_path) as archive:
            infos = archive.infolist()
            names = [info.filename for info in infos]
            if len(names) != len(set(names)):
                fail("archive contains duplicate member paths")
            contents: dict[str, bytes] = {}
            for info in infos:
                try:
                    relative = parse_relative_path(info.filename)
                except ValueError as exc:
                    fail(f"unsafe archive member {info.filename!r}: {exc}")
                if stat.S_IFMT(info.external_attr >> 16) == stat.S_IFLNK:
                    fail(f"archive contains a symlink: {relative.as_posix()!r}")
                contents[relative.as_posix()] = archive.read(info)
    except (OSError, zipfile.BadZipFile) as exc:
        fail(f"cannot read ZIP archive ({exc.__class__.__name__})")

    if "MANIFEST.json" not in contents or "SHA256SUMS" not in contents:
        fail("archive must contain MANIFEST.json and SHA256SUMS")
    try:
        manifest = json.loads(contents["MANIFEST.json"])
    except (UnicodeError, json.JSONDecodeError):
        fail("MANIFEST.json is not valid UTF-8 JSON")
    if manifest.get("schema_version") != 1 or manifest.get("paths_relative_to_package_root") is not True:
        fail("unsupported manifest schema or path convention")

    entries = manifest.get("payload_files")
    if not isinstance(entries, list):
        fail("manifest payload_files must be a list")
    payload: dict[str, dict[str, object]] = {}
    for entry in entries:
        if not isinstance(entry, dict) or not isinstance(entry.get("path"), str):
            fail("manifest contains a malformed file entry")
        name = entry["path"]
        try:
            name = parse_relative_path(name).as_posix()
        except ValueError as exc:
            fail(f"unsafe manifest path: {exc}")
        if name in payload:
            fail(f"manifest repeats a file path: {name!r}")
        payload[name] = entry
    expected_names = set(payload) | {"MANIFEST.json", "SHA256SUMS"}
    if set(contents) != expected_names:
        fail("archive members do not match the manifest")

    for name, entry in payload.items():
        data = contents[name]
        if entry.get("size_bytes") != len(data):
            fail(f"manifest size mismatch for {name!r}")
        if entry.get("sha256") != hashlib.sha256(data).hexdigest():
            fail(f"manifest SHA-256 mismatch for {name!r}")

    checked: set[str] = set()
    try:
        lines = contents["SHA256SUMS"].decode("utf-8").splitlines()
        for line in lines:
            digest, name = line.split("  ", 1)
            if name not in contents or hashlib.sha256(contents[name]).hexdigest() != digest:
                fail(f"SHA256SUMS mismatch for {name!r}")
            if name in checked:
                fail(f"SHA256SUMS repeats {name!r}")
            checked.add(name)
    except (UnicodeError, ValueError):
        fail("SHA256SUMS has invalid format")
    if checked != set(contents) - {"SHA256SUMS"}:
        fail("SHA256SUMS does not cover every package file and the manifest")

    hits = {
        name: sorted(set(sensitive_matches(data)))
        for name, data in contents.items()
        if sensitive_matches(data)
    }
    if hits:
        fail("privacy scan found pattern matches in: " + ", ".join(sorted(hits)))
    if "PUBLIC_FILES.txt" not in payload:
        fail("package must preserve PUBLIC_FILES.txt as its inclusion record")
    print(json.dumps({"status": "PASS", "package_id": manifest.get("package_id"), "payload_files": len(payload)}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
