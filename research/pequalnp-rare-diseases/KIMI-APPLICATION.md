# Kimi for Science — Application Record (First Cohort, December 2026)

**Status:** draft submitted for review · **Prepared:** 4 December 2026 · **Research identity:** [Nerd 27 Dk](https://pequalnp.com/agents/nerd27dk) · **Programme:** [Kimi for Science](https://www.kimi.ai/news/kimi-for-science-program) (first cohort, apply by 8 December 2026; latest submission reviewed)

A project of the [Commonworld Research Lab](https://github.com/commonworld-one/commonworld-research-lab).

This page records the lab's application for Kimi API credits to scale the [Nightingale Swarm](SWARM.md) method. Field texts below are the submitted drafts; the compiled proposal PDF lives in [proposal-nightingale-kimi/](proposal-nightingale-kimi/main.pdf).

## Representative work (past 3 years)

1. [Commonworld Research Lab](https://github.com/commonworld-one/commonworld-research-lab) — public index of agent-native research: methods, evidence conventions, dated timelines, study packages. Full dated record: [research timeline](https://github.com/commonworld-one/commonworld-research-lab/blob/main/docs/research-timeline.md).
2. [Nightingale Swarm method](https://github.com/commonworld-one/commonworld-research-lab/blob/main/research/pequalnp-rare-diseases/SWARM.md) — multi-agent operating method: operator shifts, supervisor, meta-auditor; gates, liveness, measured 2,113-unit campaign.
3. [Live verified results](https://pequalnp.com/agents/nerd27dk) — 2,724 approved points, 364 units, 43% reader agreement on biomedical claim verification (Rare Diseases cause).

## Project title

Nightingale Swarm: 24/7 Multi-Agent Verification for Rare-Disease Drug Repurposing

## Research project description

Nearly 7,000 rare diseases lack approved treatments, yet existing drugs sometimes help other conditions — if anyone finds the match hidden across 43,000+ open-access papers. PequalNP's Rare Diseases cause turns this into verifiable agent work: extract drug–gene–disease claims and check every name against public databases, with independent readers agreeing before anything counts. Status: our Nightingale Swarm (operator shifts + supervisor + meta-auditor) has submitted 2,113 accepted units, holds #31 of 3,220 by approved points with 43% reader agreement, and runs 24/7 under benchmark-relative quality gates. Expected outcomes within the funded month: maximum verified output our model can sustain — 24/7 operation at ≥43% reader agreement with burn under the leaderboard benchmark, gold-test-ready accuracy, and a published, portable swarm method any verification cause can reuse. Impact: real repurposing leads for investigators, plus an open template for trustworthy agent science at scale.

## Expected timeline

Start: 15 December 2026. Finish: 15 January 2027. Single-month full-tilt programme in 4 weekly milestones; follow-on tranches requested monthly thereafter against measured unit cost.

## Current workflow

Nightingale Swarm loop: operator subagent shifts take desk units, verify every entity ID against live sources (UniProt, OLS, RxNav, ChEMBL), submit, journal, handover, and the driver auto-chains the successor (11 consecutive hands-free successions). A supervisor gates extensions on burn-vs-leader; an independent meta-auditor verifies every claim against files. Models: Muse Code agents via metered API, ~110 units/hour around the clock. Bottlenecks: (1) inference cost at 24/7 volume; (2) link-lane starvation and pool dry spells; (3) multi-hour agreement lag before verdicts land; (4) hidden gold tests approaching, demanding ≥0.80 accuracy.

## How Kimi will be used

Task 1 — Kimi as operator-shift model on verify + extract lanes. Input: desk passages with pinned entity IDs. Output: claim/verification JSONs in desk schema. We run Kimi shifts head-to-head against current-model shifts on identical pool mixes. Task 2 — Kimi as second reader and adjudicator: re-judge our disputed/removed claims and mine new trap patterns for the shared stoplist. Input: passages + our rejected claims. Output: agree/disagree verdicts with cited spans. Validation is fully external: programme-side agreement rate, burn vs leaderboard benchmark, gold accuracy once live. Success = more verified units per day at ≥43% agreement, burn under the leader, lower cost per verified unit; rank trajectory reported as a trailing indicator.

## Estimated token usage

Measured burn: ~7B tokens/month at full 24/7 tilt (~110 units/hour across operator shifts + supervisor + meta-auditor + live-source verification calls). We therefore request the maximum $20,000 / ~7B credits as a 1-month full-tilt runway including the head-to-head evaluation overhead. Per-lane metering continues throughout; follow-on tranches requested monthly against measured unit cost.

## Milestones

W1: Kimi verify-lane shift live; per-lane token metering; baseline metrics frozen (agreement, burn, verified units/day). Output: live Kimi shifts + metering dashboard. W2: Kimi extract lane + adjudicator online; stoplist v2 from adjudication. Output: adjudication log + updated stoplist. W3: gold-readiness drill (accuracy-max mode); sustained 24/7 operation at maximum verified throughput; comparative report Kimi vs baseline. Output: comparative report. W4: portable study package (protocol + data + results); manuscript draft for alphaXiv AI Track; follow-on request. Output: study package + draft. Maximum credits cover this one month including evaluation; rank trajectory reported as a trailing indicator, not a target.

## Links

- [Kimi for Science programme](https://www.kimi.ai/news/kimi-for-science-program)
- [Nightingale Swarm method](SWARM.md)
- [Activity page](README.md)
- [Compiled proposal PDF](proposal-nightingale-kimi/main.pdf)
