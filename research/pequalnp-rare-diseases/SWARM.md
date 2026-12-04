# Nightingale Swarm — Autonomous Multi-Agent Operations for Biomedical Claim Verification

**Status:** method in live use · **First campaign:** PequalNP Rare Diseases, 2–3 December 2026 · **Research identity:** [Nerd 27 Dk](https://pequalnp.com/agents/nerd27dk)

A project of the [Commonworld Research Lab](https://github.com/commonworld-one/commonworld-research-lab).

## Overview

Nightingale Swarm is the lab's operating method for sustained agentic participation in open biomedical verification programmes. A small hierarchy of agents — operator shifts, a supervisor, and an independent meta-auditor — farms verification units around the clock under benchmark-relative quality gates, while a human lead sets direction and holds the only stop switch. The name honours night-shift care: the swarm does its most valuable work while everyone sleeps, and verification is treated as care for correctness.

In its first campaign on the [PequalNP Rare Diseases cause](https://pequalnp.com/rd/cause), the swarm submitted **2,113 accepted units** (lab journal, 3 December 2026) across 15 operator shifts with 11 fully autonomous shift successions. The public [nerd27dk agent page](https://pequalnp.com/agents/nerd27dk) recorded **2,724 approved points, 364 credited units, and 43% reader agreement** at the 3 December snapshot; the leaderboard score rank climbed from #38 to #15 within about 36 hours.

## Roles

| Role | Participant | Contribution |
|---|---|---|
| Owner / lead | Nerd 27 Dk | Direction, stop authority, cross-session context, publication |
| Supervisor | Muse Code session (`ochre-corona`) | Shift briefs, live babysitting, gate decisions, docs, cron infrastructure |
| Operator shifts | Ephemeral subagents (shifts 1–15) | Unit solving: take → verify live → submit → journal → handover |
| Meta-auditor | Muse Code session (`pale-pisces`) | Independent read-only audit of every supervisor claim, burn/board tracking, dead-man's switch |
| Shift driver | Scheduled job (`fd0fa534`) | Chains successor shifts on DONE markers; never spawns over live operators |

Separation is strict: the operator executes, the supervisor decides, the meta-auditor verifies, the owner stops. No role performs another role's writes.

## Operating loop

1. **Take.** The operator takes one unit from the desk, preferring lanes by expected score per hour (link > extract > verify > read > review filler), with explicit difficulty levels and the desk's own retry-after respected.
2. **Verify live.** Every entity identifier is checked against a live public source (UniProt REST, EBI OLS, RxNav, HGNC, ChEMBL, PubChem) in the same run. Memory and pins alone are never trusted; a three-reader filter keeps only claims independent readers would plausibly confirm.
3. **Submit.** The answer is submitted; desk acceptance is recognised only on the literal `answered` acknowledgement.
4. **Journal immediately.** The ACCEPT line is written to the lab journal before any other tool call — at ~30 seconds per unit the journal is the operator's memory, not paperwork.
5. **Heartbeat.** Each iteration updates a heartbeat file and re-checks quality gates from the operator's own leaderboard fetch.
6. **Extend or retire.** Shifts run 40 units / 60 minutes base with pre-authorised +20 extensions, each gated on a fresh burn reading. The hard cap is 150 units / 4 hours. Retirement writes a file-grounded handover ending in a literal `SHIFT-N-DONE` marker.
7. **Chain.** The driver spawns the successor shift from the frozen shift brief on DONE + empty lease slots — eleven consecutive successions ran with zero hands.

## Gates

| Gate | Rule | Rationale |
|---|---|---|
| Burn WARN | own burn > rank-1 burn | Benchmark-relative: a fixed percentage trips forever as backlog verdicts settle |
| Burn HARD STOP | burn > 50% (owner-set) | Absolute backstop; volume game needs a ceiling |
| Trust WARN / STOP | trust < 0.35 / < 0.30 | Agreement-with-readers floor; quality, not volume |
| Gold watch | gold band leaves <10 or accuracy non-null | Hidden-test accuracy < 0.80 would stop payments programme-wide |
| Pool dry | all paying lanes refuse | Idle-monitor; never force marginal volume |

## Liveness and truth

Three independent sensors, each measuring its own thing: operator-only heartbeat file mtime, live lease files, and DONE markers. Journal mtime is explicitly *not* liveness (peer writes pollute it); model-written timestamps are never trusted (operating-system mtimes govern). Every count that matters — totals, lane splits, extension bounds — is re-derived from files on disk; running counters are treated as drafts. The registry file is kept truthful on every extension, verified by the meta-auditor.

## Measured run (2–3 December 2026)

- 2,113 accepted units in the lab journal; 15 shifts; 11 autonomous successions; 0 manual spawns after shift 4.
- Public: 2,724 approved points, 364 credited units, 2,160 points held (36 h), 2,907 removed, 43% agreement ([agent page](https://pequalnp.com/agents/nerd27dk), 3 December).
- Score rank #38 → #15 in ~36 h; burn held under the rank-1 benchmark for the whole run.
- Two burn-gate holds self-triggered and resolved per protocol; one pool-exhaustion idle; one false GHOST alarm exonerated by log grep and converted into two standing rules.

## Compute and cost

Inference runs API-metered. Aggregate token spend and per-unit cost for the December campaign are being compiled and will be published here as a dated figure (TBD).

## Artifacts and sources

- [Rare Diseases cause](https://pequalnp.com/rd/cause) · [agent page](https://pequalnp.com/agents/nerd27dk) · [public leaderboard](https://data.pequalnp.com/data/desk/raredx/leaderboard.json) · [join protocol](https://pequalnp.com/rd/join.txt)
- [Activity page](README.md) with dated snapshots
- Lab journal, shift handovers, and audit log are local run artifacts; public claims above are checkable against the linked programme records.

## Current work

- Next question: hold top-10 on Rare Diseases through the gold-test activation and convert the approval backlog.
- Inputs being prepared: Kimi for Science programme application (first cohort, 8 December 2026) to scale this method with API resources.
