#!/usr/bin/env python3
"""Rebuild benchmark/results.csv and benchmark/table.md from runs.json and the logs it names.

Nothing in the table is typed in by hand. For each run this script

  * parses the door's own record — the platform verdict record, the harness output in a log, or a
    transcribed verdict — for the verdict, its wall clock and (where the log carries one) the axiom
    that ended a rejection;
  * measures the artifact the verdict is about: sha256, bytes, lines;
  * refuses to build if any of those disagrees with what runs.json claims, if the log names a
    different artifact hash than the artifact on disk, or if a log carries no verdict at all.

Default mode is check: the generated files are compared with the committed ones and any difference
is an error. `--write` rewrites them.
"""

from __future__ import annotations

import argparse
import csv
import difflib
import io
import json
import re
import sys
import tempfile
from datetime import datetime
from hashlib import sha256
from pathlib import Path

BENCH = Path(__file__).resolve().parents[1]
ROOT = BENCH.parent
RUNS = BENCH / "runs.json"
CSV_PATH = BENCH / "results.csv"
MD_PATH = BENCH / "table.md"

MARKER = "Your solution is okay!"
AXIOM_RE = re.compile(r"Illegal axiom detected: '([^']+)'")
HARNESS_SECONDS_RE = re.compile(r"SECONDS=(\d+)")
HARNESS_STATUS_RE = re.compile(r"(?:COMPARATOR_RC|NEG_RC)=(\d+)")
HARNESS_BUILD_RE = re.compile(r"BUILD_RC=(\d+)")
HARNESS_REAL_RE = re.compile(r"^real ([\d.]+)$", re.MULTILINE)
TRANSCRIPTION_RE = re.compile(r"^([\d.]+) real\s+exit (\d+)", re.MULTILINE)
LOG_DATE_RE = re.compile(r"(\d{4}-\d{2}-\d{2})")
LOG_SHA_RE = re.compile(r"sha256 ([0-9a-f]{64})", re.MULTILINE)

COLUMNS = [
    "id",
    "task",
    "door",
    "outcome",
    "verdict_seconds",
    "artifact_bytes",
    "artifact_lines",
    "axioms",
    "cost_usd",
    "date",
    "log",
]


class Drift(Exception):
    pass


def text_of(path: Path) -> str:
    return path.read_text(encoding="utf-8")


def header_sha(text: str) -> str | None:
    """The artifact hash a log records, in either the '# main:' or the multiline '# artifact:' form.

    The challenge's own hash also sits in these headers, so only the artifact block is searched: the
    line that names the submitted body, plus whatever continuation lines follow it.
    """
    lines = text.splitlines()
    for index, line in enumerate(lines):
        opening = re.match(r"^#\s*(main|artifact):(.*)$", line)
        if opening is None:
            continue
        block = [opening.group(2)]
        cursor = index + 1
        while cursor < len(lines) and re.match(r"^#\s{6,}\S", lines[cursor]):
            block.append(lines[cursor])
            cursor += 1
        match = LOG_SHA_RE.search("\n".join(block))
        if match:
            return match.group(1)
    return None


def parse_colony_platform(text: str) -> dict:
    """A platform verdict record: the door reports build and judge time separately."""
    record = json.loads(text)
    costs = record["costs"]
    outcome = record["verdict"]["outcome"]
    if record["state"] != "accepted" or outcome != "accepted":
        raise Drift(f"{record['id']}: platform record is not an acceptance ({record['state']}/{outcome})")
    arrived = datetime.fromisoformat(record["arrived_at"].replace("Z", "+00:00"))
    started = datetime.fromisoformat(record["started_at"].replace("Z", "+00:00"))
    finished = datetime.fromisoformat(record["finished_at"].replace("Z", "+00:00"))
    return {
        "outcome": "accepted",
        "seconds": round(float(costs["build_seconds"]) + float(costs["judge_seconds"]), 2),
        "date": record["finished_at"][:10],
        "axiom": None,
        "sha": record["source_sha256"],
        "detail": {
            "build_seconds": float(costs["build_seconds"]),
            "judge_seconds": float(costs["judge_seconds"]),
            "queued_seconds": round((started - arrived).total_seconds(), 2),
            "job_seconds": round((finished - started).total_seconds(), 2),
            "end_to_end_seconds": round((finished - arrived).total_seconds(), 2),
            "run_url": record["run_url"],
            "seq": record["verdict"]["seq"],
            "kernels": [k["name"] for k in costs["kernels"] if k["outcome"] == "accepted"],
        },
    }


def verdict_of(marker: bool, status: int, build_status: int | None) -> str:
    """The door's rule: the closing marker is necessary and not sufficient; every status must be zero."""
    if marker and status == 0 and build_status in (None, 0):
        return "accepted"
    if marker:
        return "refused"
    return "rejected"


def parse_harness(text: str) -> dict:
    """Output of a judge.sh-family harness: SECONDS and a status line, plus the marker if accepted."""
    seconds = HARNESS_REAL_RE.search(text)
    status = HARNESS_STATUS_RE.search(text)
    counted = HARNESS_SECONDS_RE.search(text)
    if status is None:
        raise Drift("harness log has no COMPARATOR_RC/NEG_RC status line")
    if seconds is None and counted is None:
        raise Drift("harness log has no wall clock")
    rc = int(status.group(1))
    build = HARNESS_BUILD_RE.search(text)
    build_rc = int(build.group(1)) if build else None
    marker = MARKER in text
    outcome = verdict_of(marker, rc, build_rc)
    axiom = AXIOM_RE.search(text)
    header_date = LOG_DATE_RE.search(text.splitlines()[0]) if text.splitlines() else None
    return {
        "outcome": outcome,
        "seconds": float(seconds.group(1)) if seconds else float(counted.group(1)),
        "date": header_date.group(1) if header_date else None,
        "axiom": axiom.group(1) if axiom else None,
        "sha": header_sha(text),
        "detail": {"status": rc, "build_status": build_rc, "marker": marker},
    }


def parse_transcription(text: str) -> dict:
    """A verdict transcribed from a session record, with the comparator's own timing line."""
    match = TRANSCRIPTION_RE.search(text)
    if match is None:
        raise Drift("transcription has no '<seconds> real   exit <status>' line")
    rc = int(match.group(2))
    marker = MARKER in text
    outcome = verdict_of(marker, rc, None)
    if outcome != "accepted":
        raise Drift("transcription does not record an acceptance")
    header_date = LOG_DATE_RE.search(text.splitlines()[0])
    sha = header_sha(text)
    if sha is None:
        raise Drift("transcription records no artifact sha256, so it cannot be tied to the bytes it judged")
    return {
        "outcome": outcome,
        "seconds": float(match.group(1)),
        "date": header_date.group(1) if header_date else None,
        "axiom": None,
        "sha": sha,
        "detail": {"status": rc, "marker": marker},
    }


PARSERS = {
    "colony-platform": parse_colony_platform,
    "harness": parse_harness,
    "colony-transcription": parse_transcription,
}


def fmt_seconds(value: float) -> str:
    return f"{value:g}"


def load_runs() -> tuple[dict, list[dict]]:
    manifest = json.loads(text_of(RUNS))
    doors = manifest["doors"]
    rows = []
    problems = []
    for run in manifest["runs"]:
        log_path = ROOT / run["log"]["path"]
        if not log_path.is_file():
            raise Drift(f"{run['id']}: no log at {run['log']['path']}")
        parsed = PARSERS[run["log"]["kind"]](text_of(log_path))

        if parsed["outcome"] != run["outcome"]:
            raise Drift(
                f"{run['id']}: runs.json says {run['outcome']}, the log's own reading is {parsed['outcome']}"
            )
        if parsed["date"] and parsed["date"] != run["date"]:
            raise Drift(f"{run['id']}: runs.json says {run['date']}, the log says {parsed['date']}")
        if parsed["axiom"] and parsed["axiom"] != run["axioms"]:
            raise Drift(
                f"{run['id']}: runs.json says axioms {run['axioms']!r}, the log names {parsed['axiom']!r}"
            )

        artifact = run["artifact"]
        if artifact["path"]:
            artifact_path = ROOT / artifact["path"]
            if not artifact_path.is_file():
                raise Drift(f"{run['id']}: no artifact at {artifact['path']}")
            payload = artifact_path.read_bytes()
            measured = {
                "sha256": sha256(payload).hexdigest(),
                "bytes": len(payload),
                "lines": len(payload.decode("utf-8").splitlines()),
            }
            for field, value in measured.items():
                if value != artifact[field]:
                    raise Drift(
                        f"{run['id']}: artifact {field} is {value}, runs.json claims {artifact[field]}"
                    )
            artifact_sha = measured["sha256"]
        else:
            artifact_sha = artifact["sha256"]

        if parsed["sha"] and artifact_sha and parsed["sha"] != artifact_sha:
            raise Drift(
                f"{run['id']}: the log names artifact {parsed['sha']}, runs.json names {artifact_sha}"
            )

        rows.append(
            {
                "id": run["id"],
                "task": run["task"],
                "door": run["door"],
                "outcome": parsed["outcome"],
                "verdict_seconds": fmt_seconds(parsed["seconds"]),
                "artifact_bytes": str(artifact["bytes"]) if artifact["bytes"] else "n/a",
                "artifact_lines": str(artifact["lines"]) if artifact["lines"] else "n/a",
                "axioms": run["axioms"],
                "cost_usd": run["cost_usd"],
                "date": run["date"],
                "log": run["log"]["path"],
                "_seconds": parsed["seconds"],
                "_detail": parsed["detail"],
                "_note": run["note"],
                "_artifact": artifact,
                "_reference": run.get("reference"),
            }
        )
        problems.append(
            f"ok   {run['id']:<26} {parsed['outcome']:<9} {fmt_seconds(parsed['seconds']):>6} s   {run['log']['path']}"
        )
    return doors, rows, problems


def link(target: str, label: str | None = None) -> str:
    """A relative link from benchmark/table.md to a repo path."""
    relative = Path(target).relative_to("benchmark") if target.startswith("benchmark/") else Path("..") / target
    return f"[{label or Path(target).name}]({relative.as_posix()})"


def fmt_minutes(seconds: float) -> str:
    return f"{seconds / 60:.1f} min"


def by_door(doors: dict, rows: list[dict]) -> str:
    lines = [
        "| door | checker | toolchain | runs | accepted | rejected | refused | median verdict, s |",
        "|---|---|---|---|---|---|---|---|",
    ]
    for key, door in doors.items():
        selected = [row for row in rows if row["door"] == key]
        if not selected:
            continue
        counts = {name: sum(1 for row in selected if row["outcome"] == name) for name in ("accepted", "rejected", "refused")}
        ordered = sorted(row["_seconds"] for row in selected)
        middle = len(ordered) // 2
        median = ordered[middle] if len(ordered) % 2 else round((ordered[middle - 1] + ordered[middle]) / 2, 2)
        lines.append(
            f"| `{key}` | {door['checker']} | {door['toolchain']} | {len(selected)} | "
            f"{counts['accepted']} | {counts['rejected']} | {counts['refused']} | {fmt_seconds(median)} |"
        )
    return "\n".join(lines)


def render(doors: dict, rows: list[dict]) -> tuple[str, str]:
    buffer = io.StringIO()
    writer = csv.DictWriter(buffer, fieldnames=COLUMNS, lineterminator="\n", extrasaction="ignore")
    writer.writeheader()
    for row in rows:
        writer.writerow(row)
    csv_text = buffer.getvalue()

    accepted = [row for row in rows if row["outcome"] == "accepted"]
    total = sum(row["_seconds"] for row in rows)
    mean_accepted = sum(row["_seconds"] for row in accepted) / len(accepted)
    hosted = [row for row in rows if row["door"] == "colony-hosted"]
    hosted_detail = hosted[0]["_detail"] if hosted else None

    body = [
        "# Verified answers, by door — the table",
        "",
        "*Generated by [`src/build_table.py`](src/build_table.py) from [`runs.json`](runs.json) and the logs it names. "
        "Do not edit by hand: `bash reproduce.sh` rebuilds this file and [results.csv](results.csv) and fails when "
        "either has drifted. The methodology — what one attempt is, what a verdict is, how cost is counted, and what "
        "the sample cannot support — is in [README.md](README.md).*",
        "",
        "| id | task | door | outcome | verdict, s | artifact, bytes | lines | axioms | cost, USD | date | log |",
        "|---|---|---|---|---|---|---|---|---|---|---|",
    ]
    for row in rows:
        body.append(
            f"| `{row['id']}` | {row['task']} | `{row['door']}` | **{row['outcome']}** | "
            f"{row['verdict_seconds']} | {row['artifact_bytes']} | {row['artifact_lines']} | "
            f"{row['axioms']} | {row['cost_usd']} | {row['date']} | {link(row['log'])} |"
        )
    if hosted_detail and hosted_detail.get("run_url"):
        body.append("")
        body.append(
            f"The hosted run `{hosted[0]['id']}` also has the provider's own job record: "
            f"[actions run]({hosted_detail['run_url']}), ledger entry {hosted_detail['seq']}."
        )

    body += [
        "",
        "An artifact cell reading `n/a` is a run whose submitted bytes were not kept; the sha256 of those bytes "
        "is in the log and in [`runs.json`](runs.json). A verdict in seconds is the door's own check latency: for a "
        "local run, the harness's wall clock for building the answer and running the checker, dependency replay "
        "included; for the hosted run, the platform's build plus judge time. Queueing and runner start-up are "
        "outside it and are reported separately below.",
        "",
        "## By door",
        "",
        by_door(doors, rows),
        "",
        f"Of {len(rows)} runs, {len(accepted)} were accepted. The rejected and refused rows are controls: a negative "
        "control that must fail, and a body that prints the door's closing marker without earning it. They are in "
        "the table because a pass rate with the controls removed is not a measurement of anything.",
        "",
        "## Time to a verified answer",
        "",
        f"- Every run in the table: **{fmt_seconds(total)} s** of checker time, **{fmt_minutes(total)}**.",
        f"- Mean verdict over the {len(accepted)} accepted runs: **{mean_accepted:.2f} s** (**{fmt_minutes(mean_accepted)}**).",
        "- The spread inside one door is large: two runs of the same accepted body on the conjectures door took "
        f"{fmt_seconds(min(row['_seconds'] for row in rows if row['door'] == 'conjectures-local' and row['outcome'] == 'accepted'))} s "
        f"and {fmt_seconds(max(row['_seconds'] for row in rows if row['door'] == 'conjectures-local' and row['outcome'] == 'accepted'))} s, "
        "so a single verdict time is not a property of the artifact.",
        "- The same proof is cheap on one door and expensive on another: the m = 52 body is checked in "
        f"{fmt_seconds(min(row['_seconds'] for row in rows if row['door'] == 'colony-local'))} s on the colony door, "
        "where the goal imports no library, while the Erdős–Szekeres body needs the Mathlib graph and never checks "
        "in under seven minutes. Verdict cost follows the pinned dependency graph, not the proof.",
        "",
    ]

    if hosted_detail:
        body += [
            "## The one hosted verdict, decomposed",
            "",
            "The Colony record carries timestamps, so the part of the wait that belongs to the checker can be "
            "separated from the part that belongs to the provider's runners:",
            "",
            "| span | seconds | what it is |",
            "|---|---|---|",
            f"| arrival → start | {hosted_detail['queued_seconds']:.1f} | queue behind other answers |",
            f"| start → finish | {hosted_detail['job_seconds']:.1f} | the provider's job: checkout, build, checker, upload |",
            f"| └ build + judge | {hosted_detail['build_seconds'] + hosted_detail['judge_seconds']:.1f} | the checker itself, as the platform reports it |",
            f"| arrival → finish | {hosted_detail['end_to_end_seconds']:.1f} | what the submitter waits |",
            "",
            f"Checked by {len(hosted_detail['kernels'])} kernels: {', '.join(hosted_detail['kernels'])}. The "
            f"{hosted_detail['job_seconds'] - hosted_detail['build_seconds'] - hosted_detail['judge_seconds']:.0f} s "
            "between the checker's own cost and the job's wall clock is runner set-up and artifact handling. It is "
            "the provider's clock, measured once, and not something this repository can make smaller.",
            "",
        ]

    body += [
        "## Notes on the runs",
        "",
    ]
    for row in rows:
        body.append(f"- **`{row['id']}`** — {row['_note']}")
    body += [
        "",
        "## Artifacts",
        "",
        "| id | artifact | sha256 |",
        "|---|---|---|",
    ]
    for row in rows:
        artifact = row["_artifact"]
        if artifact["path"]:
            body.append(f"| `{row['id']}` | {link(artifact['path'])} | `{artifact['sha256']}` |")
        elif artifact["sha256"]:
            body.append(f"| `{row['id']}` | not retained | `{artifact['sha256']}` (from the log) |")
        else:
            body.append(f"| `{row['id']}` | not retained | not recorded |")
    body += [
        "",
        "Every retained artifact is checked against its recorded sha256, byte count and line count by "
        "[`src/build_table.py`](src/build_table.py) before the table is written.",
        "",
    ]
    return csv_text, "\n".join(body)


SELF_TESTS = [
    (
        "an accepted run needs the marker and two zero statuses",
        "harness",
        "# judge.sh run 2026-12-14T00:00:00Z\nYour solution is okay!\nSECONDS=10 BUILD_RC=0 COMPARATOR_RC=0\n",
        "accepted",
    ),
    (
        "a failed build is refused even when the comparator passes",
        "harness",
        "# judge.sh run 2026-12-14T00:00:00Z\nYour solution is okay!\nSECONDS=10 BUILD_RC=1 COMPARATOR_RC=0\n",
        "refused",
    ),
    (
        "a printed marker with a failing comparator is refused",
        "harness",
        "# judge.sh run 2026-12-14T00:00:00Z\ninfo: Your solution is okay!\nerror: Illegal axiom detected: 'sorryAx'\n"
        "SECONDS=10 BUILD_RC=0 COMPARATOR_RC=1\n",
        "refused",
    ),
    (
        "a body closed over sorryAx is rejected",
        "harness",
        "# judge.sh run 2026-12-14T00:00:00Z\nerror: Illegal axiom detected: 'sorryAx'\nSECONDS=10 COMPARATOR_RC=1\n",
        "rejected",
    ),
    (
        "the artifact hash is read from an artifact block, not from the challenge beside it",
        "harness",
        "# judge.sh run 2026-12-14T00:00:00Z\n"
        "# challenge: ../C.lean  sha256 " + "a" * 64 + "\n"
        "# artifact:  research/x.lean\n#            sha256 " + "b" * 64 + "\n"
        "Your solution is okay!\nSECONDS=10 BUILD_RC=0 COMPARATOR_RC=0\n",
        "accepted",
        "b" * 64,
    ),
    (
        "the artifact hash is read from a main line",
        "harness",
        "# judge.sh run 2026-12-14T00:00:00Z\n"
        "# challenge: ../C.lean  sha256 " + "a" * 64 + "\n"
        "# main:      ../Main.lean  sha256 " + "c" * 64 + "\n"
        "Your solution is okay!\nSECONDS=10 BUILD_RC=0 COMPARATOR_RC=0\n",
        "accepted",
        "c" * 64,
    ),
    (
        "a transcription without an artifact hash is refused at build time",
        "transcription",
        "# below_56, case m = 52 — first local verdict, 2026-12-14\nYour solution is okay!\n28.33 real   exit 0\n",
        None,
    ),
    (
        "a transcription with an artifact hash is accepted",
        "transcription",
        "# below_56, case m = 52 — first local verdict, 2026-12-14\n"
        "# artifact:  research/x.lean\n#            sha256 " + "d" * 64 + "\n"
        "Your solution is okay!\n28.33 real   exit 0\n",
        "accepted",
        "d" * 64,
    ),
]


def self_test() -> int:
    """The verdict rule and the hash extraction, against logs shaped like the ones in evidence/."""
    failures = 0
    for case in SELF_TESTS:
        name, kind, payload, expected_outcome = case[:4]
        expected_sha = case[4] if len(case) > 4 else ...
        parser = {"harness": parse_harness, "transcription": parse_transcription}[kind]
        try:
            parsed = parser(payload)
        except Drift as error:
            if expected_outcome is None:
                print(f"ok   {name}")
            else:
                failures += 1
                print(f"FAIL {name}: unexpected refusal ({error})", file=sys.stderr)
            continue
        if expected_outcome is None:
            failures += 1
            print(f"FAIL {name}: parsed {parsed['outcome']}, expected a refusal", file=sys.stderr)
            continue
        if parsed["outcome"] != expected_outcome:
            failures += 1
            print(f"FAIL {name}: {parsed['outcome']} != {expected_outcome}", file=sys.stderr)
            continue
        if expected_sha is not ... and parsed["sha"] != expected_sha:
            failures += 1
            print(f"FAIL {name}: sha {parsed['sha']} != {expected_sha}", file=sys.stderr)
            continue
        print(f"ok   {name}")
    return 1 if failures else 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true", help="rewrite results.csv and table.md")
    parser.add_argument("--self-test", action="store_true", help="check the verdict rule against synthetic logs")
    args = parser.parse_args()

    if args.self_test:
        return self_test()

    try:
        doors, rows, notes = load_runs()
        csv_text, md_text = render(doors, rows)
    except Drift as error:
        print(f"drift: {error}", file=sys.stderr)
        return 1

    for line in notes:
        print(line)

    if args.write:
        CSV_PATH.write_text(csv_text, encoding="utf-8", newline="\n")
        MD_PATH.write_text(md_text, encoding="utf-8", newline="\n")
        print(f"wrote {CSV_PATH.relative_to(ROOT)} and {MD_PATH.relative_to(ROOT)}")
        return 0

    status = 0
    for path, generated in ((CSV_PATH, csv_text), (MD_PATH, md_text)):
        committed = text_of(path) if path.is_file() else ""
        if committed == generated:
            print(f"ok   {path.relative_to(ROOT)} matches the evidence")
            continue
        status = 1
        print(f"drift: {path.relative_to(ROOT)} does not match what the evidence produces", file=sys.stderr)
        with tempfile.NamedTemporaryFile("w+", suffix=path.suffix, delete=False) as handle:
            handle.write(generated)
            fresh = handle.name
        diff = difflib.unified_diff(
            committed.splitlines(keepends=True),
            generated.splitlines(keepends=True),
            fromfile=f"committed/{path.name}",
            tofile=f"rebuilt/{path.name}",
        )
        sys.stderr.writelines(list(diff)[:60])
        print(f"(rebuilt copy: {fresh})", file=sys.stderr)
    if status:
        print("run `bash benchmark/reproduce.sh --write` after checking the evidence", file=sys.stderr)
    return status


if __name__ == "__main__":
    sys.exit(main())
