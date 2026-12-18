# Minimal moduli for modular Golomb rulers — acceptance records

These machine-readable research records and their generated table address
**problem 6 of Gupta–O'Bryant, [arXiv:2605.14229v2](https://arxiv.org/abs/2605.14229)**:

> Given `g` and `b`, what is the smallest `m` such that `Z/mZ` contains `g + b` elements
> making a `g`-Golomb ruler?

A record is one verdict on one question, written so that someone who has never met this project
can re-run the check and disagree with us on the evidence rather than on trust. Nothing here is
an external acceptance: every record states what was verified mechanically, by which route, and
what was not verified at all.

[Read the results table](table.md) · [Check a witness](#how-to-check-a-record-yourself) · [Run the harness](harness/README.md)

## Contents

| Path | What it is |
|---|---|
| [Machine-readable records](records/) | Per-cell results, four exclusions for row `(3,10)`, the arrangement count at 56 and the theorem about the walk. |
| [Results table](table.md) | The minimal-modulus table, one row per cell and rule, with the witness and how everything below the value was closed |
| [Table data](table.json) | The same table as data: `rows` (29 cell rows), `row_3_10` (2 rows), the toolchain pins and the rule definitions |
| [Task cards](cards/) | Original task statements and follow-on work. The enumeration result for [55](records/mg-row-3-10-m55.json) is now recorded; formal certification and cheaper checks are separate questions. |
| [Harness guide](harness/README.md) | Entry points, prerequisites, counters and Lean development. Consult each record’s limits before treating a run as a check of the full result. |
| [Witness checker](scripts/verify.py) · [Method addendum](ADDENDUM.md) | Literal predicate for witnesses, plus the supplementary analysis and its verification limits. |

## The two rules

For `S ⊆ Z/mZ` and a nonzero shift `t`, the *sources* of `t` are the notes `x ∈ S` with `x + t ∈ S`.

* **strict** — `S` is a `g`-Golomb ruler iff `|sources(t)| ≤ g` for every nonzero `t`;
* **soft** — the same, except that `|sources(t)| = g + 1` is allowed when that set of sources is
  invariant under `x ↦ x + t` (the chord meets itself under a symmetry of the cyclic group).

The rules coincide when `gcd(g+1, m) = 1` and can differ otherwise, so every cell is stated twice
where both were settled.

## What a record contains

| Field | Content |
|---|---|
| `id` | `<family>-<cell or row>-<rule or modulus>`, matching the file name |
| `source` | The paper, the problem number, and the **verbatim** quote of the question |
| `pins` | Everything needed to repeat the run: Lean toolchain tag and commit, script `sha256` values, solver, machine |
| `criterion` | The executable criterion for the upper side (a witness a literal checker accepts) and the lower side (kernel bound, a published theorem, or an exhaustive enumeration) |
| `run` | The command actually executed, per-modulus verdicts, node and leaf counts, the witness, wall-clock time, and the start timestamp |
| `result` | `accepted` / `rejected` / `error`, the smallest modulus where the record settles one, and a tail of the output |
| `negative_control` | The input that **must** be rejected, and what the run confirmed — without this a check is worth nothing |
| `verdict` | One of the four forms below |
| `limits` | What was not checked, and why |
| `reproduce` | The command that repeats the run |

## Verdict forms

Exactly one of these, never "broadly yes":

* **A wrong** — the claim under test fails, and here is the counterexample;
* **B correct** — the claim holds, and here is the certificate;
* **partial — and where exactly** — part of the claim is mechanical, part is not; the record says
  which part and how it was obtained;
* **cannot be decided, and why** — the record names the missing semantics, resource or closed layer.

A `partial` verdict here means what it says: the witness at the value is exact and checked, while
the moduli between the counting bound and the value are excluded by a complete enumeration rather
than by the kernel, so the value rests on a computational cover as well as on the proof.

## How to check a record yourself

Run the witness commands below from the `golomb/` directory. They verify a proposed witness, not minimality. Follow the [harness guide](harness/README.md) for lower-bound checks and the commands that rerun enumerations.

1. **The witness.** Every cell record quotes a witness set. The checker is deliberately literal — no
   pruning, no symmetry reduction, one line per nonzero shift:

   ```
   $ python3 scripts/verify.py check 2 4 18 0,1,2,4,7,12
   rule=soft g=2 b=4 m=18 S=[0, 1, 2, 4, 7, 12] canonical=True valid=True
     t= 1 r= 2 sources=[0, 1] ok=True
     ...
   ```

   Accept the witness when the first line ends `valid=True` and no shift reports `ok=False`.
   (`r` is the number of sources of that shift; under the strict rule it must never exceed `g`.)
   The rule is explicit: `--rule soft` is the default, `--rule strict` refuses a set whose witness
   needs the invariant exception, and `canonical=False` means the input was not `g + b` distinct
   residues below `m` at all (it is judged invalid, not silently reduced).

2. **The lower side.** `criterion.lower` names the route per record: a theorem of the kernel
   development over the counting bound `n(n-1) ≤ g(m-1)` (soft: `+ #R`, where `R` is the set of
   shifts that can carry an invariant `(g+1)`-set), Bruck–Ryser–Chowla where the counting bound is
   exact, or an exhaustive walk whose node and leaf counts are quoted in `run`.

3. **The negative control.** Each record names an input the same machinery has to reject, and
   reports that rejection. Three controls can be reproduced with the shipped checker alone:

   ```
   $ python3 scripts/verify.py check 2 4 17 0,1,2,4,7,12     # 18-witness at m = 17
   rule=soft g=2 b=4 m=17 S=[0, 1, 2, 4, 7, 12] canonical=True valid=False

   $ python3 scripts/verify.py check 4 4 14 0,3,4,6,8,9,10,11 # 15-witness at m = 14
   rule=soft g=4 b=4 m=14 S=[0, 3, 4, 6, 8, 9, 10, 11] canonical=True valid=False

   $ python3 scripts/verify.py check 3 10 56 0,1,2,4,8,9,13,19,21,24,31,34      # 12 notes, not 13
   rule=soft g=3 b=10 m=56 S=[0, 1, 2, 4, 8, 9, 13, 19, 21, 24, 31, 34] canonical=False valid=False
   ```

   The same checker on the full pinned witness returns `valid=True`:

   ```
   $ python3 scripts/verify.py check 3 10 56 0,1,2,4,8,9,13,19,21,24,31,34,40 --rule strict
   rule=strict g=3 b=10 m=56 S=[0, 1, 2, 4, 8, 9, 13, 19, 21, 24, 31, 34, 40] canonical=True valid=True
   ```

## What is not here

* **Run logs.** The enumeration output runs to a few kilobytes per modulus; the counts that matter are
  quoted in each record's `run` field and in `table.json`.
* **Build output and binaries.** `harness/` ships sources only; `.lake/` and the compiled counters are
  ignored, and the harness README says how to build them.
* **Three cells from an earlier pass.** `(2,3)`, `(3,3)` and `(3,4)` appear in the table with the note
  that an earlier pass closed them; they are not re-recorded here.
* **Not a single kernel certificate for `(3,10)`.** The table combines analytic arguments and complete enumerations. For example, [the soft case at 52](records/mg-row-3-10-m52.json) was excluded by enumeration. The [evidence-by-modulus table](../programs/research-as-a-service/EXP-002-below-56.md#cases-in-this-queue) distinguishes the separate local Lean and Golomb records.

## Provenance

Every record carries `pins.toolchain: leanprover/lean4:v4.36.0`, the source commit
`611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9`, the machine (`arm64 Darwin 27.2.0`) and the start
timestamp of the run. The records are dated 2026-12-15 in `run.when` or `date`.

If a witness in this tree fails `scripts/verify.py`, or a quoted node count does not match a re-run
of the pinned harness, that is the finding — please open an issue with the command and the output.
