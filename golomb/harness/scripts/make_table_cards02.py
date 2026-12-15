#!/usr/bin/env python3
"""Build table.json / table.md for this pass: one row per (cell, rule), with the four fields that
must not be averaged — `smallest_m`, how the lower side was closed, which moduli needed an exhaustive
walk, and the witness itself.

Sources: `cells-strict.json`, `cells-soft.json`, `cells-extra.json` (this pass's cell walk) and
`row310-m53.json` / `row310-m54.json` / `row310-m55.json` (the (3,10) row), plus the closed cells the
first pass already had.
"""
import json, pathlib

H = pathlib.Path(__file__).resolve().parent


def load(name):
    p = H / name
    return json.loads(p.read_text()) if p.exists() else None


def from_cells(g, b, rule):
    for f in ("cells-strict.json", "cells-soft.json", "cells-extra.json", "cells-soft-extra.json",
              f"cells-{g}-{b}.json"):
        d = load(f)
        if not d:
            continue
        for r in d:
            if (r["g"], r["b"], r["rule"]) == (g, b, rule) and r.get("smallest_m"):
                return r
    return None


def walk_line(entry):
    """The walk's own accounting line, whichever generation of cells.py wrote the entry.

    `cells.py` has written this as a bare string, as `{"line": ...}` and as
    `{"result": ..., "count": ...}`; reading a fixed key raised KeyError on a fresh result, so the
    reader names the keys it knows and falls back rather than assuming one."""
    if isinstance(entry, str):
        return entry
    for key in ("result", "count", "line"):
        if isinstance(entry, dict) and entry.get(key):
            return entry[key]
    return ""


def row(g, b, rule, smallest=None, counting=None, excluded=None, witness=None, note=""):
    r = from_cells(g, b, rule)
    if r:
        smallest = r["smallest_m"]
        witness = r["witness"]
        counting = r["counting_bound"]
        excluded = [x["m"] for x in r["rows"] if x["verdict"] == "UNSAT"]
        nodes = {x["m"]: x["dfs"] for x in r["rows"] if x.get("dfs")}
    else:
        nodes = {}
    return dict(g=g, b=b, notes=g + b, rule=rule, smallest_m=smallest, counting_bound=counting,
                excluded_by_search=excluded or [], witness=witness, note=note,
                dfs=[walk_line(nodes[k]) for k in sorted(nodes)] if nodes else [])


def legacy(g, b, rule, smallest, counting, excluded, witness, note=""):
    return dict(g=g, b=b, notes=g + b, rule=rule, smallest_m=smallest, counting_bound=counting,
                excluded_by_search=excluded, witness=witness, note=note, dfs=[])


ROWS = [
    legacy(2, 3, "strict", 11, 11, [], [0, 1, 2, 4, 7], "closed by the first pass"),
    legacy(2, 3, "soft", 11, 11, [], [0, 1, 2, 4, 7], "closed by the first pass"),
    legacy(2, 4, "strict", 18, 16, [16, 17], [0, 1, 2, 4, 7, 12],
           "16, 17 excluded by the soft walk (a strict ruler is a soft one)"),
    row(2, 4, "soft"),
    row(2, 5, "strict"),
    legacy(3, 3, "strict", 11, 11, [], [0, 1, 2, 4, 5, 7], "closed by the first pass"),
    legacy(3, 3, "soft", 11, 11, [], [0, 1, 2, 4, 5, 7], "closed by the first pass"),
    legacy(3, 4, "strict", 15, 15, [], [0, 1, 2, 4, 5, 8, 10], "closed by the first pass"),
    legacy(3, 4, "soft", 15, 15, [], [0, 1, 2, 4, 5, 8, 10], "closed by the first pass"),
    row(3, 5, "soft"),
    legacy(3, 5, "strict", 21, 18, [20], [0, 1, 2, 3, 5, 8, 12, 16],
           "the soft witness at 20 carries four pairs on shifts 5, 10, 15 and is not strict"),
    row(3, 6, "soft"), row(3, 6, "strict"),
    row(3, 7, "soft"), row(3, 7, "strict"),
    row(4, 4, "strict"), row(4, 4, "soft"),
    row(4, 5, "strict"), row(4, 5, "soft"),
    row(4, 6, "strict"), row(4, 6, "soft"),
    row(5, 4, "strict"), row(5, 4, "soft"),
    row(3, 8, "strict"),
]

ROW310 = [
    dict(g=3, b=10, notes=13, rule="strict", smallest_m=56, counting_bound=53,
         excluded_by_search=[54, 55], excluded_by_proof=[53],
         witness=[0, 1, 2, 4, 8, 9, 13, 19, 21, 24, 31, 34, 40],
         note="53 is excluded by Bruck-Ryser-Chowla (the counting bound is exact there, so every "
              "shift would carry exactly three pairs, i.e. a cyclic (53,13,3) difference set); "
              "55 by exhaustive enumeration (2 775 540 129 nodes) and 54 under the *soft* rule "
              "(2 119 398 913 nodes), which also excludes it strictly; 56 is the pin's witness"),
    dict(g=3, b=10, notes=13, rule="soft", smallest_m=56, counting_bound=52,
         excluded_by_search=[54, 55], excluded_by_proof=[53],
         witness=[0, 1, 2, 4, 8, 9, 13, 19, 21, 24, 31, 34, 40],
         note="the soft and strict rules coincide at 53 and 55 (gcd(4,m) = 1), and 54 is excluded for "
              "the soft rule itself; so the row has the same value under both rules"),
]


def main():
    rows = [r for r in ROWS if r["smallest_m"]]
    out = dict(family="modular-golomb", pass_="cards-02",
               question="Given g, b: the smallest m such that Z/mZ contains g + b elements making a "
                        "g-Golomb ruler (Gupta-O'Bryant, arXiv:2605.14229v2, problem 6).",
               rules=dict(strict="every nonzero shift carries at most g sources",
                          soft="at most g, or g+1 whose source set is invariant under +t"),
               rows=rows, row_3_10=ROW310,
               toolchain=dict(lean="leanprover/lean4:v4.36.0",
                              lean_commit="611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9",
                              mathlib=None, solver="python-sat kissat404 / cadical195",
                              judge="lake comparator --paranoid --inadvisably-no-sandbox"))
    (H / "table.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")

    L = ["# Smallest moduli — after the second pass", "",
         "`strict` = Gupta–O'Bryant problem 6; `soft` = the `below_56` rule (an invariant `(g+1)`-set of",
         "sources is allowed). `lower` says how everything below the value was closed: `counting` = the",
         "kernel bound of `lean/ModularGolomb/Counting.lean`, `search` = complete enumeration",
         "(`dfs_exact`, node counts in `logs/`), `BRC` = Bruck–Ryser–Chowla.", "",
         "| cell | notes | rule | smallest m | lower | witness |", "|---|---:|---|---:|---|---|"]
    for r in rows:
        how = "counting" if not r["excluded_by_search"] else \
              "counting + search for " + ", ".join(map(str, r["excluded_by_search"]))
        L.append("| (%d,%d) | %d | %s | %s | %s | {%s} |" % (
            r["g"], r["b"], r["notes"], r["rule"], r["smallest_m"], how,
            ", ".join(map(str, r["witness"]))))
    for r in ROW310:
        L.append("| (%d,%d) | %d | %s | %s | counting + BRC (53) + search (%s) | {%s} |" % (
            r["g"], r["b"], r["notes"], r["rule"], r["smallest_m"],
            ", ".join(map(str, r["excluded_by_search"])), ", ".join(map(str, r["witness"]))))
    (H / "table.md").write_text("\n".join(L) + "\n")
    print("\n".join(L))


if __name__ == "__main__":
    main()
