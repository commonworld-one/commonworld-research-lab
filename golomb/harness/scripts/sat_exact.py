#!/usr/bin/env python3
"""Exact decision for the cell (g,b) at one modulus m: does Z/mZ contain g+b notes with every
nonzero shift carrying at most g sources (strict rule), or the same with the invariant-(g+1)-set
exception (soft rule)?

This is a *decision procedure*, not a search heuristic: the CNF below is equisatisfiable with the
predicate of `ModularGolomb.Note.validStrict` / `Note.valid`, so

    UNSAT  <=>  no ruler of that size exists at that modulus,
    SAT    <=>  the model decodes to an explicit ruler (printed, then checked by verify_witness.py).

Encoding
  y_x        x in S, for x in Z/m
  a_{t,x}    y_x and y_{x+t}          (a "source" of the shift t)
  x is a ruler note set iff
    * exactly g+b of the y are true,
    * for every t != 0:  sum_x a_{t,x} <= g                                (strict)
      or                 sum_x a_{t,x} <= g+1 and (a_{t,x} -> a_{t,x+t})   (soft)
  The second shape is exact: with the hard cap at g+1, the implication says the source set is
  invariant under x -> x+t, which is precisely the exception of the soft rule; and the gate literal
  f_t (f_t is forced as soon as the sum reaches g+1) keeps the implication from applying when the
  sum is <= g.

usage:
  python3 sat_exact.py <g> <b> <m_lo> <m_hi> [--rule strict|soft] [--solver kissat404] [--sym 0|1]
  python3 sat_exact.py 3 10 53 55 --rule strict
"""
import argparse, json, sys, time
from pysat.card import CardEnc, EncType
from pysat.formula import IDPool
from pysat.solvers import Solver

SOLVERS = dict(kissat404="kissat404", cadical195="cadical195", cadical153="cadical153",
               minicard="minicard", mergesat3="mergesat3", glucose4="glucose4", minisat22="minisat22")


def atmost_gated(lits, k, pool, gate=None):
    """CNF for  sum(lits) <= k  enforced only when `gate` is true (gate=None: unconditional).

    Sequential-counter (Sinz) encoding; every clause that carries the counter's force gets the
    literal `-gate` added, so with gate false the block imposes nothing and its auxiliary
    variables are inert.  Sound in both directions: with gate true it is the standard encoding,
    with gate false it excludes nothing.
    """
    lits = list(lits)
    n = len(lits)
    if k < 0:
        return [[gate]] if gate is not None else [[]]        # trivially false
    if n <= k:
        return []                                            # trivially true
    add = (lambda c: c) if gate is None else (lambda c: [-gate] + c)
    if k == 0:
        return [add([-l]) for l in lits]
    s = [[pool.id() for _ in range(k)] for _ in range(n)]    # s[i][j]: >= j+1 of first i+1 lits
    cls = [add([-lits[0], s[0][0]])]
    for j in range(1, k):
        cls.append(add([-s[0][j]]))
    for i in range(1, n):
        cls.append(add([-lits[i], s[i][0]]))
        cls.append(add([-s[i - 1][0], s[i][0]]))
        for j in range(1, k):
            cls.append(add([-lits[i], -s[i - 1][j - 1], s[i][j]]))
            cls.append(add([-s[i - 1][j], s[i][j]]))
        cls.append(add([-lits[i], -s[i - 1][k - 1]]))
    return cls


def build(g, b, m, rule, sym=1):
    """Return (clauses, n_y, y_var, pool) for the cell at modulus m."""
    n = g + b
    pool = IDPool()
    y = [pool.id() for _ in range(m)]                        # y[x] = x + 1
    cls = []
    for t in range(1, m):
        a = [pool.id() for _ in range(m)]
        for x in range(m):
            yx, yxt = y[x], y[(x + t) % m]
            cls += [[-a[x], yx], [-a[x], yxt], [a[x], -yx, -yxt]]
        if rule == "strict":
            cls += atmost_gated(a, g, pool)
        else:
            f = pool.id()
            cls += atmost_gated(a, g + 1, pool)
            cls += atmost_gated(a, g, pool, gate=-f)         # -f true => "not full" => cap g
            for x in range(m):
                cls.append([-f, -a[x], a[(x + t) % m]])      # full => sources closed under +t
    cls += CardEnc.equals(lits=y, bound=n, vpool=pool, encoding=EncType.seqcounter).clauses
    if sym:
        cls.append([y[0]])                                   # translation: force 0 in S
        cls.append([y[x] for x in range(1, m // 2 + 1)])     # reflection: min nonzero <= m/2
    return cls, n, y, pool, pool.top


def decode(model, y, m):
    pos = {l for l in model if l > 0}
    return sorted(x for x in range(m) if y[x] in pos)


def decide(g, b, m, rule, solver="kissat404", sym=1):
    cls, n, y, pool, nvars = build(g, b, m, rule, sym)
    t0 = time.time()
    stats, model = {}, None
    with Solver(name=SOLVERS[solver], bootstrap_with=cls) as s:
        sat = s.solve()
        try:
            stats = s.accum_stats()
        except Exception:
            pass
        if sat:
            model = s.get_model()
    dt = time.time() - t0
    S = decode(model, y, m) if sat else None
    return dict(g=g, b=b, m=m, n=n, rule=rule, solver=solver, sym=sym,
                verdict="SAT" if sat else "UNSAT", set=S, seconds=round(dt, 3),
                vars=nvars, clauses=len(cls), stats=stats)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("g", type=int); ap.add_argument("b", type=int)
    ap.add_argument("m_lo", type=int); ap.add_argument("m_hi", type=int)
    ap.add_argument("--rule", default="strict", choices=["strict", "soft"])
    ap.add_argument("--solver", default="kissat404")
    ap.add_argument("--sym", type=int, default=1)
    ap.add_argument("--json", action="store_true")
    a = ap.parse_args()
    out = []
    for m in range(a.m_lo, a.m_hi + 1):
        r = decide(a.g, a.b, m, a.rule, a.solver, a.sym)
        out.append(r)
        if a.json:
            print(json.dumps(r))
        else:
            print(f"({a.g},{a.b}) m={m:3d} {r['rule']:6s} {r['verdict']:5s} {r['seconds']:8.3f}s "
                  f"vars={r['vars']:6d} cls={r['clauses']:6d} S={r['set']}", flush=True)
        if r["verdict"] == "SAT" and not a.json:
            print(f"M={m} S={','.join(map(str, r['set']))}")
            break
    return 0


if __name__ == "__main__":
    sys.exit(main())
