"""Reject apparent home-directory paths in tracked public text logs."""

from __future__ import annotations

import os
from pathlib import Path
import re
import subprocess
import sys

HOME_PATH = re.compile(
    r"""(?<![\w.-])(?P<root>/(?:Users|home)/|[A-Za-z]:[\\/](?:Users|Documents and Settings)[\\/])"""
    r"""(?P<account>[^\s\\/<>"'`|:]+)""",
    re.IGNORECASE,
)
# Existing GitHub-hosted Linux CI logs use this generic path.
GENERIC_HOMES = {("/home/", "runner")}


def is_public_log(path: Path) -> bool:
    suffix = path.suffix.casefold()
    return suffix == ".log" or (suffix == ".txt" and "logs" in path.parts[:-1])


def offending_lines(lines):
    for line_number, line in enumerate(lines, start=1):
        if any(match.group("root", "account") not in GENERIC_HOMES
               for match in HOME_PATH.finditer(line)):
            yield line_number


def main() -> int:
    try:
        root = Path(os.fsdecode(subprocess.check_output(
            ["git", "rev-parse", "--show-toplevel"], stderr=subprocess.DEVNULL
        )).rstrip("\n")).resolve()
        tracked = subprocess.check_output(
            ["git", "ls-files", "-z", "--cached"], cwd=root, stderr=subprocess.DEVNULL
        )
    except (OSError, RuntimeError, subprocess.CalledProcessError):
        print("Cannot list tracked public logs; run this from a Git working tree.", file=sys.stderr)
        return 2

    checked = 0
    failed = False
    for name in sorted(set(filter(None, tracked.split(b"\0")))):
        path = Path(os.fsdecode(name))
        if not is_public_log(path):
            continue
        checked += 1
        log = root / path
        try:
            if not log.resolve().is_relative_to(root) or log.is_symlink() or not log.is_file():
                raise OSError
            with log.open(encoding="utf-8", errors="replace") as stream:
                for line_number in offending_lines(stream):
                    failed = True
                    print(f"{str(path)!r}:{line_number}: possible home-directory path", file=sys.stderr)
        except (OSError, RuntimeError):
            failed = True
            print(f"{str(path)!r}: cannot safely read tracked log", file=sys.stderr)

    if failed:
        return 1
    print(f"Checked {checked} tracked public logs for home-directory paths.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
