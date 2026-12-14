#!/usr/bin/env bash
# judge.sh — reproduce a local kernel verdict for a task in the distinct-chords Proving Ground goal.
#
#   judge/judge.sh --goal <checkout> --name chk_m52 \
#       --statement "¬ DistinctChords.Fits 13 52" \
#       --proof <below_56_m52.lean> \
#       --apply DistinctChords.Below56.not_fits_52
#
# With --apply omitted the proof file must declare the challenge theorem itself, which is how an
# answer is usually written (it imports the goal's statements and states the goal's theorem).
#
# The goal is the maintainers' checkout of colpg/proving-ground-distinct-chords at the commit that
# the task names. Its own `lean-toolchain` selects Lean; its own `lake comparator --paranoid` is
# the checker that the platform runs. The script stages two files in that checkout — a challenge
# with the statement and `sorry` (Problems/<name>.lean) and the answer (Proofs/<name>.lean, the
# proof file plus one application line) — runs the comparator, and removes both files again. It
# refuses to overwrite a file that already exists.
#
# Exit 0 only when the comparator prints "Your solution is okay!" and exits 0. A marker seen with a
# non-zero comparator status is reported as INCONSISTENT and is not an acceptance.
#
# On Linux the goal's own tools/build.sh --judge runs the same comparator inside bubblewrap. That
# is the sandboxed path and is preferred for files you did not write. This script calls the
# comparator directly, with the same arguments, so it also runs on macOS; it prints a warning
# because Lean may run code while it builds an answer.
set -uo pipefail

goal=""; name=""; statement=""; proof=""; apply_theorem=""; theorem_name=""
ns="DistinctChords"; import_line="DistinctChords.Statements"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --goal) goal="$2"; shift 2 ;;
    --name) name="$2"; shift 2 ;;
    --statement) statement="$2"; shift 2 ;;
    --proof) proof="$2"; shift 2 ;;
    --apply) apply_theorem="$2"; shift 2 ;;
    --theorem) theorem_name="$2"; shift 2 ;;
    --namespace) ns="$2"; shift 2 ;;
    --import) import_line="$2"; shift 2 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done
[[ -n "$goal" && -n "$name" && -n "$statement" && -n "$proof" ]] \
  || { echo "need --goal --name --statement --proof (and --apply for a helper theorem)" >&2; exit 2; }
[[ -d "$goal" ]] || { echo "no goal checkout at $goal" >&2; exit 2; }
[[ -f "$proof" ]] || { echo "no proof file at $proof" >&2; exit 2; }
[[ -f "$goal/lean-toolchain" ]] || { echo "$goal has no lean-toolchain" >&2; exit 2; }
theorem_name="${theorem_name:-$ns.$name}"

challenge="$goal/Problems/$name.lean"
answer="$goal/Proofs/$name.lean"
[[ -e "$challenge" ]] && { echo "$challenge already exists; choose another --name" >&2; exit 2; }
[[ -e "$answer" ]] && { echo "$answer already exists; choose another --name" >&2; exit 2; }

run="$(mktemp -d "${TMPDIR:-/tmp}/raas-judge-XXXXXX")"
mkdir -p "$goal/Problems" "$goal/Proofs"
cleanup() { rm -f "$challenge" "$answer"; rmdir "$goal/Proofs" 2>/dev/null; }
trap cleanup EXIT

cat > "$challenge" <<EOF
import $import_line

theorem $theorem_name : $statement := sorry
EOF

if [[ -n "$apply_theorem" ]]; then
  {
    cat "$proof"
    echo
    echo "theorem $theorem_name : $statement :="
    echo "  $apply_theorem"
  } > "$answer"
else
  cat "$proof" > "$answer"
fi
[[ -f "$answer" ]] || { echo "could not write $answer" >&2; exit 2; }

cat > "$run/judge.json" <<EOF
{
  "challenge_module": "Problems.$name",
  "solution_module": "Proofs.$name",
  "theorem_names": ["$theorem_name"],
  "permitted_axioms": ["propext", "Quot.sound", "Classical.choice"]
}
EOF

sha() { if command -v shasum > /dev/null; then shasum -a 256 "$1" | awk '{print $1}'; else sha256sum "$1" | awk '{print $1}'; fi; }

{
  echo "# judge.sh run $(date -u +%FT%TZ)"
  echo "# goal: $goal  lean-toolchain $(head -1 "$goal/lean-toolchain")"
  echo "# proof: $proof  sha256 $(sha "$proof")"
  echo "# statement: $statement"
  echo "# applies: ${apply_theorem:-the proof file declares the challenge theorem}"
} > "$run/judge.log"

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "warning: not Linux, so the goal's bubblewrap sandbox is not in force; run this on a checkout you trust" >&2
fi

export PATH="$HOME/.elan/bin:$PATH"
start=$(date +%s)
(cd "$goal" && lake comparator --paranoid --inadvisably-no-sandbox --config "$run/judge.json") >> "$run/judge.log" 2>&1
rc=$?
echo "SECONDS=$(( $(date +%s) - start )) COMPARATOR_RC=$rc" >> "$run/judge.log"

if grep -q 'Your solution is okay!' "$run/judge.log" && [[ $rc -eq 0 ]]; then
  echo "verdict: ACCEPTED"
  tail -n 20 "$run/judge.log"
  echo "log: $run/judge.log"
  exit 0
fi
if grep -q 'Your solution is okay!' "$run/judge.log"; then
  echo "verdict: INCONSISTENT (marker seen, comparator exit $rc)"
  tail -n 40 "$run/judge.log"
  echo "log: $run/judge.log"
  exit 1
fi
echo "verdict: REFUSED (comparator exit $rc)"
tail -n 40 "$run/judge.log"
echo "log: $run/judge.log"
exit 1
