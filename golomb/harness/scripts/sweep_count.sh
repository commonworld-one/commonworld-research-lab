#!/bin/bash
# Exhaustive COUNT of all (g+b)-note rulers of one modulus, split over the smallest nonzero note.
#
#   ./sweep_count.sh <g> <b> <m> [--soft] [--jobs N] [--tag NAME] [--full]
#
# Each subtree is a complete enumeration (transactional pruning only: a shift whose multiplicity
# already passes the cap kills the whole subtree, and multiplicities only grow), so the sum of the
# subtree counts is the exact number of valid sets containing 0 whose smallest nonzero note lies in
# the half range 1..floor(m/2) — the reflection-canonical half.
#
# The printed COUNT is what count_orbits.py turns into "all sets" and "orbits" numbers.  Every
# branch must leave both a RESULT and a COUNT line; the script exits non-zero otherwise, so a
# partial sweep can never be quoted as a count.
set -uo pipefail
cd "$(dirname "$0")"
[ -x ./count_exact ] || { echo "sweep_count.sh: ./count_exact is missing — run ./run_all.sh build first" >&2; exit 1; }
G=${1:?usage: ./sweep_count.sh <g> <b> <m> [--soft] [--jobs N] [--tag NAME] [--full]}
B=${2:?}
M=${3:?}
shift 3
SOFT=""; JOBS=8; TAG=""; REFL="--refl"; HALFOUT=0
while [ $# -gt 0 ]; do
  case "$1" in
    --soft) SOFT="--soft" ;;
    --jobs) JOBS=$2; shift ;;
    --tag) TAG=$2; shift ;;
    --full) REFL=""; HALFOUT=1 ;;
    *) echo "sweep_count.sh: unknown option $1" >&2; exit 2 ;;
  esac
  shift
done
TAG=${TAG:-m${M}${SOFT:+_soft}}
D="logs/count-${TAG}"
mkdir -p "$D"
rm -f "$D"/branch-*.log "$D"/branch-*.err
if [ "$HALFOUT" = 1 ]; then HALF=$(( M - 1 )); else HALF=$(( M / 2 )); fi
seq 1 "$HALF" | xargs -P "$JOBS" -I{} sh -c \
  "./count_exact $G $B $M $SOFT --zero $REFL --prefix 0,{} --progress 200000000 \
     > $D/branch-{}.log 2> $D/branch-{}.err" || true
echo "COUNT-SWEEP-DONE $TAG"
python3 - "$TAG" "$HALF" <<'PY'
import pathlib, re, sys
tag, expected = sys.argv[1], int(sys.argv[2])
tot = dict(nodes=0, leaves=0, cap_prunes=0)
valid = 0
branches = 0
prunes = {}
noresult, nolog = [], []
for i in range(1, expected + 1):
    p = pathlib.Path(f"logs/count-{tag}/branch-{i}.log")
    if not p.exists():
        nolog.append(i)
        continue
    txt = p.read_text()
    m = re.search(r"^RESULT (.*)$", txt, re.M)
    c = re.search(r"^COUNT valid_sets=(\d+)$", txt, re.M)
    if not m or not c:
        noresult.append(f"branch-{i}")
        continue
    d = dict(kv.split("=") for kv in m.group(1).split() if "=" in kv)
    for k in ("nodes", "leaves", "cap_prunes"):
        tot[k] += int(d[k])
    valid += int(c.group(1))
    branches += 1
    pr = re.search(r"^PRUNES (.*)$", txt, re.M)
    if pr:
        for item in pr.group(1).split():
            dep, frac = item.split(":")
            a, b = frac.split("/")
            pa, pb = prunes.get(int(dep), (0, 0))
            prunes[int(dep)] = (pa + int(a), pb + int(b))
print(f"branches={branches}/{expected} TOTAL {tot}")
print(f"COUNT_HALF_SPACE valid_sets={valid}")
print("PRUNES", " ".join(f"{d}:{a}/{b}" for d, (a, b) in sorted(prunes.items())))
bad = []
if branches != expected:
    bad.append(f"only {branches} of {expected} branches reported a RESULT and a COUNT")
if noresult:
    bad.append(f"no RESULT/COUNT line in {', '.join(noresult[:5])}")
if nolog:
    bad.append(f"no log at all for branches {nolog[:10]}")
if bad:
    print("INCOMPLETE COUNT: " + "; ".join(bad), file=sys.stderr)
    sys.exit(1)
PY
