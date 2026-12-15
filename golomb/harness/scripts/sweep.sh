#!/bin/bash
# Exhaustive walk of one modulus for the (3,10) cell, split over the first nonzero note.
#
# Reflection symmetry lets the first note be taken in 1..floor(m/2), so the subtrees below are
# disjoint and together cover the entire space { S : 0 in S, smallest nonzero note <= m/2 }.
# Every subtree runs dfs_exact, which itself is a complete enumeration with only the sound
# cap prune.  A branch that reports found=0 therefore rules out its whole subtree; the total node
# count printed at the end is the documented size of the space that was walked.
#
# The run is required to be complete: every one of the floor(m/2) branches must leave a RESULT
# line, and the script exits non-zero if any is missing — a partial walk is not a refutation.
#
# usage: ./sweep.sh <m> [--soft] [--jobs 7]
set -uo pipefail
cd "$(dirname "$0")"
[ -x ./dfs_exact ] || { echo "sweep.sh: ./dfs_exact is missing — run ./run_all.sh build first" >&2; exit 1; }
M=${1:?usage: ./sweep.sh <m> [--soft] [--jobs N]}
shift
SOFT=""
JOBS=7
while [ $# -gt 0 ]; do
  case "$1" in
    --soft) SOFT="--soft" ;;
    --jobs) JOBS=$2; shift ;;
    *) echo "sweep.sh: unknown option $1" >&2; exit 2 ;;
  esac
  shift
done
TAG="m${M}${SOFT:+_soft}"
mkdir -p "logs/dfs-${TAG}"
rm -f "logs/dfs-${TAG}"/branch-*.log "logs/dfs-${TAG}"/branch-*.err
HALF=$(( M / 2 ))
# dfs_exact exits 1 when it finds a ruler and 0 when it finds none, so xargs' own status is not the
# verdict; completeness is checked from the logs below.
seq 1 "$HALF" | xargs -P "$JOBS" -I{} sh -c \
  "./dfs_exact 3 10 $M $SOFT --refl --prefix 0,{} --progress 100000000 \
     > logs/dfs-${TAG}/branch-{}.log 2> logs/dfs-${TAG}/branch-{}.err" || true
echo "SWEEP-DONE $TAG"
python3 - "$TAG" "$HALF" <<'PY'
import pathlib, re, sys
tag, expected = sys.argv[1], int(sys.argv[2])
tot = dict(nodes=0, leaves=0, cap_prunes=0)
found, branches, noresult, nolog = [], 0, [], []
for i in range(1, expected + 1):
    p = pathlib.Path(f"logs/dfs-{tag}/branch-{i}.log")
    if not p.exists():
        nolog.append(i)
        continue
    m = re.search(r"^RESULT (.*)$", p.read_text(), re.M)
    if not m:
        noresult.append(f"branch-{i}")
        continue
    d = dict(kv.split("=") for kv in m.group(1).split() if "=" in kv)
    for k in ("nodes", "leaves", "cap_prunes"):
        tot[k] += int(d[k])
    branches += 1
    if d["found"] == "1":
        found.append(d["prefix"])
print(f"branches={branches}/{expected} TOTAL {tot} found: {found or 'none'}")
bad = []
if branches != expected:
    bad.append(f"only {branches} of {expected} branches reported a RESULT")
if noresult:
    bad.append(f"no RESULT line in {', '.join(noresult[:5])}")
if nolog:
    bad.append(f"no log at all for branches {nolog[:10]}")
if bad:
    print("INCOMPLETE WALK: " + "; ".join(bad), file=sys.stderr)
    sys.exit(1)
PY
