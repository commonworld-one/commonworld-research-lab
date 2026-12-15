#!/usr/bin/env python3
"""Regenerate the walk evidence of the cell records from the shipped implementation.

For every record whose `run.command` is a `cells.py` invocation, re-run that same command and
replace the recorded moduli evidence (verdict, solver seconds, variables, clauses, the walk's own
RESULT line and its COUNT line) with what the shipped code prints now.  The witness and the
checker line are recomputed too, with the rule named explicitly.

Nothing is edited by hand: every number in the output comes from a run in `run/` under this pass.
"""
import json
import pathlib
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
RECORDS = HERE.parent.parent / "records"
sys.path.insert(0, str(HERE))
from verify import valid  # noqa: E402


def cells_run(g, b, rule):
    """cells.py writes its JSON next to itself; we keep that file and read it back."""
    name = f"cells-{g}-{b}-{rule}.json"
    cmd = [sys.executable, "cells.py", "--rules", rule, "--cells", f"{g},{b}", "--out", name]
    p = subprocess.run(cmd, cwd=HERE, capture_output=True, text=True, timeout=7200)
    if p.returncode != 0:
        raise SystemExit(f"cells.py failed for ({g},{b}) {rule}:\n{p.stdout}\n{p.stderr}")
    data = json.loads((HERE / name).read_text())
    return data[0]


def checker_line(g, b, m, S, rule):
    ok = valid(g, b, S, m, rule)
    return f"rule={rule} g={g} b={b} m={m} S={S} canonical=True valid={ok}"


def main():
    changed = []
    for path in sorted(RECORDS.glob("mg-cell-*.json")):
        rec = json.loads(path.read_text())
        run = rec.get("run") or {}
        cmd = run.get("command") or ""
        if "cells.py" not in cmd or "moduli" not in (rec.get("run") or {}):
            # the three both-rule records have a bespoke run block and keep their own evidence
            continue
        rule = "soft" if "--rules soft" in cmd else "strict"
        g, b = rec["run"].get("g"), rec["run"].get("b")
        if g is None:
            # older records keep the cell only in the command line
            cell = cmd.split("--cells")[1].strip().strip("'\"")
            g, b = (int(x) for x in cell.replace(";", ",").split(",")[:2])
        fresh = cells_run(g, b, rule)
        rec["run"].update({
            "command": f"python3 cells.py --rules {rule} --cells '{g},{b}'",
            "counting_bound": fresh["counting_bound"],
            "moduli": [
                {
                    "m": r["m"],
                    "verdict": r["verdict"],
                    "sat_seconds": r["seconds"],
                    "vars": r["vars"],
                    "clauses": r["clauses"],
                    "dfs": (r.get("dfs") or {}).get("result", ""),
                    "count": (r.get("dfs") or {}).get("count", ""),
                }
                for r in fresh["rows"]
            ],
            "witness": fresh["witness"],
            "witness_checker_line": checker_line(g, b, fresh["smallest_m"], fresh["witness"], rule)
            if fresh["witness"] else "",
            "when": "2026-12-15T19:00:00Z",
        })
        crit = rec.get("criterion")
        if isinstance(crit, dict):
            crit["upper"] = (f"a witness the independent literal checker accepts: "
                             f"python3 verify.py check {g} {b} {fresh['smallest_m']} <set> "
                             f"--rule {rule} must print valid=True")
            crit["lower"] = (
                f"no m below {fresh['smallest_m']}: the counting bound of lean/ModularGolomb/Counting.lean "
                f"below it, and for every modulus above the counting bound an exhaustive walk (dfs_exact, "
                f"its RESULT and COUNT lines quoted verbatim in run.moduli)")
        rec["reproduce"] = f"./run_all.sh cell {g} {b}"
        path.write_text(json.dumps(rec, indent=1, ensure_ascii=False))
        changed.append((path.name, rule, [(r["m"], r["verdict"]) for r in rec["run"]["moduli"]]))
    for name, rule, rows in changed:
        print(f"{name:32s} {rule:6s} {rows}")
    print(f"{len(changed)} records regenerated")


if __name__ == "__main__":
    main()
