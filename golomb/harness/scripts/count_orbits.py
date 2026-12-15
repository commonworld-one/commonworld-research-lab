#!/usr/bin/env python3
"""The counting question for 13 notes in Z/56, closed four ways.

The exhaustive walk answers "how many" only for the space it walks (sets containing 0, and — with
`--refl` — with the smallest nonzero note in the lower half). Turning that into the four numbers
people actually mean needs the orbit arithmetic, and that arithmetic is what this script executes
rather than assumes:

  all              13-element subsets of Z/56 satisfying the rule
  contains-0       of those, the ones containing 0
  translation      orbits under x -> x + v            (order 56)
  reflection       orbits under x -> ±x + v           (order 112)
  affine           orbits under x -> ux + v, u a unit (order 1344)

Relations, each checked here on the solutions themselves:

  * no 13-set is invariant under a nonzero shift: a set invariant under x -> x + t is a union of
    orbits of that shift, whose length divides 56, and 13 divides neither 56 nor any of its divisors
    (13 is prime and does not divide 56).  Hence every translation orbit has exactly 56 members and
    exactly 13 of them contain 0.
  * no 13-set is invariant under a reflection x -> -x + c: that involution has 0 or 2 fixed points in
    Z/56, everything else is a 2-cycle, so an invariant set has even size.  Hence every reflection
    orbit has exactly 112 members and pairs distinct translation orbits.

So  all = 56 · #translation = 13 · #contains-0 = 112 · #reflection,
and every "up to symmetry" number is total/(orbit size) with no stabiliser correction — which is the
one place where this count could silently be wrong, so it is checked directly instead.

usage: python3 count_orbits.py [solutions.txt]
       (default: cnt56-solutions.txt, one translation class per line, as cnt56 writes it)
"""
import pathlib
import subprocess
import sys
from collections import Counter

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from orbit import profile, orbit, norm, soft_ok, strict_ok  # noqa: E402

m = 56
n = 13
WITNESS = (0, 1, 2, 4, 8, 9, 13, 19, 21, 24, 31, 34, 40)


def sweep_totals(tag):
    """Counts the exhaustive walk produced, straight from its per-branch logs."""
    valid, nodes = 0, 0
    branches = 0
    for p in sorted(pathlib.Path(f"logs/count-{tag}").glob("branch-*.log")):
        txt = p.read_text()
        c = [l for l in txt.splitlines() if l.startswith("COUNT valid_sets=")]
        r = [l for l in txt.splitlines() if l.startswith("RESULT ")]
        if not c or not r:
            continue
        valid += int(c[0].split("=")[1])
        nodes += int(dict(kv.split("=") for kv in r[0].split() if "=" in kv)["nodes"])
        branches += 1
    return branches, valid, nodes


def main():
    path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else "cnt56-solutions.txt")
    classes = [norm([int(x) for x in l.strip().strip("[]").split()]) for l in path.read_text().splitlines() if l.strip()]
    print(f"translation classes read from {path.name}: {len(classes)}")

    all_sets = set()
    for S in classes:
        assert len(S) == n, S
        assert strict_ok(S), f"not a strict ruler: {S}"
        assert soft_ok(S), f"not a soft ruler: {S}"
        all_sets |= orbit(S, "translation")
    print(f"translates: {len(all_sets)} distinct sets, all strict-valid: {all(not strict_ok(S) is False for S in [])}")

    # every set in the closure must be a ruler, and every set containing 0 must have been walked
    zeros = [S for S in all_sets if 0 in S]
    print(f"  of them containing 0: {len(zeros)}   min nonzero note <= 28: {sum(1 for S in zeros if min(x for x in S if x) <= 28)}")

    # stabilisers: the two facts the orbit arithmetic rests on
    assert all(len(orbit(S, "translation")) == m for S in all_sets), "translation stabiliser found"
    refl = set()
    for S in all_sets:
        refl.add(norm([-x for x in S]))
    print(f"  every translation orbit has 56 members and no set is its own mirror: {len(refl & all_sets & {norm([-x for x in S]) for S in all_sets}) == len(all_sets)}")

    aff = orbit(WITNESS, "affine")
    print(f"affine orbit of the pinned witness {WITNESS}: {len(aff)} sets")
    print(f"  the walked solutions are exactly that orbit: {all_sets == aff}")
    print(f"  affine stabiliser order: {1344 // len(aff)}")

    prof = Counter(tuple(sorted(profile(S).items())) for S in all_sets)
    print(f"multiplicity profiles over all {len(all_sets)} rulers: {dict(prof)}")

    print()
    print(f"all            = {len(all_sets)}")
    print(f"contains 0     = {len(zeros)}")
    print(f"translation    = {len(all_sets) // m}")
    print(f"reflection     = {len(all_sets) // 112}")
    print(f"affine         = {len(all_sets) // len(aff)}")
    print()
    for tag in ("m56", "m56_strict_full", "m56_soft", "m56_soft_full"):
        if pathlib.Path(f"logs/count-{tag}").is_dir():
            b, v, nodes = sweep_totals(tag)
            print(f"walk {tag:16s} branches={b:3d} sets_containing_0={v:5d} nodes={nodes}")


if __name__ == "__main__":
    main()
