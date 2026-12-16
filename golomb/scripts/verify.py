#!/usr/bin/env python3
"""Independent verifier for g-Golomb rulers in Z/mZ.

Deliberately slow and literal: no pruning, no symmetry reduction. Enumerates every
n-subset of Z/mZ and tests the definition directly. Mirrors `ModularGolomb.Note.allowed`:
  sources(t) = {x in S : x+t in S}
  strict rule  <=>  |sources(t)| <= g for every nonzero t
  soft rule    <=>  |sources(t)| <= g  or  (|sources(t)| == g+1 and sources_invariant)

The rule is an explicit argument — `check g b m <set> [--rule strict|soft]`, default soft — and the
line printed names the rule it applied, so a strict record and a soft record cannot be accepted by
the same verdict. Notes are canonical residues, so `check` also enforces `0 < m`, exactly `g + b`
notes, distinctness and `0 <= x < m`: a set that fails any of these is rejected instead of being
judged on residues it does not have (the earlier version called `{11, 12, 13, 14, 15}` a valid
5-note ruler at `m = 11` because every source count was zero).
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


def range_ok(g, b, S, m):
    """The canonical-space precondition: notes are exactly `g + b` distinct residues of Z/mZ."""
    if m <= 0:
        return False
    S = list(S)
    return len(S) == g + b and len(set(S)) == len(S) and all(0 <= x < m for x in S)


def valid(g, b, S, m, rule="soft"):
    """True iff `S` is a `g`-Golomb ruler in Z/mZ under `rule`."""
    if rule not in ("strict", "soft"):
        raise ValueError(f"unknown rule {rule!r}")
    if not range_ok(g, b, S, m):
        return False
    S = list(S)
    if rule == "strict":
        return all(len(sources(S, m, t)) <= g for t in range(1, m))
    return all(shift_ok(g, S, m, t) for t in range(1, m))


def search(g, b, lo, hi, rule="soft"):
    n = g + b
    out = []
    for m in range(lo, hi + 1):
        found = None
        for S in combinations(range(m), n):
            if valid(g, b, S, m, rule):
                found = list(S)
                break
        out.append((m, found))
        if found:
            break
    return out


def split_rule(argv):
    """Pull `--rule R` out of the argument list; everything else stays positional."""
    rule = "soft"
    rest = [argv[0]]
    i = 1
    while i < len(argv):
        if argv[i] == "--rule":
            if i + 1 >= len(argv):
                sys.exit("--rule needs strict or soft")
            rule = argv[i + 1]
            i += 2
        elif argv[i].startswith("--rule="):
            rule = argv[i].split("=", 1)[1]
            i += 1
        else:
            rest.append(argv[i])
            i += 1
    if rule not in ("strict", "soft"):
        sys.exit(f"unknown rule {rule!r}: use strict or soft")
    return rule, rest


if __name__ == "__main__":
    rule, argv = split_rule(sys.argv)
    if len(argv) < 2:
        sys.exit("usage: verify.py check g b m x,y,... [--rule strict|soft]\n"
                 "       verify.py search g b lo hi [--rule strict|soft]")
    if argv[1] == "check":
        g, b, m = int(argv[2]), int(argv[3]), int(argv[4])
        S = [int(x) for x in argv[5].split(",")]
        canon = range_ok(g, b, S, m)
        ok = valid(g, b, S, m, rule)
        print(f"rule={rule} g={g} b={b} m={m} S={S} canonical={canon} valid={ok}")
        if not canon:
            print("  not a canonical note set: need 0 < m, exactly g + b distinct residues in 0..m-1")
        for t in range(1, m):
            a = sources(S, m, t)
            good = len(a) <= g if rule == "strict" else shift_ok(g, S, m, t)
            print(f"  t={t:2d} r={len(a):2d} sources={a} ok={good}")
        sys.exit(0 if ok else 1)
    else:
        g, b, lo, hi = map(int, argv[2:6])
        for m, S in search(g, b, lo, hi, rule):
            print(f"m={m} witness={S}")
