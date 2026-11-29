#!/usr/bin/env python3
"""Build a curated Portable Study Package from an explicit public allowlist."""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import stat
import sys
import zipfile
from pathlib import Path, PurePosixPath

from portable_package_common import parse_relative_path, sensitive_matches


def fail(message: str) -> None:
    raise SystemExit(f"error: {message}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--study-dir", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()

    try:
        root = args.study_dir.expanduser().resolve(strict=True)
    except OSError as exc:
        fail(f"study directory is unavailable ({exc.__class__.__name__})")
    if not root.is_dir():
        fail("study directory is not a directory")

    try:
        output = args.output.expanduser().resolve(strict=False)
        output.relative_to(root)
    except ValueError:
        pass
    else:
        fail("output ZIP must be outside the study directory")
    if output.exists():
        fail("output ZIP already exists; choose a new path")

    allowlist = root / "PUBLIC_FILES.txt"
    if allowlist.is_symlink() or not allowlist.is_file():
        fail("PUBLIC_FILES.txt must be a regular file in the study root")
    try:
        lines = allowlist.read_text(encoding="utf-8").splitlines()
    except (OSError, UnicodeError) as exc:
        fail(f"cannot read PUBLIC_FILES.txt ({exc.__class__.__name__})")

    requested = [line.strip() for line in lines if line.strip() and not line.lstrip().startswith("#")]
    if not requested:
        fail("PUBLIC_FILES.txt contains no payload files")
    if "PUBLIC_FILES.txt" in requested:
        fail("PUBLIC_FILES.txt is included automatically; remove it from its own list")

    selected: dict[str, bytes] = {}
    for value in requested + ["PUBLIC_FILES.txt"]:
        try:
            relative = parse_relative_path(value)
        except ValueError as exc:
            fail(f"invalid allowlist entry {value!r}: {exc}")
        name = relative.as_posix()
        if name in selected:
            fail(f"duplicate allowlist entry {name!r}")
        candidate = root.joinpath(*relative.parts)
        current = root
        for component in relative.parts:
            current = current / component
            if current.is_symlink():
                fail(f"symlinks are not allowed: {name!r}")
        try:
            resolved = candidate.resolve(strict=True)
            resolved.relative_to(root)
        except (OSError, ValueError):
            fail(f"allowlisted file is missing or escapes the study root: {name!r}")
        if not resolved.is_file():
            fail(f"allowlisted path is not a regular file: {name!r}")
        data = resolved.read_bytes()
        matches = sensitive_matches(data)
        if matches:
            fail(f"privacy scan blocked {name!r}: {', '.join(matches)}")
        selected[name] = data

    study_file = selected.get("study.yaml")
    if study_file is None:
        fail("PUBLIC_FILES.txt must include study.yaml")
    match = re.search(rb"(?m)^study_id:\s*([a-z0-9][a-z0-9._-]*)\s*$", study_file)
    if not match:
        fail("study.yaml must contain a simple lowercase study_id")
    package_id = match.group(1).decode("ascii")

    payload_entries = []
    for name, data in sorted(selected.items()):
        payload_entries.append(
            {
                "path": name,
                "size_bytes": len(data),
                "sha256": hashlib.sha256(data).hexdigest(),
            }
        )
    manifest = {
        "schema_version": 1,
        "package_id": package_id,
        "paths_relative_to_package_root": True,
        "payload_files": payload_entries,
    }
    package_contents = dict(selected)
    package_contents["MANIFEST.json"] = (
        json.dumps(manifest, sort_keys=True, indent=2) + "\n"
    ).encode("utf-8")
    package_contents["SHA256SUMS"] = "".join(
        f"{hashlib.sha256(data).hexdigest()}  {name}\n"
        for name, data in sorted(package_contents.items())
    ).encode("utf-8")

    output.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(output, "x", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for name, data in sorted(package_contents.items()):
            info = zipfile.ZipInfo(name, date_time=(1980, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            info.create_system = 3
            info.external_attr = (stat.S_IFREG | 0o644) << 16
            archive.writestr(info, data)

    digest = hashlib.sha256(output.read_bytes()).hexdigest()
    print(json.dumps({"archive_sha256": digest, "files": len(package_contents), "package_id": package_id}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
