#!/bin/bash
# modular-golomb-cards-03 — one command per thing.
#
#   ./run_all.sh build        compile the counters: count_exact and dfs_exact (C++), cnt56 (Go)
#   ./run_all.sh count56      every arrangement of 13 notes in Z/56: 4 walks + the second code + orbits
#   ./run_all.sh cell g b     one cell (g,b) from its counting bound up, both rules (via cells.py)
#   ./run_all.sh sweep m      one modulus of the (3,10) row, both rules (via sweep.sh)
#   ./run_all.sh lean         build the kernel development, print axiom closures, audit for sorry/axiom
#   ./run_all.sh check        the independent checks: predicate cross-check, and every found ruler
#   ./run_all.sh measure      the kernel's node rate on the walk (this is the cost measurement)
#   ./run_all.sh asan         AddressSanitizer build of both counters, run on a 17-note cell
#   ./run_all.sh all          build + count56 + check + lean
#
# Everything runs from this directory and writes its logs under ./logs (created on demand), so a
# clean checkout needs only a C++17 compiler, Go and python3 (+ pysat for the CNF in cells.py).
# Every step that fails makes the script fail: there is no path where a missing tool, a failed
# build or a failed check still ends in a zero exit status.
#
# Times on this machine (arm64, 8 cores): count56 ~20 min of wall time in 4-8 parallel branches,
# lean ~6 s, measure minutes to hours depending on the moduli (see the report).
set -uo pipefail
cd "$(dirname "$0")"
mkdir -p logs
export PATH="$HOME/.elan/bin:$PATH"
export ELAN_TOOLCHAIN=leanprover/lean4:v4.36.0
LEAN=../lean
FAILED=0

die() { echo "FAILED: $*" >&2; exit 1; }

need() {
  command -v "$1" >/dev/null 2>&1 || die "$1 is required and was not found on PATH"
}

build() {
  need c++
  c++ -O3 -std=c++20 count_exact.cpp -o count_exact || die "count_exact did not compile"
  c++ -O3 -std=c++20 dfs_exact.cpp -o dfs_exact || die "dfs_exact did not compile"
  if command -v go >/dev/null 2>&1; then
    go build -o cnt56 cnt56.go || die "cnt56 did not build"
    echo "built count_exact dfs_exact cnt56"
  else
    echo "built count_exact dfs_exact (go not found: cnt56 and ./run_all.sh count56 are skipped)" >&2
  fi
}

count56() {
  # The orbit census reads cnt56-solutions.txt, which only the Go counter writes: without Go the four
  # walks would run for ten minutes and then count_orbits.py would have nothing to read. Say so first.
  need go
  build
  ./sweep_count.sh 3 10 56 --jobs 7 > logs/sweep-56-strict.log 2>&1 ||
    die "sweep_count.sh strict did not finish (see logs/sweep-56-strict.log)"
  ./sweep_count.sh 3 10 56 --full --jobs 4 --tag m56_strict_full \
    > logs/sweep-56-strict-full.log 2>&1 || die "sweep_count.sh strict full did not finish"
  ./sweep_count.sh 3 10 56 --soft --jobs 4 > logs/sweep-56-soft.log 2>&1 ||
    die "sweep_count.sh soft did not finish (see logs/sweep-56-soft.log)"
  ./sweep_count.sh 3 10 56 --soft --full --jobs 6 --tag m56_soft_full \
    > logs/sweep-56-soft-full.log 2>&1 || die "sweep_count.sh soft full did not finish"
  if [ -x ./cnt56 ]; then
    ./cnt56 > logs/cnt56-strict.log 2>&1 || die "cnt56 did not finish"
    cat logs/cnt56-strict.log
  fi
  python3 count_orbits.py || die "count_orbits.py did not finish"
}

cell() {
  [ $# -eq 2 ] || die "usage: $0 cell <g> <b>"
  need python3
  python3 -c "import pysat" 2>/dev/null || die "python-sat (pysat) is required by cells.py: pip install python-sat"
  [ -x ./dfs_exact ] || build          # cells.py decides every UNSAT row with the walk as well
  python3 cells.py --cells "$1,$2" --out "cells-$1-$2.json" || die "cells.py did not finish"
}

sweep() {
  [ $# -ge 1 ] || die "usage: $0 sweep <m> [--jobs N]"
  build
  ./sweep.sh "$@" || die "sweep.sh did not finish"
  ./sweep.sh "$@" --soft || die "sweep.sh --soft did not finish"
}

lean() {
  [ -d "$LEAN" ] || die "no Lean project at $LEAN"
  need lake
  ( cd "$LEAN" && lake build ) || die "lake build failed"
  ( cd "$LEAN" && lake env lean AxCheck.lean ) || die "AxCheck.lean failed"
  local hits
  hits=$(grep -rn --include='*.lean' -E "\bsorry\b|\bnative_decide\b|^\s*axiom\b|\badmit\b" "$LEAN/ModularGolomb")
  if [ -n "$hits" ]; then
    echo "$hits"
    die "audit: the development still contains sorry, native_decide, axiom or admit"
  fi
  echo "AUDIT: no sorry, no native_decide, no axiom, no admit"
}

check() {
  need python3
  [ -x ./dfs_exact ] || die "dfs_exact is missing: run ./run_all.sh build first"
  python3 crosscheck_small.py || die "crosscheck_small.py reported a disagreement"
  python3 check_witnesses.py || die "a witness in ../records does not pass the literal checker"
  python3 verify.py check 3 10 56 0,1,2,4,8,9,13,19,21,24,31,34,40 --rule strict ||
    die "the pinned witness does not pass the literal checker"
  python3 - <<'PY' || die "the orbit check failed"
import sys
sys.path.insert(0, '.')
from orbit import orbit, strict_ok, soft_ok, profile
W = (0, 1, 2, 4, 8, 9, 13, 19, 21, 24, 31, 34, 40)
sets = orbit(W, 'affine')
bad = [S for S in sets if not (strict_ok(S) and soft_ok(S))]
print(f"affine orbit of the pinned witness: {len(sets)} sets, invalid: {len(bad)}")
print(f"distinct multiplicity profiles: {set(tuple(sorted(profile(S).items())) for S in sets)}")
if bad:
    sys.exit(1)
PY
}

measure() {
  [ -d "$LEAN" ] || die "no Lean project at $LEAN"
  need lake
  for f in measure/T1.lean measure/T2.lean; do
    echo "== $f"
    ( cd "$LEAN" && time lake env lean "$f" ) 2>&1 | tail -4
    [ "${PIPESTATUS[0]}" -eq 0 ] || die "lake env lean $f failed — the measurement is incomplete"
  done
}

asan() {
  need c++
  command -v c++ >/dev/null 2>&1 || die "a C++ compiler is required"
  c++ -O1 -g -fsanitize=address -std=c++20 dfs_exact.cpp -o dfs_exact.asan ||
    die "dfs_exact did not compile under AddressSanitizer"
  c++ -O1 -g -fsanitize=address -std=c++20 count_exact.cpp -o count_exact.asan ||
    die "count_exact did not compile under AddressSanitizer"
  # a 17-note cell is the case a fixed-size rollback buffer got wrong: 2 (n - 1) = 32 entries at the
  # deepest level, and the buffer was 32 slots while the loop also wrote the 33rd and 34th. The other
  # two are ordinary cells, small enough that AddressSanitizer's slowdown does not matter here.
  # dfs_exact exits 1 when it finds a ruler, so its success is "0 or 1", never 2 or a sanitizer abort.
  walk_ok() {
    ./dfs_exact.asan "$@" > /dev/null
    local rc=$?
    [ "$rc" -le 1 ] || die "dfs_exact.asan failed on: $*"
  }
  walk_ok 17 1 18
  ./count_exact.asan 17 1 18 --zero > /dev/null || die "count_exact.asan failed on a 17-note cell"
  walk_ok 4 6 23 --refl
  ./count_exact.asan 4 6 24 --zero --refl --prefix 0,1 > /dev/null ||
    die "count_exact.asan failed on (4,6) at m = 24"
  # a modulus past the old fixed bound: the per-shift arrays were 256 entries and were written before
  # enumeration started, so any m > 256 corrupted memory instead of being refused.
  ./count_exact.asan 2 1 257 --zero > /dev/null || die "count_exact.asan failed at m = 257"
  walk_ok 2 1 257
  ./count_exact.asan 5 5 8 --zero > /dev/null 2>&1 && die "count_exact accepted more notes than residues"
  ./count_exact.asan 2 3 0 --zero > /dev/null 2>&1 && die "count_exact accepted a zero modulus"
  echo "ASAN: no error on a 17-note cell, on (4,6) at m = 23/24, or at m = 257; the invalid cells are refused"
}

case "${1:-all}" in
  build)   build ;;
  count56) count56 ;;
  cell)    shift; cell "$@" ;;
  sweep)   shift; sweep "$@" ;;
  lean)    lean ;;
  check)   check ;;
  measure) measure ;;
  asan)    asan ;;
  all)     build && count56 && check && lean ;;
  *) echo "usage: $0 [all|build|count56|cell g b|sweep m|lean|check|measure|asan]"; exit 2 ;;
esac
