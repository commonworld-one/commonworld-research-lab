#!/usr/bin/env bash
# verify-cases.sh [--ci] — the corpus gate.
#
#   tools/verify-cases.sh          validate, check every hash, replay where the toolchain is present
#   tools/verify-cases.sh --ci     the same, but only replay the two negative controls, which are
#                                  the cases cheap enough and public enough to rebuild in CI
#
# Three gates, all blocking:
#   1. every cases/<id>/case.json validates against cases/schema.json
#   2. cases/index.json is exactly what the records on disk generate
#   3. tools/case.sh check --all: statement, artifact and log hashes, artifact line and byte
#      counts, the verdict line in the log, archived external responses, and a fresh checker run
#      for every case whose toolchain is on this machine (under --ci: both negative controls).
#
# A negative control is a case whose recorded outcome is a refusal: if the checker starts accepting
# it, this script fails. Both controls must be present and must actually replay under --ci; a corpus
# that silently stops testing them is not a corpus.
set -uo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
CI=0
[[ "${1:-}" == "--ci" ]] && CI=1

echo "== schema and index"
python3 - "$ROOT" <<'PY' || exit 1
import json, os, sys
root = sys.argv[1]
try:
    import jsonschema
except ImportError:
    sys.exit("verify-cases.sh: needs the jsonschema module "
             "(python3 -m pip install jsonschema)")
schema = json.load(open(os.path.join(root, "cases", "schema.json"), encoding="utf-8"))
validator = jsonschema.Draft202012Validator(schema)
cases_dir = os.path.join(root, "cases")
ids = sorted(d for d in os.listdir(cases_dir)
             if os.path.isfile(os.path.join(cases_dir, d, "case.json")))
if not ids:
    sys.exit("verify-cases.sh: no case records found under cases/")
bad = 0
for cid in ids:
    rec = json.load(open(os.path.join(cases_dir, cid, "case.json"), encoding="utf-8"))
    for err in sorted(validator.iter_errors(rec), key=lambda e: list(e.path)):
        print("  %s: %s (%s)" % (cid, err.message, "/".join(map(str, err.path)) or "record"))
        bad += 1
    if rec["id"] != cid:
        print("  %s: record id is %r, directory name is %r" % (cid, rec["id"], cid)); bad += 1
if bad:
    sys.exit("verify-cases.sh: %d schema problem(s)" % bad)
print("  %d records valid against cases/schema.json" % len(ids))

# The index is compared whole, against what the records generate right now: a row deleted while
# the count stays put, or a verdict relabelled in a record, is drift and must not pass.
import subprocess
fresh = subprocess.run(["bash", os.path.join(root, "tools", "case.sh"), "index", "--stdout"],
                       capture_output=True, text=True)
if fresh.returncode != 0:
    sys.exit("verify-cases.sh: could not regenerate the index: " + fresh.stderr.strip())
on_disk = open(os.path.join(cases_dir, "index.json"), encoding="utf-8").read()
if fresh.stdout != on_disk:
    sys.exit("verify-cases.sh: index.json is not what the records generate; run "
             "tools/case.sh index")
index = json.loads(on_disk)
if index["count"] != len(ids):
    sys.exit("verify-cases.sh: index.json says %d cases, disk has %d"
             % (index["count"], len(ids)))
print("  index.json agrees with the %d records" % len(ids))
PY
[[ $? -eq 0 ]] || exit 1

echo
echo "== hashes, verdict lines and replays"
if [[ $CI -eq 1 ]]; then
  # Every record that says replay_in_ci and is cheap enough to rebuild: the two negative controls
  # here, plus any adversarial case that lands beside them. Those must replay; the rest are hashed.
  mapfile -t cheap < <(python3 - "$ROOT" <<'PY'
import json, os, sys
root = os.path.join(sys.argv[1], "cases")
for name in sorted(os.listdir(root)):
    p = os.path.join(root, name, "case.json")
    if not os.path.isfile(p):
        continue
    r = json.load(open(p, encoding="utf-8"))
    if r["run"].get("replay_in_ci") and r["run"].get("kind") == "core":
        print(name)
PY
)
  for cid in control-sorry control-duplicate-namespace; do
    if [[ ! -f "$ROOT/cases/$cid/case.json" ]]; then
      echo "verify-cases.sh: negative control $cid is missing" >&2; exit 1
    fi
    if [[ "$(python3 -c "import json,sys;print(json.load(open(sys.argv[1]))['verdict_kind'])" \
          "$ROOT/cases/$cid/case.json")" != "negative_control" ]]; then
      echo "verify-cases.sh: $cid is not recorded as a negative control" >&2; exit 1
    fi
    if ! printf '%s\n' "${cheap[@]}" | grep -qx "$cid"; then
      echo "verify-cases.sh: negative control $cid does not replay in CI" >&2; exit 1
    fi
  done
  if [[ ${#cheap[@]} -eq 0 ]]; then
    echo "verify-cases.sh: nothing replays in CI" >&2; exit 1
  fi
  bash "$ROOT/tools/case.sh" check "${cheap[@]}" --replay || exit 1
  echo
  bash "$ROOT/tools/case.sh" check --all --no-replay || exit 1
else
  bash "$ROOT/tools/case.sh" check --all || exit 1
fi
