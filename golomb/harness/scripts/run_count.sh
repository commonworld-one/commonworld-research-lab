#!/bin/bash
# Historical name for the single entry point; kept so older commands in the records keep working.
# The runner itself is run_all.sh — one command per thing, everything logged under ./logs.
exec "$(dirname "$0")/run_all.sh" "$@"
