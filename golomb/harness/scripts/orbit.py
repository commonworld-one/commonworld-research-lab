#!/usr/bin/env python3
"""Orbit analysis for the 13-note rulers of Z/56.

The counting question has four different answers depending on what counts as "the same ruler":

  all           13-element subsets of Z/56 satisfying the rule
  translation   orbits under x -> x + v
  reflection    orbits under x -> ±x + v   (the group the exhaustive walk modulo-fies)
  affine        orbits under x -> ux + v with u a unit of Z/56

The point of this script is the arithmetic that ties them together, computed from the solutions
themselves rather than assumed:

  * every 13-set has trivial translation stabiliser (13 does not divide 56), so each translation
    orbit has exactly 56 members and contains exactly 13 sets that contain 0;
  * no 13-set is invariant under x -> -x + c: such a set would split into fixed points (0 or 2 of
    them) and 2-cycles, so its size would be even.  Hence every reflection orbit has exactly 112
    members and every set is its own mirror's distinct partner;
  * consequently all = 56 * (#translation orbits) = 13 * (#sets containing 0) = 112 * (#half-space).

usage: python3 orbit.py S1 S2 ...   (each S a comma separated note list, e.g. 0,1,2,4,8,...)
"""
import itertools
import sys
from collections import Counter

m = 56


def units(m):
    return [u for u in range(1, m) if __import__("math").gcd(u, m) == 1]


def sources(S, t):
    T = set(S)
    return [x for x in S if (x + t) % m in T]


def admissible(S, t):
    a = sources(S, t)
    if len(a) <= 3:
        return True
    if len(a) != 4:
        return False
    A = set(a)
    return all((x + t) % m in A for x in a)


def strict_ok(S):
    return all(len(sources(S, t)) <= 3 for t in range(1, m))


def soft_ok(S):
    return all(admissible(S, t) for t in range(1, m))


def norm(S):
    return tuple(sorted(x % m for x in S))


def orbit(S, group="affine"):
    S = list(S)
    out = set()
    if group == "translation":
        for v in range(m):
            out.add(norm([x + v for x in S]))
    elif group == "reflection":
        for v in range(m):
            for s in (1, -1):
                out.add(norm([s * x + v for x in S]))
    else:
        for u in units(m):
            for v in range(m):
                out.add(norm([u * x + v for x in S]))
    return out


def stabiliser(S, group="affine"):
    S = list(S)
    n = norm(S)
    cnt = 0
    if group == "translation":
        for v in range(m):
            if norm([x + v for x in S]) == n:
                cnt += 1
    else:
        for u in units(m):
            for v in range(m):
                if norm([u * x + v for x in S]) == n:
                    cnt += 1
    return cnt


def profile(S):
    c = Counter()
    for t in range(1, m):
        c[len(sources(S, t))] += 1
    return dict(sorted(c.items()))


def main():
    sols = []
    for arg in sys.argv[1:]:
        S = norm([int(x) for x in arg.split(",")])
        assert len(S) == 13, S
        sols.append(S)
    print(f"units({m}) = {units(m)}  (order {len(units(m))})")
    for S in sols:
        print()
        print("S =", S)
        print("  strict ok:", strict_ok(S), " soft ok:", soft_ok(S))
        print("  profile  :", profile(S))
        print("  trans   stab:", stabiliser(S, "translation"), " affine stab:", stabiliser(S, "affine"))
        for g in ("translation", "reflection", "affine"):
            o = orbit(S, g)
            ok = all(strict_ok(T) for T in o)
            withzero = sum(1 for T in o if 0 in T)
            print(f"  {g:12s} orbit size {len(o):5d}  all valid={ok}  containing 0: {withzero}")
    if sols:
        A = orbit(sols[0], "affine")
        print()
        print("closure of all given solutions under the affine group:", len(A))
        print("distinct affine orbits found:", len({frozenset(orbit(S, 'affine')) for S in sols} and
                                                  _classes(sols)))


def _classes(sols):
    seen, out = set(), []
    for S in sols:
        if S in seen:
            continue
        o = orbit(S, "affine")
        seen |= o
        out.append(o)
    return out


if __name__ == "__main__":
    main()
