"""Small regression checks; no full sweeps or Lean evaluations."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

import cells
from make_table_cards02 import ROOT, render

HERE = Path(__file__).resolve().parent


class HarnessTests(unittest.TestCase):
    def test_table_matches_and_cannot_omit_a_modulus(self):
        table = json.loads((ROOT / "table.json").read_text())
        self.assertEqual(len(table["rows"]), 29)
        self.assertEqual(len(table["row_3_10"]), 2)
        self.assertEqual(render(table), (ROOT / "table.md").read_text())
        soft = next(row for row in table["row_3_10"] if row["rule"] == "soft")
        soft["excluded_by_search"].remove(52)
        with self.assertRaisesRegex(ValueError, "exclusion coverage"):
            render(table)

    def test_dfs_disagreements_never_yield_a_minimum(self):
        for verdict, found in (("SAT", False), ("UNSAT", True)):
            with self.subTest(verdict=verdict), patch.object(
                cells, "decide", return_value=dict(verdict=verdict, set=None, seconds=0, vars=1, clauses=1)
            ), patch.object(cells, "dfs", return_value={"found": found, "set": None}):
                row = cells.run_cell(2, 3, "strict")
                self.assertEqual(row["rows"][0]["verdict"], "CONFLICT")
                self.assertIsNone(row["smallest_m"])

    def test_non_subgroup_is_rejected_without_writing_a_verdict(self):
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "verdict.json"
            r = subprocess.run(
                [sys.executable, HERE / "cube_profiles.py", "2", "3", "12", "--order", "5", "--out", out],
                capture_output=True, text=True,
            )
            self.assertEqual(r.returncode, 2, r.stderr)
            self.assertIn("positive divisor", r.stderr)
            self.assertFalse(out.exists())

    def test_count_rejects_an_oversized_prefix_before_search(self):
        r = subprocess.run(
            [HERE / "count_exact", "1", "1", "5", "--prefix", "0,1,2"],
            capture_output=True, text=True,
        )
        self.assertEqual(r.returncode, 2, r.stdout + r.stderr)
        self.assertIn("prefix has more entries", r.stderr)
        self.assertNotIn("RESULT", r.stdout)

    def test_witness_cli_returns_the_verdict(self):
        for script in (HERE / "verify.py", ROOT / "scripts" / "verify.py"):
            for witness, expected in (("0,1,2,4,7", 0), ("0,1,2,3,4", 1)):
                with self.subTest(script=script, witness=witness):
                    r = subprocess.run(
                        [sys.executable, script, "check", "2", "3", "11", witness, "--rule", "strict"],
                        capture_output=True, text=True,
                    )
                    self.assertEqual(r.returncode, expected, r.stdout + r.stderr)


if __name__ == "__main__":
    unittest.main()
