#!/usr/bin/env bash
# verify-adversarial.sh [--no-replay] — the gate for the four adversarial cases.
#
#   tools/verify-adversarial.sh              validate, then replay all four through the checker
#   tools/verify-adversarial.sh --no-replay  validate and hash only
#
# The point of these four cases is that the checker refuses them, exactly as recorded. So this gate
# fails on any of:
#   1. a record no longer says negative_control / rejected, or asks for replay_in_ci off;
#   2. a record no longer validates against cases/schema.json;
#   3. a statement, artifact or log no longer hashes to what the record says, or the log no longer
#      carries the recorded verdict line;
#   4. a re-run produces a different verdict line or exit code than the one pinned in
#      run.expect — a case that starts being accepted, that starts failing for other reasons, or
#      that stops failing at all, turns this red.
#
# Requires the Lean toolchains the records name (they are installed on demand by elan) and, for the
# goal case, network access to the upstream goal repository.
set -uo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
REPLAY=1
[[ "${1:-}" == "--no-replay" ]] && REPLAY=0

IDS=(
  adversarial-statement-substitution
  adversarial-axiom-smuggling
  adversarial-foreign-proof
  adversarial-artifact-corruption
)

echo "== records"
python3 - "$ROOT" "${IDS[@]}" <<'PY' || exit 1
import json, os, sys
root, ids = sys.argv[1], sys.argv[2:]
cases = os.path.join(root, "cases")
try:
    import jsonschema
except ImportError:
    sys.exit("verify-adversarial.sh: needs the jsonschema module "
             "(python3 -m pip install jsonschema)")
schema = json.load(open(os.path.join(cases, "schema.json"), encoding="utf-8"))
validator = jsonschema.Draft202012Validator(schema)
bad = 0
for cid in ids:
    path = os.path.join(cases, cid, "case.json")
    if not os.path.isfile(path):
        print("  %s: no record" % cid); bad += 1; continue
    rec = json.load(open(path, encoding="utf-8"))
    for err in sorted(validator.iter_errors(rec), key=lambda e: list(e.path)):
        print("  %s: %s (%s)" % (cid, err.message, "/".join(map(str, e.path)) or "record")); bad += 1
    if rec["verdict_kind"] != "negative_control":
        print("  %s: verdict_kind is %r, not negative_control" % (cid, rec["verdict_kind"])); bad += 1
    if rec["verdict"] != "rejected":
        print("  %s: verdict is %r, not rejected" % (cid, rec["verdict"])); bad += 1
    if not rec["run"].get("replay_in_ci"):
        print("  %s: run.replay_in_ci is off; a case CI cannot replay is not a gate" % cid); bad += 1
if bad:
    sys.exit("verify-adversarial.sh: %d problem(s)" % bad)
print("  %d records valid, all four recorded as refusals" % len(ids))
PY
[[ $? -eq 0 ]] || exit 1

echo
echo "== hashes and verdict lines"
bash "$ROOT/tools/case.sh" check "${IDS[@]}" --no-replay || exit 1

echo
echo "== replays"
if [[ $REPLAY -eq 1 ]]; then
  bash "$ROOT/tools/case.sh" check "${IDS[@]}" --replay || exit 1
else
  echo "  skipped (--no-replay)"
fi
