import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

from check_public_log_paths import offending_lines

SCRIPT = Path(__file__).with_name("check_public_log_paths.py").resolve()


class PublicLogPathsTests(unittest.TestCase):
    def test_home_path_forms_and_generic_runner(self):
        lines = [
            "/home/runner/work/project/file",
            "file:///Users/example-person/project/file",
            "open(/home/example-person/project/file)",
            r"C:\Users\Example Person\project\file",
            "C:/users/Example.Person/project/file",
            "/tmp/run/file",
            "/Users/<redacted>/file",
            "/home/runner-person/file",
            "/home/runner/ok /Users/example-person/file",
        ]
        self.assertEqual(list(offending_lines(lines)), [2, 3, 4, 5, 8, 9])

    def test_gate_checks_tracked_logs_without_echoing_content(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            subprocess.run(["git", "init", "-q", tmp], check=True)
            (root / "out" / "logs").mkdir(parents=True)
            log = root / "out" / "logs" / "run.txt"
            log.write_text("ok\n/Users/example-person/work\n", encoding="utf-8")
            (root / "public.log").write_text("/home/runner/work\n", encoding="utf-8")
            (root / "local.log").write_text("/Users/example-person/local\n", encoding="utf-8")
            (root / "README.md").write_text("/Users/example-person/example\n", encoding="utf-8")
            subprocess.run(["git", "add", "out/logs/run.txt", "public.log", "README.md"],
                           cwd=root, check=True)
            cmd = [sys.executable, os.fspath(SCRIPT)]
            result = subprocess.run(cmd, cwd=root, capture_output=True, text=True)
            self.assertEqual(result.returncode, 1)
            self.assertIn("'out/logs/run.txt':2", result.stderr)
            self.assertNotIn("example-person", result.stderr)
            log.write_text("ok\n/tmp/work\n", encoding="utf-8")
            clean = subprocess.run(cmd, cwd=root, capture_output=True, text=True)
            self.assertEqual(clean.returncode, 0, clean.stderr)
            self.assertIn("Checked 2 tracked public logs", clean.stdout)

    def test_tracked_symlink_is_not_read(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            subprocess.run(["git", "init", "-q", tmp], check=True)
            (root / "linked.log").symlink_to("/nonexistent/example")
            subprocess.run(["git", "add", "linked.log"], cwd=root, check=True)
            result = subprocess.run([sys.executable, os.fspath(SCRIPT)], cwd=root,
                                    capture_output=True, text=True)
            self.assertEqual(result.returncode, 1)
            self.assertIn("cannot safely read tracked log", result.stderr)


if __name__ == "__main__":
    unittest.main()
