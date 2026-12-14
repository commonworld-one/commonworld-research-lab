#!/usr/bin/env bash
# Rebuild the benchmark table from the logs it cites.
#
#   bash benchmark/reproduce.sh          # rebuild in memory and fail if results.csv or table.md has drifted
#   bash benchmark/reproduce.sh --write  # rewrite both files (do this only after reading the diff)
#
# Every fact in the table — verdict, wall clock, axiom, artifact sha256, byte count, line count — is
# parsed from a committed log or measured on the committed artifact by src/build_table.py. Nothing
# here calls a proof checker: reproducing a verdict means re-running judge.sh (see the methodology in
# README.md), while reproducing the table means showing it still agrees with its own evidence.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

command -v python3 >/dev/null 2>&1 || { echo "python3 is required" >&2; exit 2; }

python3 "$here/src/build_table.py" --self-test

exec python3 "$here/src/build_table.py" "$@"
