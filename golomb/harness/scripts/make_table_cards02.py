#!/usr/bin/env python3
"""Render the published Markdown table from committed table.json. No search is run."""
import argparse
import json
from pathlib import Path

from verify import valid

ROOT = Path(__file__).resolve().parents[2]


def render(table):
    rows = table["rows"] + table["row_3_10"]
    keys = [(r["g"], r["b"], r["rule"]) for r in rows]
    if len(keys) != len(set(keys)) or not table["rows"]:
        raise ValueError("the table is empty or contains duplicate cell/rule rows")
    if {(r["g"], r["b"], r["rule"]) for r in table["row_3_10"]} != {
        (3, 10, "strict"), (3, 10, "soft")
    }:
        raise ValueError("the (3,10) block must contain both rules")

    lines = [
        "# Smallest moduli for modular Golomb rulers",
        "",
        "Generated from [table.json](table.json). This rebuild checks the witnesses and",
        "exclusion coverage listed in the data; it does not rerun searches or prove the exclusions.",
        "",
        "Strict is Gupta–O'Bryant problem 6. Soft allows the invariant-source exception.",
        "Search means computational enumeration, not a proof evaluated by the Lean kernel.",
        "",
        "| Cell | Notes | Rule | Smallest m | Lower side | Witness |",
        "|---|---:|---|---:|---|---|",
    ]
    for row in sorted(rows, key=lambda r: (r["g"], r["b"], r["rule"] != "strict")):
        g, b, rule = row["g"], row["b"], row["rule"]
        m, witness = row["smallest_m"], row["witness"]
        excluded = row.get("excluded_by_search", [])
        proof = row.get("excluded_by_proof", [])
        claimed = excluded + proof
        if row["notes"] != g + b or rule not in {"strict", "soft"} or not valid(g, b, witness, m, rule):
            raise ValueError(f"invalid witness or rule for ({g},{b}) {rule}")
        if (not 0 < row["counting_bound"] <= m or len(claimed) != len(set(claimed))
                or sorted(claimed) != list(range(row["counting_bound"], m))):
            raise ValueError(f"missing or invalid exclusion coverage for ({g},{b}) {rule}")
        lower = ["counting"]
        if proof:
            lower.append("BRC (" + ", ".join(map(str, proof)) + ")")
        if excluded:
            lower.append("search (" + ", ".join(map(str, excluded)) + ")")
        notes = "{" + ", ".join(map(str, witness)) + "}"
        lines.append(f"| ({g},{b}) | {g+b} | {rule} | {m} | {' + '.join(lower)} | {notes} |")
    return "\n".join(lines) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="fail if table.md differs; do not write")
    args = parser.parse_args()
    output = render(json.loads((ROOT / "table.json").read_text()))
    path = ROOT / "table.md"
    if args.check:
        if path.read_text() != output:
            raise SystemExit("table.md is stale; regenerate it with make_table_cards02.py")
    else:
        path.write_text(output)


if __name__ == "__main__":
    main()
