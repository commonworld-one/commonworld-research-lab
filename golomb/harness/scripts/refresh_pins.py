#!/usr/bin/env python3
"""Refresh the script pins in the records from the shipped sources, and fail on a missing pin.

A pinned name that does not exist in `harness/scripts/` is a promise the tree cannot keep (that is
how `sweep.sh` and `sweep_count.sh` went missing from the first push). This walks every record,
resolves each pinned name, and rewrites the hash where the file has legitimately changed.

Two generations of pin live in the records: the later `pins.script_sha256` and the earlier
`pins.scripts`. Both are checked, in every record, so a record cannot keep quoting a checker that is
no longer shipped.
"""
import hashlib
import json
import pathlib

HERE = pathlib.Path(__file__).resolve().parent
RECORDS = HERE.parent.parent / "records"


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


PIN_FIELDS = ("script_sha256", "scripts")


def main():
    missing, updated = [], []
    for path in sorted(RECORDS.glob("*.json")):
        rec = json.loads(path.read_text())
        pins_all = rec.get("pins") or {}
        touched = False
        for field in PIN_FIELDS:
            pins = pins_all.get(field)
            if not isinstance(pins, dict) or not pins:
                continue
            for name, old in list(pins.items()):
                src = HERE / name
                if not src.exists():
                    missing.append((path.name, field, name))
                    continue
                new = sha(src)
                if new != old:
                    pins[name] = new
                    updated.append((path.name, field, name, str(old)[:12], new[:12]))
                    touched = True
        if touched:
            path.write_text(json.dumps(rec, indent=1, ensure_ascii=False))
    for rec, field, name in missing:
        print(f"MISSING {rec}: {field} pins {name}, which is not in harness/scripts/")
    for rec, field, name, old, new in updated:
        print(f"updated {name:20s} {old} -> {new}  ({rec}, pins.{field})")
    print(f"{len(updated)} pins updated, {len(missing)} missing")
    return 1 if missing else 0


if __name__ == "__main__":
    raise SystemExit(main())
