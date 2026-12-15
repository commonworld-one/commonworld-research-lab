#!/usr/bin/env python3
"""Re-derive the table's per-cell walk evidence from the fresh `cells.py` runs.

The rows carry the walk's COUNT lines verbatim; this replaces them with what the shipped code
prints now, together with the value and the witness of the run, and reports every change.
"""
import json
import pathlib

HERE = pathlib.Path(__file__).resolve().parent
TABLE = HERE.parent.parent / "table.json"


def fresh_runs():
    out = {}
    for p in sorted(HERE.glob("cells-*-*.json")):
        try:
            data = json.loads(p.read_text())
        except json.JSONDecodeError:
            continue
        for r in data:
            out[(r["g"], r["b"], r["rule"])] = r
    return out


def main():
    runs = fresh_runs()
    table = json.loads(TABLE.read_text())
    changed = []
    for row in table["rows"]:
        key = (row["g"], row["b"], row["rule"])
        fresh = runs.get(key)
        if not fresh:
            continue
        counts = [(r.get("dfs") or {}).get("count", "") for r in fresh["rows"]]
        old = list(row.get("dfs") or [])
        if old != counts:
            changed.append((key, old, counts))
        row["dfs"] = counts
        if fresh["smallest_m"] is not None:
            row["smallest_m"] = fresh["smallest_m"]
            row["witness"] = fresh["witness"]
        row["counting_bound"] = fresh["counting_bound"]
    TABLE.write_text(json.dumps(table, indent=1, ensure_ascii=False))
    for key, old, new in changed:
        print(f"{key}: {old} -> {new}")
    print(f"{len(changed)} rows had stale walk lines, {len(runs)} fresh runs read")


if __name__ == "__main__":
    main()
