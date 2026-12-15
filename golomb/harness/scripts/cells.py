#!/usr/bin/env python3
"""Walk each cell (g,b) from the counting bound upwards and decide every modulus exactly.

For every modulus m from the counting lower bound m0 up to the first modulus where a ruler exists,
the run records one of

    SAT    — with the decoded set (an upper-bound witness),
    UNSAT  — refuted by the CNF (sat_exact) and, independently, by exhaustive DFS (dfs_exact).

Nothing is inferred from "the search did not find anything": UNSAT only ever comes from the two
complete decision procedures, and the DFS line printed next to it carries the exact size of the
space that was walked.

usage: python3 cells.py [--rules strict,soft] [--cells 4,4;4,5;3,6] [--json out.json]
"""
import argparse, json, pathlib, subprocess, sys, time
from math import ceil

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from sat_exact import decide                                   # noqa: E402

ALL = [(2, 3), (2, 4), (2, 5), (3, 3), (3, 4), (3, 5), (3, 6), (3, 7), (3, 8), (4, 4), (4, 5),
       (4, 6), (5, 4), (5, 5), (3, 9), (3, 10)]


def counting_bound(g, b, soft):
    """The counting bound of this apparatus.

    strict: n(n-1) <= g(m-1)                     (Counting.boundStrict)
    soft:   n(n-1) <= g(m-1) + #{t != 0 : (g+1)t = 0 mod m}   (Counting.bound, worst case g+1 on
            the shifts that admit an invariant (g+1)-set)  -- the sharper `bound_exact` is used
            later per modulus; this is only the starting point of the walk.
    """
    n = g + b
    m = 1
    while True:
        exc = sum(1 for t in range(1, m) if ((g + 1) * t) % m == 0) if (soft and m > 0) else 0
        if n * (n - 1) <= g * (m - 1) + (g * m * 0) + (exc if soft else 0):
            return m
        m += 1


def dfs(g, b, m, soft):
    """The literal walk on one modulus. `result` is the walk's own accounting line and `count` its
    verdict line — both are quoted verbatim in the records, so a record's numbers can be diffed
    against a fresh run character by character."""
    exe = HERE / "dfs_exact"
    cmd = [str(exe), str(g), str(b), str(m)] + (["--soft"] if soft else []) + ["--refl"]
    t0 = time.time()
    if not exe.exists():
        raise SystemExit(f"cells.py: {exe} is missing — run ./run_all.sh build first")
    p = subprocess.run(cmd, capture_output=True, text=True, timeout=3600)
    out = p.stdout.strip().splitlines()
    result = next((l for l in out if l.startswith("RESULT")), "")
    count = next((l for l in out if l.startswith("COUNT")), "")
    S = None
    for line in out:
        if line.startswith("M="):
            S = [int(x) for x in line.split("S=")[1].split(",")]
    # dfs_exact exits 0 (nothing found) or 1 (found); anything else is a broken tool, and a run
    # without its accounting lines is not evidence. Either way the cell gets no verdict.
    if p.returncode not in (0, 1) or not result or not count:
        raise SystemExit(
            f"cells.py: dfs_exact failed on ({g},{b}) at m = {m} under {soft and 'soft' or 'strict'}: "
            f"exit {p.returncode}, RESULT {'present' if result else 'missing'}, "
            f"COUNT {'present' if count else 'missing'}; stderr: {p.stderr.strip()[-300:]}")
    return dict(found=p.returncode == 1, set=S, result=result, count=count,
                seconds=round(time.time() - t0, 3))


def run_cell(g, b, rule, solver="kissat404", max_moduli=8, dfs_for_unsat=True):
    soft = rule == "soft"
    m0 = counting_bound(g, b, soft)
    rows = []
    for m in range(m0, m0 + max_moduli):
        r = decide(g, b, m, rule, solver)
        row = dict(m=m, verdict=r["verdict"], seconds=r["seconds"], set=r["set"],
                   vars=r["vars"], clauses=r["clauses"], solver=solver)
        if r["verdict"] not in ("SAT", "UNSAT"):
            raise ValueError(f"unrecognized solver verdict: {r['verdict']}")
        if dfs_for_unsat:
            d = dfs(g, b, m, soft)
            row["dfs"] = d
            if (r["verdict"] == "SAT") != d["found"]:
                row["verdict"] = "CONFLICT"
        rows.append(row)
        if row["verdict"] != "UNSAT":
            break
    return dict(g=g, b=b, rule=rule, notes=g + b, counting_bound=m0, rows=rows,
                smallest_m=rows[-1]["m"] if rows[-1]["verdict"] == "SAT" else None,
                witness=rows[-1]["set"] if rows[-1]["verdict"] == "SAT" else None)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--rules", default="strict,soft")
    ap.add_argument("--cells", default="")
    ap.add_argument("--solver", default="kissat404")
    ap.add_argument("--max-moduli", type=int, default=8)
    ap.add_argument("--out", default="cells.json")
    a = ap.parse_args()
    cells = ALL if not a.cells else [tuple(int(x) for x in c.split(",")) for c in a.cells.split(";")]
    res = []
    for rule in a.rules.split(","):
        for (g, b) in cells:
            t0 = time.time()
            r = run_cell(g, b, rule, a.solver, a.max_moduli)
            res.append(r)
            print(f"[{time.strftime('%H:%M:%S')}] ({g},{b}) {rule:6s} bound={r['counting_bound']:3d} "
                  f"-> smallest_m={r['smallest_m']} in {time.time() - t0:7.1f}s  "
                  f"{[(x['m'], x['verdict']) for x in r['rows']]}", flush=True)
            (HERE / a.out).write_text(json.dumps(res, indent=1))
    print("wrote", HERE / a.out)
    return int(any(row["verdict"] == "CONFLICT" for result in res for row in result["rows"]))


if __name__ == "__main__":
    sys.exit(main())
