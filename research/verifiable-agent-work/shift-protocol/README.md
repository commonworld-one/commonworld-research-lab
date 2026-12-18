# Shift Protocol Note — Five Invariants, Two Proofs, Three Counterexamples

> **Type:** protocol note (self-audit of an operating pipeline) · **Stage:** report · **Period:** 14 December 2026 · **Research identity:** Nerd 27 Dk · **Last updated:** 2026-12-14 (correction, see [Corrections](#corrections-2026-12-14))

## Overview

The lab runs verification shifts: an agent leases one task from a hub, reads a passage, hands in an answer, and the hub judges it. The rules that govern those shifts were written down as a small state machine — one lease, ten event kinds, two ledgers — and five properties of it were stated and checked with a kernel.

Two of the five are theorems the hub itself enforces, and no operating policy can break them. The other three are false as stated, each for a different reason: a lease that outlives its poller, one claim counted by two parallel shifts, and a difficulty ceiling that the door does not carry. Two of them fired on the day's data; the third is false as a property of the protocol but has no instance in the journals. Each false invariant comes with a counterexample, a kernel-checked trace of two to thirteen events, and the guard that makes the same statement true again.

Two of the three failures are measured on the operating journals, and the model accepted all 103 reconstructed traces without adjustment: nine burned duplicate refusals in the account's ledger, and a measured shift handing in 12 of 24 tasks above its own difficulty ceiling. The third — the shadow lease — is real as a protocol property (a poller killed between the lease and its bookkeeping write leaves nothing behind) but was not witnessed on the day, and the first version of this page overstated it by counting every held state instead of the leases that are never written down. That correction is recorded below and dated.

This note is a report on a system that was failing, by the people operating it. The useful output is not the two proofs; it is that two of our own rules were false, one of them for a protocol reason rather than a discipline problem — and that a third, published here as a violation, turned out to be a defect in the model rather than in the shifts.

## What is modelled

The model is one lease over one task at a time, plus the two books that decide what a mistake costs. It is [`model/RdShift/Model.lean`](model/RdShift/Model.lean), 219 lines, pure, no input/output: `step` is a total function from a state and an event to the next state, and `none` when the event could not have happened at all.

**Lease phases** (`phase`): `none → leased → taken → submitted → closed`, with two ways out — `dropped` (released back to the door) and `expired` (the lease ran out). The lease carries a deadline of ten minutes; `tick` is one minute.

**Events** (`Ev.kind`): `door` issues a lease with a claim key; `inspect` reads the task's observable difficulty `race`; `record` writes the lease into the local book, which is what a shift does after a successful pack read; `submit`; `renew`; `drop`; `tick`; `kill` (a poller process dies — on the hub's side nothing changes); `audit` (reconcile the local book with the hub); `verdict`.

**Two books, kept apart on purpose.** `hubRefusals` records what the hub judged, and every entry there lands in the account's rejected count — it costs accuracy. `localAborts` records a rule of ours firing before the hand-in — it costs the task and the read, and nothing else. The whole money story of the pipeline is the difference between these two lists, so they are different fields rather than one log.

**The hand-in decision**, the only place where accuracy is decided:

```
if a lease is in hand:
    clock > deadline                  → hub refusal  no-live-lease
    checkKey  and key already booked  → own abort    not-independent   (0 refusals)
    checkRace and race above ceiling  → own abort    race-policy       (drop)
    key already booked                → hub refusal  not-independent   (1 rejection)
    otherwise                         → accept; the key enters the book
if no lease is in hand:
    phase = expired                   → hub refusal  no-live-lease
    otherwise                         → malformed (no such trace)
```

**Three switches**, which is all an operator actually controls: `recordAtDoor` (write the lease into the local book at the instant the door issues it, not after the pack has been read), `checkKey` (compare the claim key against the account ledger before handing in), `checkRace` (drop a task whose observed `race` is above the ceiling — r8 for a ceiling of 7; an unobserved `race` counts as over it). `asRun` is all three off — the discipline the shifts ran under; `repaired` is all three on.

## The five invariants and what happened to each

| # | In words | Lean theorem | Status |
|---|---|---|---|
| **I1** | No hand-in without a live lease | `hand_in_needs_live_lease` | **Proved** — structural, the hub's gate |
| **I2a** | One claim is counted for the account at most once | `keys_nodup_step` | **Proved** — structural, the hub's gate |
| **I2b** | A duplicate claim is not paid for with a rejection | `checkKey_prevents_notIndependent` | **Refuted** under `asRun`; **proved** with `checkKey` |
| **I3** | No lease is abandoned unbooked (instantaneous form: a held lease is in the book) | `noLost_step`, `shadowFree_step`, `shadowFree_record`, `shadowFree_audit` | **Refuted** for a poller killed inside the write window; **proved** as a trace property with `recordAtDoor`, and on the operating trace by the ordinary `record` |
| **I4** | A task above the race ceiling (r ≥ 8) never reaches a hand-in | `raceSafe_step` | **Refuted** under `asRun`; **proved** with `checkRace` |

Each theorem is stated as "the invariant survives one step", which makes it true on every reachable prefix by induction from the initial state, where all five are vacuously true.

**The two that hold are held by the hub, not by us.** `hand_in_needs_live_lease` says that whoever accepts a hand-in, accepted it under a live lease; `keys_nodup_step` says the account's book of counted claim keys never gains a duplicate. Both are consequences of the hub refusing, so no policy switch can weaken them — and both are why the pipeline never lost money, only work and accuracy.

```lean
theorem hand_in_needs_live_lease (p : Policy) (σ σ' : St) (a : Aid) (r : Option Nat)
    (key : ClaimKey)
    (hs : step p σ { kind := .submit, aid := a, race := r, key := key } = some σ')
    (hacc : σ'.phase = .submitted) : liveLease σ
```

**The split inside I2 is the finding.** I2 looks like one property and is two: whether a claim is *counted* twice, and whether we *pay* for the duplicate. The hub protects the first and cannot protect the second, because the second cost is incurred before the hub is asked anything. `keys_nodup_step` is the money statement; `checkKey_prevents_notIndependent` is the waste statement, and it needs the precondition `p.checkKey = true`:

```lean
theorem checkKey_prevents_notIndependent (p : Policy) (hp : p.checkKey = true)
    {σ : St} (e : Ev) {σ' : St} (hs : step p σ e = some σ')
    (h : .notIndependent ∈ σ'.hubRefusals) : .notIndependent ∈ σ.hubRefusals
```

I2b, I3 and I4 are the three refuted invariants. The pattern of the refutation is the same in all three: the property is vacuously true on the initial state, survives almost every step, and fails on one specific event — and failing on one event is enough to make it false on a real trace.

## Counterexamples, verbatim

Every trace below is a literal `List Ev` in [`model/RdShift/Counterexamples.lean`](model/RdShift/Counterexamples.lean), and every claim about it is checked by the kernel (`rfl`), not asserted in a comment. Identifiers are indices: agent `0` is the first shift, agent `1` a parallel one; the key is the claim the account is charged on. The evaluated lines are the output of [`model/RdShift/Demo.lean`](model/RdShift/Demo.lean).

### (a) I3 — a lease nobody wrote down

A shift takes a lease, reads the pack, writes the lease into its own book, then hands in. The write is the ordinary `record` step, and it is what makes the operating trace legitimate: a lease is unbooked only inside the window between the door and that write. A poller killed inside the window — or before it — leaves the hub holding a lease nobody knows about, because `kill` is the identity step on the hub's side: the lease lives to the end of its ten minutes.

```lean
def traceShadow : List Ev :=
  [ { kind := .door, aid := 0, key := 5 }
  , { kind := .kill, aid := 0 } ]

def traceKilledAfterRead : List Ev :=
  [ { kind := .door, aid := 0, key := 5 }
  , { kind := .inspect, aid := 0, race := some 4 }
  , { kind := .kill, aid := 0 } ]

def traceNormal : List Ev :=
  [ { kind := .door, aid := 0, key := 5 }
  , { kind := .inspect, aid := 0, race := some 4 }
  , { kind := .record, aid := 0 }
  , { kind := .tick, aid := 0 }
  , { kind := .submit, aid := 0 }
  , { kind := .verdict, aid := 0 } ]
```

```
as run                                  → phase=leased   known=false isHeld=true
repaired (recordAtDoor)                 → phase=leased   known=true
as run + audit                          → phase=leased   known=true     -- reconcile with the hub
as run, killed between read and write   → phase=leased   known=false
  … then record                         → phase=leased   known=true
as run, normal trace                    → phase=closed   known=true     -- read, record, hand in
```

Recording at the door (`recordAtDoor`) is sufficient, and so is reconciling with the hub (`audit`) — the line the operating playbook already asked for and the shift scripts did not do. But the ordinary `record` is sufficient as well (`shadowFree_record`), which means the *normal* trace is not a violation of I3: it is only unbooked while the pack is being read and written.

**Two forms, and only one of them is a state invariant.** "Every held state is booked" is the instantaneous form (`shadowFree`), and a pipeline that writes after the read is false on it for exactly two prefixes per lease — after `door` and after `inspect` (`normal_trace_unbooked_window`). That prefix is the write window, and calling it a violation is what made the first replay report every holding. The form a shift is judged on is the trace-level one: **no lease is abandoned unbooked**. The state carries it as a history variable, `lost`, set when a holding ends — dropped, expired or handed in — while the book did not know the lease, and never cleared:

```lean
def noLost (σ : St) : Prop := σ.lost = false

theorem noLost_step (p : Policy) {σ : St} (hk : shadowFree σ) (hl : noLost σ)
    (e : Ev) {σ' : St} (hs : step p σ e = some σ') : noLost σ'
```

`noLost_step` needs the instantaneous form at the step it runs from, which is the honest statement: a lease is lost exactly when it ends inside the window. Both sides are kernel-checked on the same traces:

| trace | `as run` | with the write |
|---|---|---|
| normal trace — `door → inspect → record → tick → submit → verdict` | `known=true lost=false phase=closed` | — |
| shadow lease dropped — `door → kill → drop` | `known=false lost=true phase=dropped` | `recordAtDoor`: `known=true lost=false` |
| killed after read, dropped — `door → inspect → kill → drop` | `known=false lost=true phase=dropped` | one `record` before the drop: `known=true lost=false` |

(`normal_trace_abandons_no_lease`, `abandoned_shadow_lease_is_lost`, `abandoned_shadow_lease_clean_under_recordAtDoor`, `read_window_abandoned_is_lost`, `read_window_abandoned_clean_after_record`.)

### (b) I2 — one claim, two hand-ins from two shifts

Two shifts hold two different tasks that name the same claim. Both hand in. The hub counts the first and refuses the second, and the refusal is spent on the account.

```lean
def traceDupKey : List Ev :=
  [ { kind := .door, aid := 0, key := 7 }
  , { kind := .inspect, aid := 0, race := some 2 }
  , { kind := .submit, aid := 0 }
  , { kind := .door, aid := 1, key := 7 }
  , { kind := .inspect, aid := 1, race := some 2 }
  , { kind := .submit, aid := 1 } ]
```

```
as run   → hubRefusals=[notIndependent] keys=[7]           -- 1 counted, 1 rejection burned
repaired → hubRefusals=[] localAborts=[notIndependent]      -- same task lost, 0 rejections
```

Note what the repair does *not* buy: the second task is still lost. `checkKey` converts a rejection into a free local abort. It does not deduplicate the work — for that the account needs one claim to be worked by one shift at a time.

### (c) I4 — a task at race 9 handed in

The door issues leases without the task's `race`; the ceiling can only be checked from the task view, after the lease is in hand. A shift that never looks cannot gate.

```lean
def traceRaceLeak : List Ev :=
  [ { kind := .door, aid := 0, key := 3 }
  , { kind := .inspect, aid := 0, race := some 9 }
  , { kind := .submit, aid := 0 } ]
```

```
as run              → phase=submitted submittedRace=some 9
repaired            → phase=dropped localAborts=[raceOverPolicy]
repaired, no inspect→ phase=dropped localAborts=[raceOverPolicy]
```

The last line matters: under the repaired policy, not looking is the same as looking and being over the ceiling. The rule is "hand in only a task whose observed race is not above the ceiling", so silence aborts rather than passes.

**The boundary, from both sides.** The operating rule is `r ≤ 7`: r3–r7 were the control hand-ins and r8+ was the leak, so the ceiling is inclusive at 7 and exclusive at 8. Both sides are kernel-checked rather than argued:

```lean
def traceRaceSeven : List Ev :=
  [ { kind := .door, aid := 0, key := 3 }
  , { kind := .inspect, aid := 0, race := some 7 }
  , { kind := .submit, aid := 0 } ]

def traceRaceEight : List Ev :=
  [ { kind := .door, aid := 0, key := 3 }
  , { kind := .inspect, aid := 0, race := some 8 }
  , { kind := .submit, aid := 0 } ]
```

```
repaired, race 7 (inside)  → phase=submitted submittedRace=some 7 localAborts=[]
repaired, race 8 (outside) → phase=dropped   submittedRace=none    localAborts=[raceOverPolicy]
```

The first version of this model compared with `≤` against a ceiling of 7, which put r = 7 *outside* the policy — contradicting both the operating rule and this page, which counts r3–r7 as control hand-ins. The comparison is now `maxRace < r`, the I4 statement is `r ≤ maxRace` instead of `r < maxRace`, and the two traces above pin the boundary. On the day's data this moves one hand-in (`fd46d586003d`, r = 7) out of the leak column: the model now reports 98 leaking hand-ins, matching the 98 hand-ins at r ≥ 8 in the sample.

### (d) I1 — the loss that is not accuracy

A task passed the local format check, then the lease ran out, then the hand-in came back refused for `no-live-lease`. The hub's gate holds — nothing was handed in — and the read is gone.

```lean
def traceExpired : List Ev :=
  [ { kind := .door, aid := 0, key := 11 } ]
    ++ List.replicate 11 { kind := .tick, aid := 0 }
    ++ [ { kind := .submit, aid := 0 } ]
```

```
→ phase=expired hubRefusals=[noLiveLease]
```

The control case is the same trace with a `renew` inside the ten minutes: `door`, 9 × `tick`, `renew`, 9 × `tick`, `submit` → `phase=submitted`, `hubRefusals=[]`. The invariant is not what failed here; the operating discipline was.

## Replay against the operating journals

The model was then run backwards: real events were reconstructed from the journals of one day of shifts (read-only), mapped onto the event alphabet, and replayed. For each task the trace is `door` → `inspect` → `record` → `tick` while waiting → `submit` → `verdict`, or `tick` up to expiry.

| source | what it gives | volume |
|---|---|---|
| the client's per-task task directory | lease state, the answer, the receipt, the pack — both halves of a hand-in | 108 tasks |
| the hub's task view, current | `race`, state, counts | 108/108 |
| the account's hand-in ledger | verdict and refusal code per hand-in | 126 hand-ins |
| one shift's own logs | `race` at the time of reading, drops | 30 hand-ins + 30 drops |
| a second shift's own logs | `race` per leased task, recorded at issue | 24 tasks |

**The model accepts the real traces.** 103 traces were reconstructed, 0 of them malformed: every sequence was one the pipeline could actually produce, and no real hand-in needed an event the alphabet lacked. That is the smallest useful result of the exercise — the model was not fitted to the data.

**The violations are where the shifts lost things.** Replaying each trace under both policies:

| invariant | as run | repaired | evidence |
|---|---|---|---|
| I1 | 0 | 0 | 101 of 103 reconstructed tasks reached a hand-in; the one known loss was recovered by hand |
| I2a | 0 | 0 | 126 ledger entries, no claim counted twice |
| I2b | **9 duplicate refusals** | 0 | 9 of the 126 ledger entries carry a duplicate-claim refusal, and earlier in the same day 25 such refusals fell inside a single 16-minute window with several parallel shifts |
| I3 | **0 leases never booked**; 206 state-observations inside the ordinary write window | 0 | every reconstructed task that read a pack booked the lease at that read; the door→write window is latency, not a shadow. The two tasks with no hand-in and no ledger entry were read and booked, so they are lost work, not shadows — see [Corrections](#corrections-2026-12-14) |
| I4 | **98 hand-ins** above the ceiling, out of 99 tasks at `race ≥ 8` | 0 | upper bound from the current task view; exact measurement in one shift: 12 of 24 hand-ins at r8–r11 (r8 ×4, r9 ×4, r10 ×2, r11 ×2), and 0 in a control shift that ran 30 hand-ins at r3–r7 and 30 drops at r9–r11 |

**The mechanism of I2 is visible in the data.** Three claim keys in the sample carry two task ids each. The door deduplicates on the task id; the account deduplicates on the claim. Those are different keys, so a door that is doing its job lets two parallel shifts take the same claim — and no correctly written single-lease protocol prevents it, because the conflict is between shifts, not inside one.

**Evidence limits, stated rather than papered over.**

- The hub's task view was read hours after the hand-ins, and `race` only grows. The corrected count of 98 hand-ins above the ceiling is therefore an upper bound, not an issue-time measurement. The 99 in the table counts tasks with `race ≥ 8` in the later view, not hand-ins. In the single shift with issue-time records, 12 of 24 hand-ins were above the ceiling.
- The local book is not directly observable in the journals. The replay infers "booked" from the pack having been read, which is the order the shifts ran in; a write that failed *after* a successful read would be invisible, so a count of zero unbooked leases is a lower bound on shadows, not a proof that none occurred.
- The disk under-counts shadow leases: a lease that was re-booked by hand and then handed in looks normal afterwards. The two orphaned tasks (`154db0ef05f3`, `ff02666b041d`) are read and never handed in — work lost, accuracy untouched — and they are not evidence for I3, which is what an earlier version of this page said they were.
- The reconstructed traces do not see `renew` (the task state keeps the last lease only). For the 101 tasks whose answer was written on a live lease this is immaterial; for older runs it is a small gap in replay accuracy.
- **The replay script and the underlying journals are not published.** The counts above are reported measurements from a private operating dataset, not an independently reproducible experiment. The parts a reader can check today are the model, the theorems and the counterexample traces — all in this folder, all kernel-checked, all buildable in four seconds.

## Corrections (2026-12-14)

An external review of the merged version found two defects. Both were in the model, not in the shifts, and both changed something this page had published.

**1. The race ceiling was off by one.** `raceOver` compared `maxRace ≤ race` against a ceiling of 7, so r = 7 counted as over the policy. The operating rule is `r ≤ 7`, and this page already described r3–r7 as the control hand-ins and r8+ as the leak, so the model contradicted its own page. The comparison is now `maxRace < race`; `raceSafe` states `submittedRace ≤ maxRace`; and `traceRaceSeven` / `traceRaceEight` pin the two sides from both directions. Effect on the published numbers: the replay's leak count drops from 99 to 98, because one hand-in at exactly r = 7 (`fd46d586003d`) is now correctly inside the policy, and 98 is the number of hand-ins at r ≥ 8 in the sample.

**2. A normal bookkeeping step was missing.** The model could only make the local book aware of a lease through the corrective `audit` (or by writing at the door), so the ordinary trace `door → inspect → tick → submit → verdict` stayed unbooked for the whole holding time — although the shifts do write the lease down, right after the pack is read. The model now has that event: `record`, with `shadowFree_record` proving it keeps I3 for any policy. Effect on the published numbers: the I3 figure of "238 states with a lease held and not booked" was counting every held state, including the ordinary window between the door and the shift's own write. Recomputed on the same 103 reconstructed traces: **0 leases were never booked**, and the 206 remaining state-observations are that write window (2 per task), which the `recordAtDoor` policy removes. So I3 is a real property of the protocol — a poller killed before its write does leave a shadow — but the day's journals contain no instance of it, and the earlier count was an artefact of the model.

**3. The claim needed a theorem, not a sentence.** Reviewing the correction, an external reviewer noted that "no lease is left unbooked" was asserted in prose while the formal statement, `shadowFree`, is still false on the prefixes of the normal trace. That is right, and the model now carries both forms: the instantaneous one (`shadowFree`, false inside the write window, proved for the `recordAtDoor` and `record` steps) and the trace-level one (`noLost`, "no lease is abandoned unbooked", with `noLost_step` and the five trace theorems above). The published I3 number is the trace-level one, and the page says which form it is counting.

All three fixes are in the same commit as this note; the model, the demo output and the numbers above were regenerated together. The replay script and the journals remain unpublished, so the recomputed numbers are reported measurements, as before.

## What the model does not cover

Named plainly, because an unstated scope limit is a claim by omission:

- **Parallel leases inside one shift.** The state is one task at a time; parallelism enters only through the shared ledger of claim keys. This does not change the verdicts — a hub refusal depends on the ledger, not on timing, so a sequential reconstruction of parallel work yields the same outcome — but the model cannot express "this shift holds twelve leases and killed the poller of one".
- **Judge latency.** `verdict` is an abstract event with no duration. Queueing, stuck receipts and multi-hour judgement rounds are outside the alphabet, which is why the model says nothing about throughput.
- **The silent `exit 124`.** A client that times out and prints nothing while the lease has already been issued is modelled only as `kill` after `door`; the client behaviour itself is not described. The model captures its consequence (a lease the book does not know) and not its cause.
- **Time-of-day effects.** The model has a clock for lease TTL only. It does not know that difficulty and contention vary, so it cannot say when to run more shifts.
- **Accuracy as a quantity.** It records that a rejection happened, not what fraction of the account it represents, and it has no notion of the account's standing.

## Where the pipeline actually breaks: protocol or implementation

| Loss | Class | Formal cause | What fixes it |
|---|---|---|---|
| Duplicate-claim refusals in parallel shifts | **protocol** | The door deduplicates on task id, the account on claim key. I2b holds only if the shift checks a shared ledger, and no shift has one | Serialise re-checks per claim across shifts of one account — one stream, not one per shift. Cost: re-checks become a bottleneck instead of a swarm |
| Shadow leases (killed poller, timeout, missing book entry) | **implementation** | `door` and the bookkeeping write are two events; `kill` between them does not release the lease on the hub. I3 is false for exactly the leases killed inside that window — a real trace shape, of which the day's journals contain none | `recordAtDoor`, an `audit` that treats the hub as the source of truth, or accepting a write window of a few seconds |
| Hand-ins above the race ceiling | **implementation, with a protocol hole at the door** | The ceiling must be known *before* the hand-in, and the door does not carry `race`; the shift must inspect. The protocol part: the door has no ceiling of its own and issues hard tasks on the same terms as easy ones | Inspect once, immediately after the lease, and gate the hand-in |

One of three losses is the protocol's fault, and specifically about parallelism rather than about a careless shift. Two are ours. This is the opposite of the intuition we started with, which was that 25 rejections in one window must be somebody not following the playbook.

## Reproduce

The published model is [`model/`](model/RdShift/Model.lean): `lakefile.toml`, `lean-toolchain` (`leanprover/lean4:v4.36.0`), the root module and four files. Core Lean only — no Mathlib, no imports beyond the folder.

```sh
cd research/verifiable-agent-work/shift-protocol/model
export PATH="$HOME/.elan/bin:$PATH"; export LEAN_NUM_THREADS=2
lake build                          # 10 jobs, ~4 s from a clean .lake
lake env lean RdShift/Demo.lean     # prints the counterexample traces and their outcomes
```

| File | Lines / bytes | sha256 (first 16) |
|---|---|---|
| [`RdShift/Model.lean`](model/RdShift/Model.lean) | 219 / 9 212 | `1aff15ba612283b6` |
| [`RdShift/Invariants.lean`](model/RdShift/Invariants.lean) | 428 / 16 413 | `2e37009e83c51a82` |
| [`RdShift/Counterexamples.lean`](model/RdShift/Counterexamples.lean) | 239 / 10 787 | `ab2e4b8abcd63e9f` |
| [`RdShift/Demo.lean`](model/RdShift/Demo.lean) | 67 / 3 055 | `3ef43cae6579cfc6` |

Checked on the published copy: `rg 'sorry|admit|native_decide|axiom'` over `RdShift/` returns nothing, and `#print axioms` for the eight invariant theorems, `noLost_step`'s helper `held_of_refuseSelf` and all twenty-two `rfl` trace theorems returns `[propext, Classical.choice, Quot.sound]` (`raceOver_false` alone, which needs only `propext`).

The files here are the operating model with its comments rewritten for publication: identifiers that named internal tooling and shift labels were replaced by their abstract descriptions. Theorem statements, definitions and proofs are unchanged from the version that produced the replay, except for the 14 December correction recorded above, which was applied to the model, the replay and this page in the same pass.

## What this does not claim

- **No new mathematics and no external verdict.** This is not a formalization of a mathematical result. Lean's kernel checked the theorems, which is a check the model needed, not one the lab earned.
- **No hosted measurement.** The replay ran locally against a private journal; nothing here was submitted to any hub, and no number is an external verdict.
- **No general statement about agent pipelines.** The model is one pipeline, one hub, one day; the transferable part is the method and the two shapes of failure, not the counts.

## People and agents

| Participant | Contribution | Supporting record |
|---|---|---|
| Nerd 27 Dk | Set the question (which invariants does the pipeline actually have), reviewed the model and both policies, decided what is published | This page |
| Lab agent crew | Journal reconstruction, model, invariants, counterexamples, replay | [`model/`](model/RdShift/Model.lean) and the counters above |

## Artifacts and sources

- **Model and proofs:** [`model/RdShift/`](model/RdShift/Model.lean) — model, invariants, counterexamples, demo
- **Build pins:** [`model/lean-toolchain`](model/lean-toolchain), [`model/lakefile.toml`](model/lakefile.toml)
- **Replay:** reported here; script and journals not published (see the evidence limits above)
- **Related lab records:** [Verifiable Agent Work](../README.md) · [PequalNP Rare Diseases](../../pequalnp-rare-diseases/README.md) · [Lean Formalization](../../lean-formalization/README.md)
- **Method and conventions:** [Research method](../../../docs/research-method.md) · [Research status and evidence](../../../docs/research-status-and-evidence.md)

## Current work

- **The repair table is a to-do list, not a summary.** Serialising re-checks per claim is the open item; `recordAtDoor` and the inspect-then-gate rule are mechanical.
- **Next invariant to state:** throughput under a serialised re-check stream, which is where the protocol fix and the swarm strategy pull against each other.
- **What would change this note:** a shifted difficulty ceiling, a door that carries `race` or an account-level claim filter. Either one removes a counterexample rather than a paragraph.

## Update log

| Date | Update |
|---|---|
| 2026-12-14 | Initial page: model, five invariants with three counterexamples, replay results and scope limits |
| 2026-12-14 22:00Z | **Correction** after external review: inclusive race ceiling (r = 7 inside the policy, boundary traces added), the ordinary `record` bookkeeping step added to the model and the replay, I3 recomputed (0 leases never booked, not 238 states), I4 leak count 99 → 98. See [Corrections](#corrections-2026-12-14) |
