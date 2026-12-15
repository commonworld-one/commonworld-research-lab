#!/usr/bin/env python3
"""Decide a modulus by splitting on the coset profile of a subgroup — a complete decomposition.

The point is that the profile is tiny: a note set S of size n in Z/m distributes over the q cosets
of a subgroup H as a vector (m_0..m_{q-1}) of weight n, and every solution has one of these
vectors.  Two elementary counting facts prune the list hard (see coset_profiles.py):

    sum_j m_j (m_j - 1) <= g (e - 1)        and       sum_j m_j m_{j+a} <= g e

where e = |H|.  What is left is a short list of profiles, and for each of them the search is much
smaller: the CNF gets `sum over the coset = m_j` on every coset, which pins down where the notes are.

    SAT on one branch   -> a witness (printed, then checked by verify_witness.py)
    UNSAT on every branch -> the modulus is impossible, and the argument is a *finite* cover:
                             the list of profiles printed below is the whole case split.

usage: python3 cube_profiles.py <g> <b> <m> [--rule strict|soft] [--order e] [--jobs 3]
"""
import argparse, json, multiprocessing as mp, pathlib, sys, time
from pysat.card import CardEnc, EncType
from pysat.solvers import Solver

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from sat_exact import build as build_cnf, decode                       # noqa: E402
from coset_profiles import profiles as all_profiles, check as profile_ok  # noqa: E402


def solve_branch(args):
    g, b, m, rule, order, prof, solver = args
    cls, n, y, pool, _ = build_cnf(g, b, m, rule, sym=1)
    q = m // order
    # H = {0, q, 2q, ...} (multiples of q), so coset j = {j, j+q, j+2q, ...}: step q, q cosets
    for j in range(q):
        lits = [y[j + q * k] for k in range(order)]
        cls += CardEnc.equals(lits=lits, bound=prof[j], vpool=pool,
                              encoding=EncType.seqcounter).clauses
    t0 = time.time()
    with Solver(name=solver, bootstrap_with=cls) as s:
        sat = s.solve()
        model = s.get_model() if sat else None
    S = decode(model, y, m) if sat else None
    return dict(profile=list(prof), verdict="SAT" if sat else "UNSAT", set=S,
                seconds=round(time.time() - t0, 2))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("g", type=int); ap.add_argument("b", type=int); ap.add_argument("m", type=int)
    ap.add_argument("--rule", default="strict")
    ap.add_argument("--order", type=int, help="subgroup order (default: largest proper)")
    ap.add_argument("--jobs", type=int, default=3)
    ap.add_argument("--solver", default="kissat404")
    ap.add_argument("--timeout", type=int, default=0, help="per-branch seconds (0 = none)")
    ap.add_argument("--out", default="")
    a = ap.parse_args()
    n = a.g + a.b
    m = a.m
    if m <= 0 or a.g <= 0 or a.b < 0:
        ap.error("need positive modulus and g, and nonnegative b")
    order = a.order if a.order is not None else max((d for d in range(1, m) if m % d == 0), default=1)
    if order <= 0 or m % order:
        ap.error("subgroup order must be a positive divisor of the modulus")
    q = m // order
    cand = [p for p in all_profiles(n, q, order) if profile_ok(m, n, a.g, p, a.rule)]
    print(f"cell ({a.g},{a.b}) m={m} rule={a.rule}: subgroup of order {order} (q={q} cosets), "
          f"{len(cand)} profiles survive the coset counting constraints", flush=True)
    t0 = time.time()
    work = [(a.g, a.b, m, a.rule, order, p, a.solver) for p in cand]
    if a.timeout:
        results = []
        for w in work:
            with mp.get_context("fork").Pool(1) as pool:
                r = pool.apply_async(solve_branch, (w,))
                results.append(r.get(timeout=a.timeout))
    else:
        with mp.get_context("fork").Pool(a.jobs) as pool:
            results = pool.map(solve_branch, work, chunksize=1)
    dt = time.time() - t0
    sats = [r for r in results if r["verdict"] == "SAT"]
    for r in results:
        if r["verdict"] == "SAT":
            print("SAT profile", r["profile"], "S=", r["set"], f"{r['seconds']}s", flush=True)
    print(f"branches={len(results)} SAT={len(sats)} UNSAT={len(results) - len(sats)} total={dt:.1f}s")
    print("VERDICT", "SAT" if sats else "UNSAT", "(cover complete: every profile was decided)"
          if len(results) == len(cand) else "(INCOMPLETE)")
    out = a.out or f"cube-{a.g}-{a.b}-{m}-{a.rule}.json"
    (HERE / out).write_text(json.dumps(dict(cell=[a.g, a.b], m=m, rule=a.rule, order=order,
                                           profiles=len(cand), results=results,
                                           seconds=round(dt, 1)), indent=1))
    print("wrote", out)


if __name__ == "__main__":
    main()
