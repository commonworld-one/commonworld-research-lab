#!/bin/bash
# modular-golomb-cards-03 — one command per thing.
#
#   ./run_all.sh build      compile the counters (c++ and go)
#   ./run_all.sh count56    every arrangement of 13 notes in Z/56: 4 walks + the second code + orbits
#   ./run_all.sh lean       build the kernel development, print axiom closures, audit for sorry/axiom
#   ./run_all.sh check      the independent checks: predicate cross-check, and every found ruler
#   ./run_all.sh measure    the kernel's node rate on the walk (this is the cost measurement)
#   ./run_all.sh all        build + count56 + check + lean
#
# Times on this machine (arm64, 8 cores): count56 ~20 min of wall time in 4-8 parallel branches,
# lean ~6 s, measure minutes to hours depending on the moduli (see the report).
set -uo pipefail
cd "$(dirname "$0")"
export PATH="$HOME/.elan/bin:$PATH"
export ELAN_TOOLCHAIN=leanprover/lean4:v4.36.0
LEAN=lean

build() {
  c++ -O3 -std=c++20 count_exact.cpp -o count_exact || exit 1
  ( cd . && go build -o cnt56 cnt56.go ) || exit 1
  echo "built count_exact cnt56"
}

count56() {
  build
  ./sweep_count.sh 3 10 56 --jobs 7 > logs/sweep-56-strict.log 2>&1
  ./sweep_count.sh 3 10 56 --full --jobs 4 --tag m56_strict_full > logs/sweep-56-strict-full.log 2>&1
  ./sweep_count.sh 3 10 56 --soft --jobs 4 > logs/sweep-56-soft.log 2>&1
  ./sweep_count.sh 3 10 56 --soft --full --jobs 6 --tag m56_soft_full > logs/sweep-56-soft-full.log 2>&1
  ./cnt56 > logs/cnt56-strict.log 2>&1          # second code, translation classes
  cat logs/cnt56-strict.log
  python3 count_orbits.py
}

lean() {
  ( cd "$LEAN" && lake build && lake env lean AxCheck.lean )
  if grep -rn --include='*.lean' -E "\bsorry\b|\bnative_decide\b|^\s*axiom\b|\badmit\b" "$LEAN/ModularGolomb"; then
    echo "AUDIT FAILED"
  else
    echo "AUDIT: no sorry, no native_decide, no axiom, no admit"
  fi
}

check() {
  python3 crosscheck_small.py | tail -3
  python3 - <<'PY'
import sys
from itertools import cycle
sys.path.insert(0, '.')
from orbit import norm, orbit, strict_ok, soft_ok, profile
W = (0, 1, 2, 4, 8, 9, 13, 19, 21, 24, 31, 34, 40)
sets = orbit(W, 'affine')
bad = [S for S in sets if not (strict_ok(S) and soft_ok(S))]
print(f"affine orbit of the pinned witness: {len(sets)} sets, invalid: {len(bad)}")
print(f"distinct multiplicity profiles: {set(tuple(sorted(profile(S).items())) for S in sets)}")
PY
}

measure() {
  ( cd "$LEAN" && for f in measure/T1.lean measure/T2.lean; do
      echo "== $f"; ( time lake env lean "$f" ) 2>&1 | tail -4
    done )
}

case "${1:-all}" in
  build)   build ;;
  count56) count56 ;;
  lean)    lean ;;
  check)   check ;;
  measure) measure ;;
  all)     build; count56; check; lean ;;
  *) echo "usage: $0 [all|build|count56|lean|check|measure]"; exit 2 ;;
esac
