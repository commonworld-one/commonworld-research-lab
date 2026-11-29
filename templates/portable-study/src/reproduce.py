"""Reproduce the template's synthetic summary using package-relative paths."""

import csv
import json
from collections import defaultdict
from pathlib import Path


values = defaultdict(list)
with Path("data/observations.csv").open(newline="", encoding="utf-8") as handle:
    for row in csv.DictReader(handle):
        values[row["group"]].append(float(row["value"]))

summary = {"study_id": "cwr-portable-template-001", "groups": {}}
for group, observations in sorted(values.items()):
    summary["groups"][group] = {
        "count": len(observations),
        "mean": sum(observations) / len(observations),
    }

output = Path("results/reproduced.json")
output.parent.mkdir(parents=True, exist_ok=True)
output.write_text(
    json.dumps(summary, sort_keys=True, indent=2) + "\n",
    encoding="utf-8",
)
