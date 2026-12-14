#!/bin/bash
# judge.sh — local conjectures.io kernel verdict in one command.
#
#   judge.sh --task <task-dir> --main <Main.lean>          # real task bundle from conjectures-tasks
#   judge.sh --challenge <Challenge.lean> --main <Main.lean> [--theorem Bounty.target]
#
# Prints the verdict on stdout and writes the full log to <run-dir>/judge.log.
# Exit 0 = kernel accepts the solution, 1 = rejected, 2 = setup problem.
#
# ACCEPTED needs both halves of the comparator's answer: the success marker in its output AND
# exit status 0. The marker alone is not evidence -- a submitted body can print that string
# itself (e.g. via #eval IO.println) and then fail. A marker seen with a non-zero comparator
# status is reported as INCONSISTENT and is not an acceptance.
#
# Environment:
#   FC         formal-conjectures checkout on the pins   (default ~/.capy/work/cj/fc)
#   VALIDATOR  conjectures-validator checkout (for lean/TaskSupport.lean)
#   LEAN_NUM_THREADS  default 2 -- do not raise it on a shared machine
set -u

FC="${FC:-$HOME/.capy/work/cj/fc}"
VALIDATOR="${VALIDATOR:-$HOME/.capy/work/cj/conjectures-validator}"
export PATH="$HOME/.elan/bin:$PATH"
export ELAN_TOOLCHAIN="${ELAN_TOOLCHAIN:-leanprover/lean4:v4.35.0-rc2}"
export LEAN_NUM_THREADS="${LEAN_NUM_THREADS:-2}"

task=""; challenge=""; main=""; theorem="Bounty.target"; runs_root="${RUNS_ROOT:-$HOME/.capy/work/cj/runs}"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --task) task="$2"; shift 2 ;;
    --challenge) challenge="$2"; shift 2 ;;
    --main) main="$2"; shift 2 ;;
    --theorem) theorem="$2"; shift 2 ;;
    --runs-root) runs_root="$2"; shift 2 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

[[ -n "$main" ]] || { echo "need --main" >&2; exit 2; }
if [[ -n "$task" ]]; then
  [[ -f "$task/Challenge.lean" ]] || { echo "no Challenge.lean in $task" >&2; exit 2; }
  challenge="$task/Challenge.lean"
elif [[ -z "$challenge" ]]; then
  echo "need --task or --challenge" >&2; exit 2
fi
[[ -f "$challenge" ]] || { echo "missing $challenge" >&2; exit 2; }
[[ -d "$FC/.lake/build" ]] || { echo "formal-conjectures not built at $FC" >&2; exit 2; }
[[ -f "$VALIDATOR/lean/TaskSupport.lean" ]] || { echo "TaskSupport.lean not found under $VALIDATOR" >&2; exit 2; }

run="$runs_root/$(date +%Y%m%d-%H%M%S)-$$"
mkdir -p "$run/lean"
cp "$VALIDATOR/lean/TaskSupport.lean" "$run/lean/TaskSupport.lean"

cat > "$run/lake-toolchain" <<'EOF'
leanprover/lean4:v4.35.0-rc2
EOF
mv "$run/lake-toolchain" "$run/lean-toolchain"

cat > "$run/lakefile.toml" <<'EOF'
name = "judged"
defaultTargets = ["Challenge", "Solution"]

[[require]]
name = "formal_conjectures"
path = "FC_PATH"

[[lean_lib]]
name = "TaskSupport"
srcDir = "lean"

[[lean_lib]]
name = "Challenge"
srcDir = "."
globs = ["Challenge"]

[[lean_lib]]
name = "Solution"
srcDir = "."
globs = ["Solution"]
EOF
python3 - "$run/lakefile.toml" "$FC" <<'PY'
import sys
path, fc = sys.argv[1], sys.argv[2]
text = open(path).read().replace("FC_PATH", fc)
open(path, "w").write(text)
PY

# Path-only overrides for the whole pinned graph: without them Lake clones mathlib into the
# run directory and rebuilds it from source (~2 h) instead of reusing the built oleans.
python3 - "$run/lake-manifest.json" "$FC" <<'PY'
import json, sys
out_path, fc = sys.argv[1], sys.argv[2]
m = json.load(open(f"{fc}/lake-manifest.json"))
pkgs = [{"type": "path", "scope": "", "name": p["name"], "manifestFile": "lake-manifest.json",
         "inherited": False, "dir": f"{fc}/.lake/packages/{p['name']}",
         "configFile": p.get("configFile", "lakefile.lean")} for p in m["packages"]]
pkgs.append({"type": "path", "scope": "", "name": "formal_conjectures",
             "manifestFile": "lake-manifest.json", "inherited": False, "dir": fc,
             "configFile": "lakefile.toml"})
json.dump({"version": m["version"], "packagesDir": ".lake/packages", "packages": pkgs,
           "name": "judged", "lakeDir": ".lake", "fixedToolchain": False},
          open(out_path, "w"), indent=2)
PY

cp "$challenge" "$run/Challenge.lean"
cat > "$run/comparator.json" <<EOF
{
  "challenge_module": "Challenge",
  "definition_names": [],
  "enable_nanoda": false,
  "permitted_axioms": ["propext", "Quot.sound", "Classical.choice"],
  "solution_module": "Solution",
  "theorem_names": ["$theorem"]
}
EOF

# Solution.lean is the trusted header, then the submitted body, then the trusted footer.
if [[ -n "$task" ]]; then
  cat "$task/SolutionHeader.lean.txt" "$main" "$task/SolutionFooter.lean.txt" > "$run/Solution.lean"
else
  { printf 'import Mathlib\n\nnamespace Bounty\n\n'; cat "$main"; printf '\nend Bounty\n'; } > "$run/Solution.lean"
fi

{
  echo "# judge.sh run $(date -u +%FT%TZ)"
  echo "# challenge: $challenge  sha256 $(shasum -a 256 "$challenge" | awk '{print $1}')"
  echo "# main:      $main  sha256 $(shasum -a 256 "$main" | awk '{print $1}')"
  echo "# theorem:   $theorem"
} > "$run/judge.log"

cd "$run" || exit 2
start=$(date +%s)
lake build Challenge >> judge.log 2>&1
build_rc=$?
lake comparator --config comparator.json --inadvisably-no-sandbox >> judge.log 2>&1
rc=$?
echo "SECONDS=$(( $(date +%s) - start )) BUILD_RC=$build_rc COMPARATOR_RC=$rc" >> judge.log

if grep -q 'Your solution is okay!' judge.log && [[ $rc -eq 0 && $build_rc -eq 0 ]]; then
  verdict=ACCEPTED
elif grep -q 'Your solution is okay!' judge.log; then
  verdict="INCONSISTENT (marker seen, comparator rc=$rc)"
  [[ $build_rc -ne 0 ]] && verdict="INCONSISTENT (marker seen, comparator rc=$rc, build rc=$build_rc)"
elif grep -q "Illegal axiom detected" judge.log; then
  verdict="REJECTED (axiom)"
elif grep -q 'error' judge.log; then
  verdict="REJECTED (build/statement)"
else
  verdict="UNKNOWN (rc=$rc)"
fi
echo "verdict: $verdict"
echo "run: $run"
echo "log: $run/judge.log"
[[ "$verdict" == ACCEPTED ]] && exit 0
exit 1
