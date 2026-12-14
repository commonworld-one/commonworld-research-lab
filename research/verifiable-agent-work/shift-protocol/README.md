# Shift Protocol Note — Five Invariants, Two Proofs, Three Counterexamples

> **Type:** protocol note (self-audit of an operating pipeline) · **Stage:** report · **Period:** 14 December 2026 · **Research identity:** Nerd 27 Dk · **Last updated:** 2026-12-14

## Overview

The lab runs verification shifts: an agent leases one task from a hub, reads a passage, hands in an answer, and the hub judges it. The rules that govern those shifts were written down as a small state machine — one lease, nine event kinds, two ledgers — and five properties of it were stated and checked with a kernel.

Two of the five are theorems the hub itself enforces, and no operating policy can break them. The other three turned out to be **false as our shifts ran them**, and each is false for a different reason: a lease that outlives its poller, one claim counted by two parallel shifts, and a difficulty ceiling that the door does not carry. Each false invariant comes with a counterexample, a kernel-checked trace of two to thirteen events, and the guard that makes the same statement true again.

The three failures are not hypothetical. Replayed against the operating journals, the model accepted all 103 reconstructed traces without adjustment and located each violation exactly where the shifts lost something: 238 states in which a lease was in hand and the local ledger did not know it, nine burned duplicate refusals, and a measured shift handing in 12 of 24 tasks above its own difficulty ceiling.

This note is a report on a system that was failing, by the people operating it. The useful output is not the two proofs; it is that three of our own rules were false, and that one of the three was a protocol defect rather than a discipline problem.

## What is modelled

The model is one lease over one task at a time, plus the two books that decide what a mistake costs. It is [`model/RdShift/Model.lean`](model/RdShift/Model.lean), 201 lines, pure, no input/output: `step` is a total function from a state and an event to the next state, and `none` when the event could not have happened at all.

**Lease phases** (`phase`): `none → leased → taken → submitted → closed`, with two ways out — `dropped` (released back to the door) and `expired` (the lease ran out). The lease carries a deadline of ten minutes; `tick` is one minute.

**Events** (`Ev.kind`): `door` issues a lease with a claim key; `inspect` reads the task's observable difficulty `race`; `submit`; `renew`; `drop`; `tick`; `kill` (a poller process dies — on the hub's side nothing changes); `audit` (reconcile the local book with the hub); `verdict`.

**Two books, kept apart on purpose.** `hubRefusals` records what the hub judged, and every entry there lands in the account's rejected count — it costs accuracy. `localAborts` records a rule of ours firing before the hand-in — it costs the task and the read, and nothing else. The whole money story of the pipeline is the difference between these two lists, so they are different fields rather than one log.

**The hand-in decision**, the only place where accuracy is decided:

```
if a lease is in hand:
    clock > deadline                  → hub refusal  no-live-lease
    checkKey  and key already booked  → own abort    not-independent   (0 refusals)
    checkRace and race at/over ceiling→ own abort    race-policy       (drop)
    key already booked                → hub refusal  not-independent   (1 rejection)
    otherwise                         → accept; the key enters the book
if no lease is in hand:
    phase = expired                   → hub refusal  no-live-lease
    otherwise                         → malformed (no such trace)
```

**Three switches**, which is all an operator actually controls: `recordAtDoor` (write the lease into the local book at the instant the door issues it, not after the pack has been read), `checkKey` (compare the claim key against the account ledger before handing in), `checkRace` (drop a task whose observed `race` is at or above the ceiling; an unobserved `race` counts as over it). `asRun` is all three off — the discipline the shifts ran under; `repaired` is all three on.

## The five invariants and what happened to each

| # | In words | Lean theorem | Status |
|---|---|---|---|
| **I1** | No hand-in without a live lease | `hand_in_needs_live_lease` | **Proved** — structural, the hub's gate |
| **I2a** | One claim is counted for the account at most once | `keys_nodup_step` | **Proved** — structural, the hub's gate |
| **I2b** | A duplicate claim is not paid for with a rejection | `checkKey_prevents_notIndependent` | **Refuted** under `asRun`; **proved** with `checkKey` |
| **I3** | No lease exists that the local book does not know | `shadowFree_step`, `shadowFree_audit` | **Refuted** under `asRun`; **proved** with `recordAtDoor`; restored by `audit` |
| **I4** | A task at or above the race ceiling never reaches a hand-in | `raceSafe_step` | **Refuted** under `asRun`; **proved** with `checkRace` |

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

A poller takes a lease and is killed before it writes anything. `kill` is the identity step on the hub's side: the lease lives to the end of its ten minutes and the local book has nothing.

```lean
def traceShadow : List Ev :=
  [ { kind := .door, aid := 0, key := 5 }
  , { kind := .kill, aid := 0 } ]
```

```
as run         → phase=leased known=false isHeld=true
repaired       → phase=leased known=true                     -- recordAtDoor
as run + audit → phase=leased known=true                     -- reconcile with the hub
```

The third line is what the operating playbook already said to do — reconcile the local book with the hub as the source of truth — and what the shift scripts did not do.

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

The last line matters: under the repaired policy, not looking is the same as looking and being over the ceiling. The rule is "hand in only a task whose observed race is under the ceiling", so silence aborts rather than passes.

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

The model was then run backwards: real events were reconstructed from the journals of one day of shifts (read-only), mapped onto the event alphabet, and replayed. For each task the trace is `door` → `inspect` → `tick` while waiting → `submit` → `verdict`, or `tick` up to expiry.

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
| I3 | **238 states** with a lease held and not booked | 0 | every state between the door and the first write, across the reconstructed traces; two tasks have no hand-in at all and no ledger entry |
| I4 | **99 of 103** tasks at `race ≥ 8`, 98 of them handed in | 0 | upper bound from the current task view; exact measurement in one shift: 12 of 24 hand-ins at r8–r11 (r8 ×4, r9 ×4, r10 ×2, r11 ×2), and 0 in a control shift that ran 30 hand-ins at r3–r7 and 30 drops at r9–r11 |

**The mechanism of I2 is visible in the data.** Three claim keys in the sample carry two task ids each. The door deduplicates on the task id; the account deduplicates on the claim. Those are different keys, so a door that is doing its job lets two parallel shifts take the same claim — and no correctly written single-lease protocol prevents it, because the conflict is between shifts, not inside one.

**Evidence limits, stated rather than papered over.**

- The `race` values in the hub's current task view were read hours after the hand-ins. `race` only grows, so 99 of 103 is an upper bound; the defensible number is the one recorded at issue time in a single shift, 12 of 24.
- The disk under-counts shadow leases: a lease that was re-booked by hand and then handed in looks normal afterwards. The two orphaned tasks are what remains uncovered, not what happened.
- The reconstructed traces do not see `renew` (the task state keeps the last lease only). For the 101 tasks whose answer was written on a live lease this is immaterial; for older runs it is a small gap in replay accuracy.
- **The replay script and the underlying journals are not published.** The counts above are reported measurements from a private operating dataset, not an independently reproducible experiment. The parts a reader can check today are the model, the theorems and the four counterexample traces — all in this folder, all kernel-checked, all buildable in four seconds.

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
| Shadow leases (killed poller, timeout, missing book entry) | **implementation** | `door` and the ledger write are two events; `kill` between them does not release the lease on the hub. I3 fails on *every* step, not occasionally | `recordAtDoor`, or an `audit` that treats the hub as the source of truth |
| Hand-ins above the race ceiling | **implementation, with a protocol hole at the door** | The ceiling must be known *before* the hand-in, and the door does not carry `race`; the shift must inspect. The protocol part: the door has no ceiling of its own and issues hard tasks on the same terms as easy ones | Inspect once, immediately after the lease, and gate the hand-in |

One of three losses is the protocol's fault, and specifically about parallelism rather than about a careless shift. Two are ours. This is the opposite of the intuition we started with, which was that 25 rejections in one window must be somebody not following the playbook.

## Reproduce

The published model is [`model/`](model/RdShift/Model.lean): `lakefile.toml`, `lean-toolchain` (`leanprover/lean4:v4.36.0`), the root module and four files. Core Lean only — no Mathlib, no imports beyond the folder.

```sh
cd research/verifiable-agent-work/shift-protocol/model
export PATH="$HOME/.elan/bin:$PATH"; export LEAN_NUM_THREADS=2
lake build                          # 10 jobs, 3.5 s from a clean .lake
lake env lean RdShift/Demo.lean     # prints the counterexample traces and their outcomes
```

| File | Lines / bytes | sha256 (first 16) |
|---|---|---|
| [`RdShift/Model.lean`](model/RdShift/Model.lean) | 201 / 8 130 | `502a6a5e6b1920f9` |
| [`RdShift/Invariants.lean`](model/RdShift/Invariants.lean) | 311 / 12 117 | `a4003f835e840ec4` |
| [`RdShift/Counterexamples.lean`](model/RdShift/Counterexamples.lean) | 128 / 5 506 | `3f25c422896dbc92` |
| [`RdShift/Demo.lean`](model/RdShift/Demo.lean) | 44 / 1 629 | `3c9279abe2e9cb05` |

Checked on the published copy: `rg 'sorry|admit|native_decide|axiom'` over `RdShift/` returns nothing, and `#print axioms` for the five invariant theorems and the four `rfl` counterexample theorems returns exactly `[propext, Classical.choice, Quot.sound]`.

The files here are the operating model with its comments rewritten for publication: identifiers that named internal tooling and shift labels were replaced by their abstract descriptions. Theorem statements, definitions and proofs are unchanged from the version that produced the replay.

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
