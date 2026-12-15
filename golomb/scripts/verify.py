#!/usr/bin/env python3
"""Independent verifier for g-Golomb rulers in Z/mZ.

Deliberately slow and literal: no pruning, no symmetry reduction. Enumerates every
n-subset of Z/mZ and tests the definition directly. Mirrors `ModularGolomb.Note.allowed`:
  sources(t) = {x in S : x+t in S}
  admissible(t) for t != 0  <=>  |sources(t)| <= g  or  (|sources(t)| == g+1 and sources_invariant)
"""
import sys
from itertools import combinations

def sources(S, m, t):
    T = set(S)
    return [x for x in S if (x + t) % m in T]

def shift_ok(g, S, m, t):
    a = sources(S, m, t)
    if len(a) <= g:
        return True
    if len(a) != g + 1:
        return False
    A = set(a)
    return all((x + t) % m in A for x in a)

def valid(g, b, S, m):
    S = list(S)
    if len(set(S)) != g + b:
        return False
    return all(shift_ok(g, S, m, t) for t in range(1, m))

def search(g, b, lo, hi):
    n = g + b
    out = []
    for m in range(lo, hi + 1):
        found = None
        for S in combinations(range(m), n):
            if valid(g, b, S, m):
                found = list(S)
                break
        out.append((m, found))
        if found:
            break
    return out

if __name__ == "__main__":
    if sys.argv[1] == "check":
        g, b, m = int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4])
        S = [int(x) for x in sys.argv[5].split(",")]
        print(f"g={g} b={b} m={m} S={S} valid={valid(g, b, S, m)}")
        for t in range(1, m):
            a = sources(S, m, t)
            print(f"  t={t:2d} r={len(a):2d} sources={a} ok={shift_ok(g, S, m, t)}")
    else:
        g, b, lo, hi = map(int, sys.argv[2:6])
        for m, S in search(g, b, lo, hi):
            print(f"m={m} witness={S}")
