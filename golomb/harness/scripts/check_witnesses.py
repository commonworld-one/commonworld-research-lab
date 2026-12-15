#!/usr/bin/env python3
"""Every witness in ../records/ must pass the literal checker under its own rule.

The records quote a witness and a checker line; this recomputes both from `verify.py` and fails if
any of them disagrees, so the claim "every witness in the records passes the checker" is a command
and not a sentence.

usage: python3 check_witnesses.py     (exit 0 = all valid, 1 = a disagreement)
"""
import json
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from verify import valid  # noqa: E402

RECORDS = HERE.parent.parent / "records"


def main():
    checked, bad = 0, []
    for path in sorted(RECORDS.glob("*.json")):
        rec = json.loads(path.read_text())
        run = rec.get("run") or {}
        g = b = m = None
        S = None
        rule = "soft"
        if "moduli" in run:
            S = run.get("witness")
            rule = "soft" if "soft" in (run.get("command") or "") else "strict"
            g = rec.get("g", run.get("g"))
            b = rec.get("b", run.get("b"))
            if S:
                m = next((r["m"] for r in run["moduli"] if r["verdict"] == "SAT"), None)
            if g is None:
                cell = (run.get("command") or "").split("--cells")[1].strip().strip("'\"")
                g, b = (int(x) for x in cell.replace(";", ",").split(",")[:2])
        elif any(isinstance(v, dict) and v.get("witness") for v in run.values()):
            # the both-rule records key their moduli as mNN: take every one that carries a witness
            for key, val in run.items():
                if isinstance(val, dict) and val.get("witness"):
                    if S is None:
                        g, b, S = rec.get("g"), rec.get("b"), val["witness"]
                        if g is None:
                            cell = (rec.get("id") or "").replace("mg-cell-", "").split("-")
                            g, b = int(cell[0]), int(cell[1])
                        m = int(key.lstrip("m"))
                    elif valid(g, b, val["witness"], int(key.lstrip("m")), rule) is False:
                        bad.append((path.name, g, b, int(key.lstrip("m")), rule, val["witness"]))
        elif run.get("witness_at_56"):
            g, b, m, rule = 3, 10, 56, "strict"
            hit = re.search(r"\{([0-9][0-9, ]*)\}", str(run["witness_at_56"]))
            S = [int(x) for x in hit.group(1).split(",")] if hit else None
        if not S or g is None or b is None or m is None:
            continue
        ok = valid(g, b, S, m, rule)
        checked += 1
        if not ok:
            bad.append((path.name, g, b, m, rule, S))
        elif rec.get("run", {}).get("witness_checker_line") and rec is not None:
            quoted = rec["run"]["witness_checker_line"]
            if "valid=True" not in quoted:
                bad.append((path.name, g, b, m, rule, "quoted line does not say valid=True"))
    for name, g, b, m, rule, S in bad:
        print(f"FAIL {name}: {rule} ({g},{b}) at m={m} S={S}")
    print(f"{checked} witnesses checked, {len(bad)} failures")
    return 1 if bad else 0


if __name__ == "__main__":
    raise SystemExit(main())
