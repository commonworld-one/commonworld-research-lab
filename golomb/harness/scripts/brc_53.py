#!/usr/bin/env python3
"""m = 53 is impossible for the (3,10) cell — a proof, not a search.

At m = 53 a strict ruler of 13 notes would have

    sum over the 52 nonzero shifts of r(t)  =  13 * 12  =  156  =  3 * 52,

and since every r(t) <= 3, each of the 52 shifts carries **exactly** three pairs.  That is the
definition of a cyclic (53, 13, 3) difference set, i.e. of a symmetric 2-(53,13,3) design whose
automorphism group contains a 53-cycle.

Bruck-Ryser-Chowla: if a symmetric 2-(v,k,λ) design exists with v odd, then

    z^2 = (k - λ) x^2 + (-1)^((v-1)/2) λ y^2

has a solution in integers (x,y,z), not all zero.  Here v = 53, k = 13, λ = 3, (v-1)/2 = 26, so

    z^2 = 10 x^2 + 3 y^2.

Reduce modulo 5: z^2 ≡ 3 y^2 (mod 5).  The squares mod 5 are 0, 1, 4 while 3 y^2 is 0, 3 or 2, so
y ≡ 0 and z ≡ 0 (mod 5).  Writing y = 5y', z = 5z' gives 25 z'^2 = 10 x^2 + 75 y'^2, i.e.
5 z'^2 = 2 x^2 + 15 y'^2, and modulo 5 that gives 2 x^2 ≡ 0, so x ≡ 0 (mod 5).  A primitive solution
therefore has 5 dividing x, y and z, which is a contradiction.

This script checks the two computational halves of that argument: that the counting identity really
forces a difference set at m = 53, and that the Diophantine equation has no solution in a range far
beyond what a coincidence would produce (the descent above is what makes it a proof).

usage: python3 brc_53.py [--range 20000]
"""
import argparse


def forces_difference_set(g, b, m):
    n = g + b
    total = n * (n - 1)
    capacity = g * (m - 1)
    return total, capacity, total == capacity


def bounded_solutions(limit, a=10, b=3):
    """Solutions to z² = a x² + b y² with nonnegative coordinates up to limit, not all zero."""
    squares = {}
    for z in range(limit + 1):
        squares[z * z] = z
    hits = []
    for x in range(0, limit + 1):
        ax = a * x * x
        if ax > limit * limit:
            break
        for y in range(0, limit + 1):
            val = ax + b * y * y
            if val > limit * limit:
                break
            if val and val in squares:
                hits.append((x, y, squares[val]))
    return hits


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--range", type=int, default=20000)
    a = ap.parse_args()
    g, b, m = 3, 10, 53
    total, capacity, eq = forces_difference_set(g, b, m)
    print(f"[1] cell ({g},{b}) at m = {m}: sum of r(t) over the {m - 1} nonzero shifts = 13*12 = {total}; "
          f"capacity 3 per shift = {capacity}; equality: {eq}")
    print(f"    => every nonzero shift carries exactly 3 pairs  =>  cyclic ({m}, 13, 3) difference set")
    print(f"[2] symmetric 2-({m},13,3) design: k(k-1) = {13 * 12} = λ(v-1) = {3 * (m - 1)}: "
          f"{13 * 12 == 3 * (m - 1)}")
    print(f"[3] Bruck-Ryser-Chowla equation: z^2 = {13 - 3} x^2 + {3} y^2   (v odd, (v-1)/2 = {(m - 1) // 2} even)")
    squares_mod5 = sorted({pow(x, 2, 5) for x in range(5)})
    three_sq_mod5 = sorted({(3 * pow(y, 2, 5)) % 5 for y in range(5)})
    print(f"    squares mod 5 = {squares_mod5}; 3*y^2 mod 5 = {three_sq_mod5}; "
          f"intersection = {sorted(set(squares_mod5) & set(three_sq_mod5))}")
    print("    z^2 ≡ 3y^2 (mod 5) forces y ≡ z ≡ 0 (mod 5); then 5 z'^2 = 2x^2 + 15y'^2 forces x ≡ 0 (mod 5):")
    ok = True
    for y in range(5):
        for z in range(5):
            if (z * z - 3 * y * y) % 5 == 0 and not (y == 0 and z == 0):
                ok = False
    print(f"    checked over all residues: only y = z = 0 satisfies it: {ok}")
    step_ok = True
    for x in range(5):
        for y in range(5):
            for z in range(5):
                if (5 * z * z - (2 * x * x + 15 * y * y)) % 5 == 0 and x != 0:
                    step_ok = False
    print(f"    second step: 5 z'^2 ≡ 2x^2 (mod 5) forces x ≡ 0 (mod 5): {step_ok}")
    control = bounded_solutions(5, 9, 4)
    if not (eq and ok and step_ok and (1, 2, 5) in control):
        raise SystemExit("BRC arithmetic or positive control did not pass")
    print("[control] z^2 = 9 x^2 + 4 y^2 admits (1, 2, 5): 25 = 9 + 16")
    hits = bounded_solutions(a.range)
    if hits:
        raise SystemExit(f"unexpected solution(s) contradict the obstruction: {hits}")
    print(f"[4] brute force on z^2 = 10x^2 + 3y^2 for 0 <= x,y <= {a.range}: solutions {hits}")
    print()
    print("VERDICT: m = 53 carries no 13-note 3-Golomb ruler, under the strict rule and (since "
          "gcd(4,53) = 1, so no nonzero shift admits an invariant 4-set) under the soft rule as well.")


if __name__ == "__main__":
    main()
