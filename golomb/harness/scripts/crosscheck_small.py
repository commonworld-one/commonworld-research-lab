#!/usr/bin/env python3
"""Cross-check the exhaustive walk against the literal checker, by counting.

`dfs_exact --count` and `verify.py`'s predicate are two independent implementations of "S is a
g-Golomb ruler", one in C++ with an incremental multiplicity array and one in Python straight from
the definition.  Here both *count* the valid sets containing 0 at a modulus small enough to enumerate
in Python.  Equal counts mean the fast search is not losing or inventing rulers through its pruning,
which is the assumption every UNSAT claim in this project rests on.

usage: python3 crosscheck_small.py
"""
import itertools, pathlib, re, subprocess, sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from verify import valid, sources, shift_ok                 # noqa: E402


def valid_strict(g, b, S, m):
    """The strict rule, written straight from the definition (no invariant-set exception)."""
    S = list(S)
    if len(set(S)) != g + b:
        return False
    return all(len(sources(S, m, t)) <= g for t in range(1, m))

CASES = [(2, 3, 11), (2, 3, 9), (2, 4, 15), (2, 4, 16), (3, 3, 11), (3, 4, 15), (4, 4, 15),
         (3, 5, 20), (3, 5, 19), (2, 5, 22), (4, 5, 18), (3, 6, 25)]


def brute(g, b, m, rule):
    n = g + b
    test = valid if rule == "soft" else valid_strict
    return sum(1 for rest in itertools.combinations(range(1, m), n - 1)
               if test(g, b, (0,) + rest, m))


def dfs_count(g, b, m, rule, refl=False):
    cmd = [str(HERE / "dfs_exact"), str(g), str(b), str(m), "--count"]
    if rule == "soft":
        cmd.append("--soft")
    if refl:
        cmd.append("--refl")
    out = subprocess.run(cmd, capture_output=True, text=True).stdout
    return int(re.search(r"COUNT valid_sets=(\d+)", out).group(1))


def main():
    print(f"{'cell':>9} {'m':>3} {'rule':>6} {'brute':>8} {'dfs':>8} {'dfs+refl':>9}   agree")
    bad = 0
    for g, b, m in CASES:
        for rule in ("strict", "soft"):
            br = brute(g, b, m, rule)
            d = dfs_count(g, b, m, rule)
            r = dfs_count(g, b, m, rule, refl=True)
            ok = br == d
            bad += not ok
            print(f"({g},{b})".rjust(9), f"{m:>3}", f"{rule:>6}", f"{br:>8}", f"{d:>8}",
                  f"{r:>9}", "  " + ("yes" if ok else "NO"))
    print()
    print("all counts agree" if bad == 0 else f"{bad} DISAGREEMENTS")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
