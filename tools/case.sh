#!/usr/bin/env bash
# case.sh — the case pipeline: pose a claim, get a kernel verdict, record it, re-check it.
#
#   tools/case.sh new   <statement.lean> --proof <body.lean> --id <id> --family <f> --title <t>
#   tools/case.sh probe <statement.lean> --proof <body.lean> [--kind core|conjectures] [--log FILE]
#   tools/case.sh check <id>|--all [--replay|--no-replay]
#   tools/case.sh index
#   tools/case.sh list
#
# The checker is `lake comparator`, the judge that ships inside the Lean toolchain itself, run with
# --inadvisably-no-sandbox because its sandbox wrapper is a Linux one. No Docker, no account, no
# credits, no network once the toolchain is on disk.
#
# Two project shapes:
#   core          a self-contained Lean project with no imports; a verdict costs about 13 s
#   conjectures   Lean + Mathlib with the trusted `import Mathlib` / `namespace Bounty` header,
#                 judged through research/lean-formalization/judge/judge.sh; a verdict costs about
#                 9 min, almost all of it the comparator replaying the pinned dependency graph
#
# Environment:
#   FC                built formal-conjectures checkout on the pins (default ~/.capy/work/cj/fc)
#   WORKROOT          scratch directory (default ~/.capy/work/cases)
#   LEAN_BIN          directory holding lean and lake (default ~/.elan/bin)
#   LEAN_NUM_THREADS  default 2 -- one lake build at a time on a shared machine
#
# Exit codes: 0 the checker said what the record says, 1 it did not, 2 usage or setup problem.
set -uo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
CASES="$ROOT/cases"
FC=${FC:-$HOME/.capy/work/cj/fc}
WORKROOT=${WORKROOT:-$HOME/.capy/work/cases}
export PATH="${LEAN_BIN:-$HOME/.elan/bin}:$PATH"
export LEAN_NUM_THREADS=${LEAN_NUM_THREADS:-2}

CORE_LEAN="leanprover/lean4:v4.35.0-rc2"
CONJ_LEAN="leanprover/lean4:v4.35.0-rc2"
DEFAULT_AXIOMS='["propext", "Quot.sound", "Classical.choice"]'

die() { echo "case.sh: $*" >&2; exit 2; }
sha() { shasum -a 256 "$1" | awk '{print $1}'; }

# jget <case.json> <dotted.key> -> value, empty when absent
jget() {
  python3 - "$1" "$2" <<'PY'
import json, sys
d = json.load(open(sys.argv[1], encoding='utf-8'))
for key in sys.argv[2].split('.'):
    if isinstance(d, dict) and key in d:
        d = d[key]
    else:
        d = None
        break
if isinstance(d, (dict, list)):
    print(json.dumps(d))
elif d is None:
    print('')
else:
    print(d)
PY
}

# pget <params-json> <key> -> string value of a run.params field
pget() {
  python3 - "$1" "$2" <<'PY'
import json, sys
d = json.loads(sys.argv[1] or '{}')
v = d.get(sys.argv[2])
print('' if v is None else v)
PY
}

lean_commit() {
  ELAN_TOOLCHAIN="${1:-$CORE_LEAN}" lean --version | sed -n 's/.*commit \([0-9a-f]\{40\}\).*/\1/p'
}

core_params() {
  python3 - "$CORE_LEAN" <<'PY'
import json, sys
print(json.dumps({"lean": sys.argv[1],
                  "glue_header": "namespace Bounty",
                  "glue_footer": "end Bounty",
                  "permitted_axioms": '["propext", "Quot.sound", "Classical.choice"]'}))
PY
}

usage() { sed -n '2,26p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; }

# ---------------------------------------------------------------- the checker

# run_checker <kind> <statement> <body> <log> <params-json> <theorem>
# Writes one run into <log>: the pinned inputs, the build and comparator output, SECONDS / RCs.
# Returns the comparator exit status.
run_checker() {
  local kind=$1 statement=$2 body=$3 log=$4 params=$5 theorem=$6
  local tmp; tmp=$(mktemp -d "${TMPDIR:-/tmp}/case-run-XXXXXX") || die "cannot make a temp dir"

  local rc=0 build_rc=0 start tl
  tl=$(pget "$params" lean); [[ -n "$tl" ]] || tl="$CONJ_LEAN"
  start=$(date +%s)

  {
    echo "# case.sh run $(date -u +%FT%TZ)"
    echo "# kind:      $kind"
    echo "# statement: $(basename "$statement")  sha256 $(sha "$statement")"
    echo "# body:      $(basename "$body")  sha256 $(sha "$body")"
    echo "# theorem:   $theorem"
    echo "# lean:      $(ELAN_TOOLCHAIN="$tl" lean --version | head -1)"
    echo
  } > "$log"

  case "$kind" in
    core)
      local header footer
      header=$(pget "$params" glue_header)
      footer=$(pget "$params" glue_footer)
      printf '%s\n' "$(pget "$params" lean)" > "$tmp/lean-toolchain"
      cat > "$tmp/lakefile.toml" <<'TOML'
name = "judged"
defaultTargets = ["Challenge", "Solution"]

[[lean_lib]]
name = "Challenge"
srcDir = "."
globs = ["Challenge"]

[[lean_lib]]
name = "Solution"
srcDir = "."
globs = ["Solution"]
TOML
      cp "$statement" "$tmp/Challenge.lean"
      : > "$tmp/Solution.lean"
      [[ -n "$header" ]] && printf '%s\n\n' "$header" >> "$tmp/Solution.lean"
      cat "$body" >> "$tmp/Solution.lean"
      [[ -n "$footer" ]] && printf '\n%s\n' "$footer" >> "$tmp/Solution.lean"
      printf '{"challenge_module": "Challenge", "definition_names": [], "enable_nanoda": false, "permitted_axioms": %s, "solution_module": "Solution", "theorem_names": ["%s"]}\n' \
        "$(pget "$params" permitted_axioms)" "$theorem" > "$tmp/comparator.json"
      ( cd "$tmp" && lake build ) >> "$log" 2>&1
      build_rc=$?
      ( cd "$tmp" && lake comparator --paranoid --inadvisably-no-sandbox --config comparator.json ) >> "$log" 2>&1
      rc=$?
      ;;
    conjectures)
      # judge.sh already glues the trusted header and footer and applies the "marker and a zero
      # status" rule, so there is no second implementation of either here.
      local runlog; runlog="$tmp/judge.out"
      "$ROOT/research/lean-formalization/judge/judge.sh" \
        --challenge "$statement" --main "$body" --theorem "$theorem" \
        --runs-root "$tmp/runs" > "$runlog" 2>&1
      rc=$?
      local inner
      inner=$(grep -m1 '^log: ' "$runlog" | sed 's/^log: //')
      if [[ -n "$inner" && -f "$inner" ]]; then cat "$inner" >> "$log"; else cat "$runlog" >> "$log"; fi
      build_rc=$(grep -o 'BUILD_RC=[0-9]*' "$log" | tail -1 | cut -d= -f2)
      ;;
    goal)
      # An upstream goal repository with its own comparator setup. Inputs come from run.params:
      # repo, commit, challenge_path, solution_path, and the module names.
      local repo commit cpath spath bridge gdir work cfg
      repo=$(pget "$params" repo); commit=$(pget "$params" commit)
      cpath=$(pget "$params" challenge_path); spath=$(pget "$params" solution_path)
      bridge=$(pget "$params" bridge)
      [[ -n "$repo" && -n "$commit" && -n "$cpath" && -n "$spath" ]] || {
        echo "case.sh: goal kind needs repo, commit, challenge_path, solution_path" >&2; return 2; }
      gdir="$WORKROOT/goals/$(basename "$repo" .git)"
      if [[ ! -d "$gdir/.git" ]]; then
        mkdir -p "$WORKROOT/goals"
        git clone --quiet "$repo" "$gdir" || { echo "case.sh: cannot clone $repo" >&2; return 2; }
      fi
      ( cd "$gdir" && git fetch --quiet origin "$commit" 2>/dev/null; git checkout --quiet "$commit" ) \
        || { echo "case.sh: cannot check out $commit" >&2; return 2; }
      # Build away from the clone: the goal's tree stays exactly as upstream shipped it.
      work="$tmp/goal"
      rsync -a --exclude .git --exclude .lake "$gdir"/ "$work"/
      mkdir -p "$(dirname "$work/$cpath")" "$(dirname "$work/$spath")"
      cp "$statement" "$work/$cpath"
      { cat "$body"; [[ -n "$bridge" ]] && printf '\n%s\n' "$bridge"; } > "$work/$spath"
      cfg="$work/comparator.json"
      python3 - "$cfg" "$params" <<'PY'
import json, sys
p = json.loads(sys.argv[2])
json.dump({"challenge_module": p["challenge_module"], "definition_names": [],
           "enable_nanoda": False, "permitted_axioms": json.loads(p["permitted_axioms"]),
           "solution_module": p["solution_module"],
           "theorem_names": json.loads(p["theorem_names"])},
          open(sys.argv[1], 'w'), indent=2)
PY
      ( cd "$work" && lake build ) >> "$log" 2>&1
      build_rc=$?
      ( cd "$work" && lake comparator --paranoid --inadvisably-no-sandbox --config "$cfg" ) >> "$log" 2>&1
      rc=$?
      ;;
    attestation)
      # Nothing to rebuild: the verdict is an archived response from an outside judge. The file is
      # copied beside the record so the log path is never empty; `check` re-verifies the archive.
      cp "$statement" "$log"
      rc=0
      ;;
    *)
      echo "case.sh: unknown run kind '$kind'" >&2; return 2 ;;
  esac

  local seconds=$(( $(date +%s) - start ))
  printf '\nSECONDS=%d BUILD_RC=%d COMPARATOR_RC=%d\n' "$seconds" "${build_rc:-0}" "$rc" >> "$log"

  if grep -qx 'Your solution is okay!' "$log" && [[ "$rc" -eq 0 ]]; then
    echo ACCEPTED
  elif grep -q 'Your solution is okay!' "$log"; then
    echo INCONSISTENT
  else
    echo REJECTED
  fi
  # The comparator's own status goes back to the caller: a crash (139) and a recorded refusal (1)
  # are different facts, and `check` compares this number against the record.
  return "$rc"
}

# probe_axioms <kind> <statement> <body> <params> <theorem> -> the axioms Lean reports
# Runs `#print axioms` against the solution module in the same project shape the checker uses, so a
# record states what the target actually rests on instead of guessing. Prints "none", a comma
# separated list, or "unmeasured".
probe_axioms() {
  local kind=$1 statement=$2 body=$3 params=$4 theorem=$5
  local tmp; tmp=$(mktemp -d "${TMPDIR:-/tmp}/case-ax-XXXXXX") || return 2
  local header footer tl
  tl=$(pget "$params" lean); [[ -n "$tl" ]] || tl="$CONJ_LEAN"
  header=$(pget "$params" glue_header)
  footer=$(pget "$params" glue_footer)
  case "$kind" in
    core)
      printf '%s\n' "$tl" > "$tmp/lean-toolchain"
      cat > "$tmp/lakefile.toml" <<'TOML'
name = "judged"
defaultTargets = ["Solution"]

[[lean_lib]]
name = "Solution"
srcDir = "."
globs = ["Solution"]

[[lean_lib]]
name = "Axes"
srcDir = "."
globs = ["Axes"]
TOML
      : > "$tmp/Solution.lean"
      [[ -n "$header" ]] && printf '%s\n\n' "$header" >> "$tmp/Solution.lean"
      cat "$body" >> "$tmp/Solution.lean"
      [[ -n "$footer" ]] && printf '\n%s\n' "$footer" >> "$tmp/Solution.lean"
      printf 'import Solution\n\n#print axioms %s\n' "$theorem" > "$tmp/Axes.lean"
      ( cd "$tmp" && lake build Solution > /dev/null 2>&1 && lake env lean Axes.lean 2>&1 )
      ;;
    conjectures)
      # judge.sh leaves its project behind in a run directory; ask it the same question there.
      local runlog inner
      runlog="$tmp/judge.out"
      "$ROOT/research/lean-formalization/judge/judge.sh" --challenge "$statement" --main "$body" \
        --theorem "$theorem" --runs-root "$tmp/runs" > "$runlog" 2>&1
      inner=$(grep -m1 '^run: ' "$runlog" | sed 's/^run: //')
      if [[ -z "$inner" || ! -d "$inner" ]]; then echo "unmeasured"; return 0; fi
      printf 'import Solution\n\n#print axioms %s\n' "$theorem" > "$inner/Axes.lean"
      ( cd "$inner" && lake env lean Axes.lean 2>&1 )
      ;;
    goal)
      local repo commit cpath spath bridge gdir work
      repo=$(pget "$params" repo); commit=$(pget "$params" commit)
      cpath=$(pget "$params" challenge_path); spath=$(pget "$params" solution_path)
      bridge=$(pget "$params" bridge)
      gdir="$WORKROOT/goals/$(basename "$repo" .git)"
      [[ -d "$gdir/.git" ]] || { echo "unmeasured"; return 0; }
      work="$tmp/goal"
      rsync -a --exclude .git --exclude .lake "$gdir"/ "$work"/
      mkdir -p "$(dirname "$work/$cpath")" "$(dirname "$work/$spath")"
      cp "$statement" "$work/$cpath"
      { cat "$body"; [[ -n "$bridge" ]] && printf '\n%s\n' "$bridge"; } > "$work/$spath"
      printf 'import %s\n\n#print axioms %s\n' \
        "$(pget "$params" solution_module)" "$theorem" > "$work/Axes.lean"
      ( cd "$work" && lake build "$(pget "$params" solution_module)" > /dev/null 2>&1; \
        lake env lean Axes.lean 2>&1 )
      ;;
    *) echo "unmeasured"; return 0 ;;
  esac | python3 -c '
import re, sys
out = sys.stdin.read()
m = re.search(r"depends on axioms: \[([^\]]*)\]", out)
if m:
    print(",".join(x.strip() for x in m.group(1).split(",") if x.strip()))
elif "does not depend on any axioms" in out:
    print("none")
else:
    print("unmeasured")
'
}

# verdict_line_of <log> <verdict> -> the one line that carries the verdict
verdict_line_of() {
  local log=$1 want=$2
  if [[ "$want" == accepted ]]; then
    echo 'Your solution is okay!'
  elif grep -q "Illegal axiom detected" "$log"; then
    grep -m1 "Illegal axiom detected" "$log" | sed 's/^error: //'
  elif grep -q "not found in environment" "$log"; then
    grep -m1 "not found in environment" "$log"
  else
    grep -m1 '^error:' "$log" | sed 's/^error: //'
  fi
}

# ---------------------------------------------------------------- verbs

cmd_axioms() {
  local id=${1:-}
  [[ -n "$id" ]] || die "axioms needs <id>"
  local dir="$CASES/$id"
  [[ -f "$dir/case.json" ]] || die "axioms: no cases/$id"
  local kind params theorem res json
  kind=$(jget "$dir/case.json" run.kind)
  params=$(jget "$dir/case.json" run.params)
  theorem=$(pget "$params" theorem); [[ -n "$theorem" ]] || theorem=Bounty.target
  if [[ "$kind" == attestation ]]; then
    echo "case.sh: $id is an attestation; its axioms stay as recorded"
    return 0
  fi
  echo "case.sh: measuring the axiom closure of $theorem for $id"
  res=$(probe_axioms "$kind" "$dir/statement.lean" "$dir/artifact.lean" "$params" "$theorem")
  case "$res" in
    unmeasured) echo "case.sh: could not measure; the record keeps what it had"; return 1 ;;
    none) json='[]' ;;
    *) json=$(python3 -c 'import json,sys;print(json.dumps([x for x in sys.argv[1].split(",") if x]))' "$res") ;;
  esac
  python3 - "$dir/case.json" "$json" <<'AXJ'
import json, sys
rec = json.load(open(sys.argv[1], encoding="utf-8"))
rec["axioms"] = json.loads(sys.argv[2])
with open(sys.argv[1], "w", encoding="utf-8") as f:
    json.dump(rec, f, indent=2, ensure_ascii=False)
    f.write(chr(10))
print("  axioms:", rec["axioms"])
AXJ
  cmd_index >/dev/null
}

cmd_probe() {
  local statement="" body="" kind="" log="" theorem="Bounty.target"
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --proof) body=$2; shift 2 ;;
      --kind) kind=$2; shift 2 ;;
      --log) log=$2; shift 2 ;;
      --theorem) theorem=$2; shift 2 ;;
      -*) die "probe: unknown option $1" ;;
      *) statement=$1; shift ;;
    esac
  done
  [[ -n "$statement" && -n "$body" ]] || die "probe needs <statement.lean> --proof <body.lean>"
  [[ -f "$statement" && -f "$body" ]] || die "probe: missing file"
  if [[ -z "$kind" ]]; then
    if grep -qE '^[[:space:]]*import[[:space:]]+Mathlib' "$statement"; then kind=conjectures; else kind=core; fi
  fi
  local params='{}'
  [[ "$kind" == core ]] && params=$(core_params)
  log=${log:-$(mktemp "${TMPDIR:-/tmp}/probe-XXXXXX.log")}
  local v; v=$(run_checker "$kind" "$statement" "$body" "$log" "$params" "$theorem")
  local rc=$?
  echo "VERDICT=$v"
  echo "RC=$rc"
  echo "LOG=$log"
  echo "VERDICT_LINE=$(verdict_line_of "$log" "$([[ $rc -eq 0 ]] && echo accepted || echo rejected)")"
  echo "STATEMENT_SHA256=$(sha "$statement")"
  echo "ARTIFACT_SHA256=$(sha "$body")"
  [[ "$v" == ACCEPTED && $rc -eq 0 ]]
}

cmd_new() {
  local statement="" body="" id="" family="" title="" kind="" vkind="" theorem="Bounty.target" notes="" ci=false
  local params_file=""
  local -a links=()
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --proof) body=$2; shift 2 ;;
      --id) id=$2; shift 2 ;;
      --family) family=$2; shift 2 ;;
      --title) title=$2; shift 2 ;;
      --kind) kind=$2; shift 2 ;;
      --verdict-kind) vkind=$2; shift 2 ;;
      --theorem) theorem=$2; shift 2 ;;
      --notes) notes=$2; shift 2 ;;
      --params-file) params_file=$2; shift 2 ;;
      --notes-file) notes=$(cat "$2"); shift 2 ;;
      --link) links+=("$2"); shift 2 ;;
      --replay-in-ci) ci=true; shift ;;
      -*) die "new: unknown option $1" ;;
      *) statement=$1; shift ;;
    esac
  done
  [[ -n "$statement" && -n "$body" ]] || die "new needs <statement.lean> --proof <body.lean>"
  [[ -f "$statement" && -f "$body" ]] || die "new: missing file"
  [[ -n "$id" ]] || id=$(basename "$statement" .lean)
  [[ "$id" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || die "new: id '$id' is not kebab-case"
  [[ -n "$family" ]] || die "new: --family is required"
  [[ -n "$title" ]] || die "new: --title is required"
  [[ -e "$CASES/$id" ]] && die "new: cases/$id already exists"
  if [[ -z "$kind" ]]; then
    if grep -qE '^[[:space:]]*import[[:space:]]+Mathlib' "$statement"; then kind=conjectures; else kind=core; fi
  fi

  local dir="$CASES/$id"
  mkdir -p "$dir"
  cp "$statement" "$dir/statement.lean"
  cp "$body" "$dir/artifact.lean"
  local log="$dir/check.log"

  local params='{}'
  [[ "$kind" == core ]] && params=$(core_params)
  if [[ -n "$params_file" ]]; then
    params=$(python3 -c 'import json,sys;print(json.dumps(json.load(open(sys.argv[1]))))' "$params_file") \
      || die "new: cannot read $params_file"
  fi
  if [[ "$kind" == goal ]]; then
    theorem=$(pget "$params" theorem); [[ -n "$theorem" ]] || theorem=Bounty.target
  fi

  echo "case.sh: judging cases/$id (kind $kind, theorem $theorem)"
  local v rc
  v=$(run_checker "$kind" "$statement" "$body" "$log" "$params" "$theorem")
  rc=$?
  echo "case.sh: verdict $v (comparator exit $rc)"

  local vstate=rejected
  [[ "$v" == ACCEPTED && $rc -eq 0 ]] && vstate=accepted
  if [[ -n "$vkind" ]]; then
    verdict_kind=$vkind
  elif [[ "$vstate" == accepted ]]; then
    verdict_kind=independent_local_checker
  else
    verdict_kind=negative_control
  fi

  local leanv mathlib
  if [[ "$kind" == conjectures ]]; then
    leanv="$CONJ_LEAN"
    mathlib=$(git -C "$FC/.lake/packages/mathlib" rev-parse HEAD 2>/dev/null)
    params="{\"theorem\": \"$theorem\", \"permitted_axioms\": $(printf '%s' "$DEFAULT_AXIOMS"), \"judge\": \"research/lean-formalization/judge/judge.sh\"}"
  elif [[ "$kind" == goal ]]; then
    leanv=$(pget "$params" lean); [[ -n "$leanv" ]] || leanv="$CORE_LEAN"
    mathlib=$(pget "$params" mathlib)
  else
    leanv="$CORE_LEAN"
    mathlib=""
  fi

  [[ ${#links[@]} -eq 0 ]] && links+=("case directory|https://github.com/commonworld-one/commonworld-research-lab/tree/main/cases/$id")
  local link_json claim
  link_json=$(python3 - "${links[@]}" <<'PY'
import json, sys
print(json.dumps([{"what": w.strip(), "url": u.strip()}
                  for w, _, u in (item.partition('|') for item in sys.argv[1:])]))
PY
)
  CASE_ID="$id" CASE_FAMILY="$family" CASE_TITLE="$title" CASE_VKIND="$verdict_kind" \
  CASE_VERDICT="$vstate" CASE_KIND="$kind" CASE_THEOREM="$theorem" \
  CASE_NOTES="$notes" CASE_LINKS="$link_json" CASE_PARAMS="$params" CASE_CI="$ci" \
  CASE_LEAN="$leanv" CASE_LEAN_COMMIT="$(lean_commit "$leanv")" \
  CASE_MATHLIB="$mathlib" CASE_SECONDS="$(sed -n 's/^SECONDS=\([0-9]*\).*/\1/p' "$log" | tail -1)" \
  python3 - "$dir" "$statement" "$body" "$log" <<'PY'
import datetime, hashlib, json, os, sys
dirp, stmt, body, log = sys.argv[1:]
env = os.environ

def meta(p):
    data = open(p, 'rb').read()
    return {"path": os.path.basename(p), "sha256": hashlib.sha256(data).hexdigest(),
            "lines": data.count(b'\n') + (0 if data.endswith(b'\n') else 1), "bytes": len(data)}

# The kernel judges the axiom closure of the named theorem, not the text of the file, so an unused
# `axiom spare : ∀ n, n = n` rides along and the run says accepted. The corpus therefore scans the
# artifact for proof-escape tokens itself and records every hit; `check` re-runs the scan.
TOKENS = ("sorry", "admit", "axiom", "native_decide", "unsafe")
import re

def scan(path):
    hits = []
    for n, line in enumerate(open(path, encoding='utf-8', errors='replace').read().splitlines(), 1):
        for tok in TOKENS:
            if re.search(r'(?<![A-Za-z0-9_])' + tok + r'(?![A-Za-z0-9_])', line):
                hits.append({"file": os.path.basename(path), "token": tok, "line": n})
    return hits

def integrity(path):
    hits = scan(path)
    return {"byte_exact": True, "text_scan": "clean" if not hits else "declared_hits", "hits": hits}

smeta = meta(os.path.join(dirp, "statement.lean"))
ameta = meta(os.path.join(dirp, "artifact.lean"))
lmeta = meta(os.path.join(dirp, "check.log"))
import re
_raw = open(os.path.join(dirp, "statement.lean"), encoding="utf-8").read()
_start = re.search(r"^(?:theorem|lemma)\s", _raw, re.M)
_end = _raw.find(":=", _start.end()) if _start else -1
claim = (re.sub(r"\s+", " ", _raw[_start.start():_end]).strip()
         if _start and _end > 0 else "(see statement.lean)")
text = open(log, encoding='utf-8', errors='replace').read()
verdict = env["CASE_VERDICT"]
if verdict == "accepted":
    line = "Your solution is okay!"
else:
    line = ""
    for cand in text.splitlines():
        if "Illegal axiom detected" in cand or "not found in environment" in cand:
            line = cand.strip()
            break
    if not line:
        line = next((l.strip() for l in text.splitlines() if l.startswith("error:")), "error")
record = {
    "id": env["CASE_ID"],
    "family": env["CASE_FAMILY"],
    "title": env["CASE_TITLE"],
    "verdict_kind": env["CASE_VKIND"],
    "verdict": verdict,
    "statement": {"path": smeta["path"], "sha256": smeta["sha256"], "claim": claim},
    "toolchain": {"lean": env["CASE_LEAN"], "lean_commit": env["CASE_LEAN_COMMIT"],
                  "mathlib": env["CASE_MATHLIB"] or None,
                  "comparator": "lake comparator (Lake 5.0.0, --paranoid --inadvisably-no-sandbox)"},
    "checker": {"name": "lake comparator",
                "what": "",
                "permitted_axioms": ["propext", "Quot.sound", "Classical.choice"]},
    "artifact": {"path": ameta["path"], "sha256": ameta["sha256"],
                 "lines": ameta["lines"], "bytes": ameta["bytes"]},
    "log": {"path": lmeta["path"], "sha256": lmeta["sha256"], "verdict_line": line,
            "seconds": int(env.get("CASE_SECONDS") or 0),
            "recorded_at": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")},
    "integrity": integrity(os.path.join(dirp, "artifact.lean")),
    "axioms": [],
    "run": {"command": f"tools/case.sh check {env['CASE_ID']}",
            "kind": env["CASE_KIND"],
            "expect": {"log_line": line, "exit": 0 if verdict == "accepted" else 1},
            "params": json.loads(env["CASE_PARAMS"] or "{}") | {"theorem": env["CASE_THEOREM"]},
            "replay_in_ci": env["CASE_CI"] == "true"},
    "date": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d"),
    "evidence_links": json.loads(env["CASE_LINKS"]),
    "notes": env["CASE_NOTES"],
}
with open(os.path.join(dirp, "case.json"), "w", encoding="utf-8") as f:
    json.dump(record, f, indent=2, ensure_ascii=False)
    f.write("\n")
print("case.sh: wrote cases/%s/case.json" % env["CASE_ID"])
PY

  cmd_axioms "$id" >/dev/null || echo "case.sh: axioms not measured; run tools/case.sh axioms $id"
  cmd_index >/dev/null
  [[ "$vstate" == accepted ]] && return 0
  return 1
}

# check_attestation <case-dir> -> 0 when the archived response still says what the record says
check_attestation() {
  python3 - "$1" <<'PY'
import json, os, sys
d = sys.argv[1]
rec = json.load(open(os.path.join(d, "case.json"), encoding="utf-8"))
p = rec["run"].get("params", {})
rel = p.get("response_file")
if not rel:
    print("  no response_file in run.params: nothing to re-verify"); sys.exit(0)
path = os.path.join(d, rel)
if not os.path.exists(path):
    print("  missing archived response %s" % rel); sys.exit(1)
resp = json.load(open(path, encoding="utf-8"))
v = resp.get("verdict") or {}
bad = []
if v.get("outcome") != rec["verdict"]:
    bad.append("outcome %r != record %r" % (v.get("outcome"), rec["verdict"]))
if p.get("ledger_seq") is not None and v.get("seq") != p["ledger_seq"]:
    bad.append("ledger seq %r != record %r" % (v.get("seq"), p["ledger_seq"]))
if p.get("source_sha256") and resp.get("source_sha256") != p["source_sha256"]:
    bad.append("source_sha256 %r != record %r" % (resp.get("source_sha256"), p["source_sha256"]))
if p.get("source_sha256") and resp.get("source_sha256") != rec["artifact"]["sha256"]:
    bad.append("source_sha256 %r != artifact sha256" % resp.get("source_sha256"))
kernels = [k.get("name") for k in (resp.get("costs") or {}).get("kernels", [])]
if p.get("kernels") and kernels != p["kernels"]:
    bad.append("kernels %r != record %r" % (kernels, p["kernels"]))
if bad:
    print("  attestation drifted: " + "; ".join(bad)); sys.exit(1)
print("  archived response agrees: outcome=%s seq=%s kernels=%s"
      % (v.get("outcome"), v.get("seq"), ",".join(kernels)))
PY
}

# verify_files <case-dir> -> 0 when every hash and line count matches the record
verify_files() {
  python3 - "$1" <<'PY'
import hashlib, json, os, sys
d = sys.argv[1]
rec = json.load(open(os.path.join(d, "case.json"), encoding="utf-8"))
bad = []

def meta(p):
    data = open(p, 'rb').read()
    lines = data.count(b'\n') + (0 if data.endswith(b'\n') else 1)
    return hashlib.sha256(data).hexdigest(), lines, len(data), data.decode('utf-8', 'replace')

for field in ("statement", "artifact"):
    e = rec[field]; p = os.path.join(d, e["path"])
    if not os.path.exists(p):
        bad.append("%s missing: %s" % (field, e["path"])); continue
    digest, lines, size, _ = meta(p)
    if digest != e["sha256"]:
        bad.append("%s sha256 %s != record %s" % (field, digest[:16], e["sha256"][:16]))
    if field == "artifact":
        if "lines" in e and lines != e["lines"]:
            bad.append("artifact lines %d != record %d" % (lines, e["lines"]))
        if "bytes" in e and size != e["bytes"]:
            bad.append("artifact bytes %d != record %d" % (size, e["bytes"]))
lg = rec["log"]; p = os.path.join(d, lg["path"])
if not os.path.exists(p):
    bad.append("log missing: %s" % lg["path"])
else:
    digest, _, _, text = meta(p)
    if digest != lg["sha256"]:
        bad.append("log sha256 %s != record %s" % (digest[:16], lg["sha256"][:16]))
    if lg["verdict_line"] not in text:
        bad.append("log lacks its verdict line %r" % lg["verdict_line"])
for e in rec.get("evidence", []):
    p = os.path.join(d, e["path"])
    if not os.path.exists(p):
        bad.append("evidence missing: %s" % e["path"]); continue
    digest, _, _, _ = meta(p)
    if digest != e["sha256"]:
        bad.append("evidence %s sha256 %s != record %s" % (e["path"], digest[:16], e["sha256"][:16]))

# The text gate: hashes pin the bytes, but the kernel accepts an added newline and an unused axiom,
# so the record also carries what the scan of the artifact found, and the scan is run again here.
import re
TOKENS = ("sorry", "admit", "axiom", "native_decide", "unsafe")
cur = []
art_path = os.path.join(d, rec["artifact"]["path"])
if os.path.exists(art_path):
    for n, line in enumerate(open(art_path, encoding='utf-8', errors='replace').read().splitlines(), 1):
        for tok in TOKENS:
            if re.search(r'(?<![A-Za-z0-9_])' + tok + r'(?![A-Za-z0-9_])', line):
                cur.append({"file": rec["artifact"]["path"], "token": tok, "line": n})
integ = rec.get("integrity") or {}
want = sorted((h["file"], h["token"], h["line"]) for h in integ.get("hits", []))
got = sorted((h["file"], h["token"], h["line"]) for h in cur)
if integ.get("text_scan") == "clean" and got:
    bad.append("artifact text is not clean: %r" % (got[:3],))
if integ.get("text_scan") == "declared_hits" and want != got:
    bad.append("declared text hits %r != scan %r" % (want[:3], got[:3]))
if bad:
    for b in bad:
        print("  " + b)
    sys.exit(1)
print("  hashes and line counts match the record")
PY
}

cmd_check() {
  local -a ids=()
  local replay=auto
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --all) mapfile -t ids < <(for d in "$CASES"/*/; do
               [[ -f "$d/case.json" ]] && basename "$d"
             done); shift ;;
      --replay) replay=1; shift ;;
      --no-replay) replay=0; shift ;;
      -*) die "check: unknown option $1" ;;
      *) ids+=("$1"); shift ;;
    esac
  done
  [[ ${#ids[@]} -gt 0 ]] || die "check needs <id> or --all"

  local failures=0 replayed=0 id dir kind line expect_exit do_replay tmp params theorem v rc log
  for id in "${ids[@]}"; do
    dir="$CASES/$id"
    if [[ ! -f "$dir/case.json" ]]; then echo "FAIL $id: no case.json"; failures=$((failures+1)); continue; fi
    echo "case $id"
    if ! verify_files "$dir"; then
      echo "FAIL $id: files do not match the record"; failures=$((failures+1)); continue
    fi
    kind=$(jget "$dir/case.json" run.kind)
    line=$(jget "$dir/case.json" run.expect.log_line)
    expect_exit=$(jget "$dir/case.json" run.expect.exit)

    if [[ "$kind" == attestation ]]; then
      if ! check_attestation "$dir"; then
        echo "FAIL $id: attestation does not match the record"; failures=$((failures+1)); continue
      fi
    fi

    do_replay=$replay
    if [[ "$do_replay" == auto ]]; then
      case "$kind" in
        core|goal) do_replay=1 ;;
        conjectures) [[ -d "$FC/.lake/build" ]] && do_replay=1 || do_replay=0 ;;
        *) do_replay=0 ;;
      esac
    fi

    if [[ "$do_replay" == 1 && "$kind" != attestation ]]; then
      # A verdict on a different toolchain is a different verdict, so the pins in the record are
      # checked before the replay is allowed to count as a reproduction.
      want_ml=$(jget "$dir/case.json" toolchain.mathlib)
      if [[ -n "$want_ml" ]]; then
        have_ml=$(git -C "$FC/.lake/packages/mathlib" rev-parse HEAD 2>/dev/null)
        if [[ "$have_ml" != "$want_ml" ]]; then
          echo "FAIL $id: Mathlib is ${have_ml:-absent}, the record pins $want_ml"
          failures=$((failures+1)); continue
        fi
      fi
      want_lc=$(jget "$dir/case.json" toolchain.lean_commit)
      have_lc=$(lean_commit "$(jget "$dir/case.json" toolchain.lean)")
      if [[ -n "$want_lc" && "$have_lc" != "$want_lc" ]]; then
        echo "FAIL $id: Lean commit is ${have_lc:-unknown}, the record pins $want_lc"
        failures=$((failures+1)); continue
      fi
      tmp=$(mktemp -d "${TMPDIR:-/tmp}/case-check-XXXXXX")
      log="$tmp/check.log"
      params=$(jget "$dir/case.json" run.params)
      theorem=$(pget "$params" theorem)
      [[ -n "$theorem" ]] || theorem=Bounty.target
      v=$(run_checker "$kind" "$dir/statement.lean" "$dir/artifact.lean" "$log" "$params" "$theorem")
      rc=$?
      replayed=$((replayed+1))
      if ! grep -qF "$line" "$log"; then
        echo "FAIL $id: replay did not produce this line: $line"
        grep -m3 -E 'error|PANIC|Illegal' "$log" | sed 's/^/  /'
        echo "  kept the replay log at $log"
        failures=$((failures+1)); continue
      fi
      if [[ "$rc" -ne "$expect_exit" ]]; then
        echo "FAIL $id: replay exited $rc, the record says $expect_exit"; failures=$((failures+1)); continue
      fi
      echo "  replay: $line (exit $rc), as recorded"
      rm -rf "$tmp"
    else
      echo "  replay: skipped (kind $kind); hashes and archive still checked"
    fi
    echo "PASS $id"
  done
  echo
  echo "$(( ${#ids[@]} - failures )) of ${#ids[@]} cases pass; $replayed replayed through the checker"
  [[ $failures -eq 0 ]] || exit 1
  return 0
}

cmd_index() {
  local mode="write"
  [[ "${1:-}" == "--stdout" ]] && mode="stdout"
  python3 - "$CASES" "$mode" <<'PY'
import json, os, sys
root = sys.argv[1]
rows = []
for name in sorted(os.listdir(root)):
    p = os.path.join(root, name, "case.json")
    if not os.path.isfile(p):
        continue
    r = json.load(open(p, encoding="utf-8"))
    rows.append({"id": r["id"], "family": r["family"], "title": r["title"],
                 "verdict_kind": r["verdict_kind"], "verdict": r["verdict"], "date": r["date"],
                 "statement_sha256": r["statement"]["sha256"],
                 "artifact": {"sha256": r["artifact"]["sha256"], "lines": r["artifact"]["lines"]},
                 "log_verdict_line": r["log"]["verdict_line"],
                 "run": r["run"]["command"],
                 "replay_in_ci": bool(r["run"].get("replay_in_ci"))})
counts = {}
for r in rows:
    counts[r["verdict_kind"]] = counts.get(r["verdict_kind"], 0) + 1
text = json.dumps({"count": len(rows), "by_verdict_kind": counts, "cases": rows},
                  indent=2) + "\n"
if sys.argv[2] == "stdout":
    sys.stdout.write(text)
else:
    with open(os.path.join(root, "index.json"), "w", encoding="utf-8") as f:
        f.write(text)
    print("case.sh: index.json holds %d cases" % len(rows))
PY
}

cmd_list() {
  python3 - "$CASES" <<'PY'
import json, os, sys
root = sys.argv[1]
for name in sorted(os.listdir(root)):
    p = os.path.join(root, name, "case.json")
    if not os.path.isfile(p):
        continue
    r = json.load(open(p, encoding="utf-8"))
    print("%-32s %-26s %-9s %s" % (r["id"], r["verdict_kind"], r["verdict"], r["title"][:56]))
PY
}

verb=${1:-help}; shift || true
case "$verb" in
  new) cmd_new "$@" ;;
  probe) cmd_probe "$@" ;;
  check) cmd_check "$@" ;;
  axioms) cmd_axioms "$@" ;;
  index) cmd_index "$@" ;;
  list) cmd_list "$@" ;;
  help|-h|--help) usage ;;
  *) usage; exit 2 ;;
esac
