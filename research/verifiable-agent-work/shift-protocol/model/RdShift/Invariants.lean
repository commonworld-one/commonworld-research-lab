/-
  RdShift/Invariants.lean — the four properties we actually care about, and the
  protocol switches each of them depends on.

  I1  no hand-in without a live lease            (structural: the hub's gate)
  I2  one counted hand-in per claim, per account  (structural: the hub's gate)
      and, separately: no rejection burned for it (policy: `checkKey`)
  I3  no lease the local book never learns        (policy: `recordAtDoor`,
      or the ordinary `record` after the pack read)
  I4  no hand-in of a task whose race is above
      the ceiling                                 (policy: `checkRace`)

  Each theorem is stated as "the invariant survives one step", so it holds for
  every reachable state by induction on the trace, starting from `St.init`,
  where all four are vacuous.
-/
import RdShift.Model

namespace Rd

set_option linter.deprecated false

/-! ### What an accepted hand-in implies -/

/-- If the agent's own verdict is `accept`, then a live lease is in hand, the
    account does not already count this claim, and (with the switches on) the
    agent has seen a race that is not above the ceiling. -/
theorem accept_facts (p : Policy) (σ : St) (h : submitVerdict p σ = .accept) :
    isHeld σ = true ∧ ¬ (σ.clock > σ.deadline) ∧
    ¬ (p.checkKey = true ∧ σ.key ∈ σ.keys) ∧
    ¬ (p.checkRace = true ∧ raceOver p σ = true) ∧ σ.key ∉ σ.keys := by
  unfold submitVerdict at h
  by_cases h1 : isHeld σ = true
  · rw [if_pos h1] at h
    by_cases h2 : σ.clock > σ.deadline
    · rw [if_pos h2] at h; exact absurd h (by simp)
    · rw [if_neg h2] at h
      by_cases h3 : (p.checkKey && decide (σ.key ∈ σ.keys)) = true
      · rw [if_pos h3] at h; exact absurd h (by simp)
      · rw [if_neg h3] at h
        by_cases h4 : (p.checkRace && raceOver p σ) = true
        · rw [if_pos h4] at h; exact absurd h (by simp)
        · rw [if_neg h4] at h
          by_cases h5 : decide (σ.key ∈ σ.keys) = true
          · rw [if_pos h5] at h; exact absurd h (by simp)
          · rw [if_neg h5] at h
            exact ⟨h1, h2, by simp_all, by simp_all, by simp_all⟩
  · rw [if_neg h1] at h; split at h <;> simp at h

theorem raceOver_false (p : Policy) (σ : St) (h : raceOver p σ = false) :
    ∃ r, σ.race = some r ∧ r ≤ p.maxRace := by
  cases hr : σ.race with
  | none => simp [raceOver, hr] at h
  | some r =>
      simp only [raceOver, hr] at h
      exact ⟨r, rfl, Nat.le_of_not_lt (of_decide_eq_false h)⟩

/-! ### I1 — no hand-in without a live lease

The gate lives in the hub, so no policy switch can weaken it: an accepted
hand-in always had a live lease at the moment of the hand-in.  What we lose on
this invariant is not accuracy, it is work: a `no-live-lease` refusal costs the
task and the read.  See `Counterexamples.lean` for a measured trace. -/

theorem held_false_of_submitted (σ : St) (h : σ.phase = .submitted) : isHeld σ = false := by
  simp [isHeld, h]

theorem verdict_malformed_of_submitted (p : Policy) (σ : St) (h : σ.phase = .submitted) :
    submitVerdict p σ = .malformed := by
  unfold submitVerdict
  rw [held_false_of_submitted σ h]
  simp [h]

theorem hand_in_needs_live_lease (p : Policy) (σ σ' : St) (a : Aid) (r : Option Nat)
    (key : ClaimKey)
    (hs : step p σ { kind := .submit, aid := a, race := r, key := key } = some σ')
    (hacc : σ'.phase = .submitted) : liveLease σ := by
  simp only [step] at hs
  cases hv : submitVerdict p σ with
  | accept =>
      simp only [hv, Option.some.injEq] at hs
      subst σ'
      have hf := accept_facts p σ hv
      exact ⟨(isHeld_iff σ).mp hf.1, by omega⟩
  | refuseHub w =>
      simp only [hv, Option.some.injEq] at hs
      have hph : σ.phase = .submitted := by rw [← hs] at hacc; simpa using hacc
      rw [verdict_malformed_of_submitted p σ hph] at hv
      simp at hv
  | refuseSelf w =>
      simp only [hv, Option.some.injEq] at hs
      have hph : σ.phase = .submitted := by rw [← hs] at hacc; simpa using hacc
      rw [verdict_malformed_of_submitted p σ hph] at hv
      simp at hv
  | malformed => simp only [hv] at hs; simp at hs

/-! ### I2 — one counted hand-in per claim

Two halves, and they are not the same half.

`keys_nodup` is the money statement: the account never gets two counted hand-ins
on one claim.  It is structural — the hub refuses `not-independent`, so no
policy can break it.

`checkKey_prevents_notIndependent` is the waste statement: only with the
account-level key pre-check does the hub stop burning rejections.  Without it a
refusal lands in `hubRefusals`, which is what the account's accuracy counts. -/

theorem keys_nodup_step (p : Policy) {σ : St} (h : σ.keys.Nodup) (e : Ev) {σ' : St}
    (hs : step p σ e = some σ') : σ'.keys.Nodup := by
  obtain ⟨k, a, r, key⟩ := e
  cases k <;> simp only [step] at hs
  case submit =>
    cases hv : submitVerdict p σ with
    | accept =>
        simp only [hv, Option.some.injEq] at hs
        subst σ'
        exact List.nodup_cons.mpr ⟨(accept_facts p σ hv).2.2.2.2, h⟩
    | refuseHub w => simp only [hv] at hs; simp only [Option.some.injEq] at hs; subst σ'; exact h
    | refuseSelf w => simp only [hv] at hs; simp only [Option.some.injEq] at hs; subst σ'; exact h
    | malformed => simp only [hv] at hs; simp at hs
  all_goals
    (try (simp only [Option.some.injEq] at hs; subst σ'; exact h)
     try (split at hs <;> (try (simp only [Option.some.injEq] at hs; subst σ'; exact h)) <;> simp at hs))

theorem checkKey_refuses_hub_dup (p : Policy) (hp : p.checkKey = true) (σ : St) :
    submitVerdict p σ ≠ .refuseHub .notIndependent := by
  unfold submitVerdict
  by_cases h1 : isHeld σ = true
  · rw [if_pos h1]
    by_cases h2 : σ.clock > σ.deadline
    · rw [if_pos h2]; simp
    · rw [if_neg h2]
      by_cases h3 : (p.checkKey && decide (σ.key ∈ σ.keys)) = true
      · rw [if_pos h3]; simp
      · rw [if_neg h3]
        by_cases h4 : (p.checkRace && raceOver p σ) = true
        · rw [if_pos h4]; simp
        · rw [if_neg h4]
          by_cases h5 : decide (σ.key ∈ σ.keys) = true
          · rw [if_pos h5]; simp_all
          · rw [if_neg h5]; simp
  · rw [if_neg h1]
    by_cases h6 : σ.phase = .expired
    · rw [if_pos h6]; simp
    · rw [if_neg h6]; simp

theorem checkKey_prevents_notIndependent (p : Policy) (hp : p.checkKey = true)
    {σ : St} (e : Ev) {σ' : St} (hs : step p σ e = some σ')
    (h : .notIndependent ∈ σ'.hubRefusals) : .notIndependent ∈ σ.hubRefusals := by
  obtain ⟨k, a, r, key⟩ := e
  cases k <;> simp only [step] at hs
  case submit =>
    cases hv : submitVerdict p σ with
    | accept =>
        simp only [hv, Option.some.injEq] at hs; subst σ'; exact h
    | refuseHub w =>
        simp only [hv, Option.some.injEq] at hs; subst σ'
        have hw : w ≠ .notIndependent := by
          intro heq; exact checkKey_refuses_hub_dup p hp σ (by rw [hv, heq])
        simp only [List.mem_cons] at h ⊢
        exact h.elim (fun hw' => absurd hw'.symm hw) (fun hh => hh)
    | refuseSelf w => simp only [hv, Option.some.injEq] at hs; subst σ'; exact h
    | malformed => simp only [hv] at hs; simp at hs
  all_goals
    (try (simp only [Option.some.injEq] at hs; subst σ'; exact h)
     try (split at hs <;> (try (simp only [Option.some.injEq] at hs; subst σ'; exact h)) <;> simp at hs))

/-! ### I3 — no lease the local book never learns

`shadowFree` says: if a lease is in hand, the local book knows about it.  The
kill of a poller does not release the lease (`kill` is the identity step), so
the strong form of this invariant needs the book to be current at the instant
the door issues the lease — `recordAtDoor` — or a reconciliation with the hub
afterwards (`audit`).

The ordinary write is a third route: `record` is the bookkeeping step a shift
performs once the pack has been read, and it closes the window for any policy
(`shadowFree_record`).  So the operating trace `door → inspect → record → tick →
submit → verdict` is *not* a violation of I3; the shadow is the lease that is
never written down at all, i.e. a poller killed between the read and the write. -/

def shadowFree (σ : St) : Prop := isHeld σ = true → σ.known = true

theorem shadowFree_audit (σ σ' : St) (e : Ev) (p : Policy) (hk : e.kind = .audit)
    (hs : step p σ e = some σ') : shadowFree σ' := by
  obtain ⟨k, a, r, key⟩ := e
  obtain rfl : k = .audit := hk
  simp only [step, Option.some.injEq] at hs
  subst σ'
  intro hh
  simpa [isHeld] using hh

theorem shadowFree_record (p : Policy) (σ σ' : St) (e : Ev) (hk : e.kind = .record)
    (hs : step p σ e = some σ') : shadowFree σ' := by
  obtain ⟨k, a, r, key⟩ := e
  obtain rfl : k = .record := hk
  simp only [step] at hs
  split at hs
  · simp only [Option.some.injEq] at hs
    subst σ'
    intro _
    rfl
  · simp at hs

theorem shadowFree_step (p : Policy) (hp : p.recordAtDoor = true) {σ : St}
    (h : shadowFree σ) (e : Ev) {σ' : St} (hs : step p σ e = some σ') :
    shadowFree σ' := by
  intro hheld
  obtain ⟨k, a, r, key⟩ := e
  cases k <;> simp only [step] at hs
  case door =>
    split at hs
    · simp only [Option.some.injEq] at hs
      subst σ'
      simp [isHeld, hp]
    · simp at hs
  case inspect =>
    simp only [Option.some.injEq] at hs; subst σ'
    exact h (by simpa [isHeld] using hheld)
  case renew =>
    split at hs
    · simp only [Option.some.injEq] at hs; subst σ'
      exact h (by simpa [isHeld] using hheld)
    · simp at hs
  case drop =>
    split at hs
    · simp only [Option.some.injEq] at hs; subst σ'
      simp [isHeld] at hheld
    · simp at hs
  case tick =>
    split at hs
    · simp only [Option.some.injEq] at hs; subst σ'
      simp [isHeld] at hheld
    · simp only [Option.some.injEq] at hs; subst σ'
      exact h (by simpa [isHeld] using hheld)
  case kill =>
    simp only [Option.some.injEq] at hs; subst σ'
    exact h hheld
  case audit =>
    simp only [Option.some.injEq] at hs; subst σ'
    exact hheld
  case record =>
    split at hs
    · simp only [Option.some.injEq] at hs; subst σ'
      rfl
    · simp at hs
  case verdict =>
    split at hs
    · simp only [Option.some.injEq] at hs; subst σ'
      simp [isHeld] at hheld
    · simp at hs
  case submit =>
    cases hv : submitVerdict p σ with
    | accept =>
        simp only [hv, Option.some.injEq] at hs; subst σ'
        simp [isHeld] at hheld
    | refuseHub w =>
        simp only [hv, Option.some.injEq] at hs; subst σ'
        exact h (by simpa [isHeld] using hheld)
    | refuseSelf w =>
        simp only [hv, Option.some.injEq] at hs; subst σ'
        simp [isHeld] at hheld
    | malformed => simp only [hv] at hs; simp at hs

/-! ### I3, trace level — no lease is ever abandoned unbooked

`shadowFree` is the instantaneous form and it is false inside the write window of
any policy that books the lease after the pack read: between the door and the
`record`, the lease is held and the book has nothing.  What a shift is actually
judged on is the trace-level form: a lease that ends — dropped, expired or handed
in — was in the book.  `St.lost` is that history variable, set once when a
holding ends unbooked and never cleared.

So the two forms are one statement about the same window: `shadowFree` holds
after every write and fails before it, `noLost` says the window is always closed
before the lease ends, and a poller that dies inside the window is exactly what
makes `noLost` false. -/

def noLost (σ : St) : Prop := σ.lost = false

theorem held_of_refuseSelf (p : Policy) (σ : St) (w : Refusal)
    (h : submitVerdict p σ = .refuseSelf w) : isHeld σ = true := by
  unfold submitVerdict at h
  by_cases h1 : isHeld σ = true
  · exact h1
  · rw [if_neg h1] at h
    split at h <;> simp at h

theorem noLost_step (p : Policy) {σ : St} (hk : shadowFree σ) (hl : noLost σ)
    (e : Ev) {σ' : St} (hs : step p σ e = some σ') : noLost σ' := by
  have hl' : σ.lost = false := hl
  obtain ⟨k, a, r, key⟩ := e
  cases k <;> simp only [step] at hs
  case door =>
    split at hs
    · simp only [Option.some.injEq] at hs; subst σ'
      simpa [noLost] using hl
    · simp at hs
  case inspect =>
    simp only [Option.some.injEq] at hs; subst σ'
    simpa [noLost] using hl
  case record =>
    split at hs
    · simp only [Option.some.injEq] at hs; subst σ'
      simpa [noLost] using hl
    · simp at hs
  case renew =>
    split at hs
    · simp only [Option.some.injEq] at hs; subst σ'
      simpa [noLost] using hl
    · simp at hs
  case drop =>
    split at hs
    · rename_i hheld
      simp only [Option.some.injEq] at hs; subst σ'
      simp [noLost, hl', hk hheld]
    · simp at hs
  case tick =>
    split at hs
    · rename_i hheld
      simp only [Bool.and_eq_true] at hheld
      simp only [Option.some.injEq] at hs; subst σ'
      simp [noLost, hl', hk hheld.1]
    · simp only [Option.some.injEq] at hs; subst σ'
      simpa [noLost] using hl
  case kill =>
    simp only [Option.some.injEq] at hs; subst σ'
    simpa [noLost] using hl
  case audit =>
    simp only [Option.some.injEq] at hs; subst σ'
    simpa [noLost] using hl
  case verdict =>
    split at hs
    · simp only [Option.some.injEq] at hs; subst σ'
      simpa [noLost] using hl
    · simp at hs
  case submit =>
    cases hv : submitVerdict p σ with
    | accept =>
        simp only [hv, Option.some.injEq] at hs; subst σ'
        have hheld := (accept_facts p σ hv).1
        simp [noLost, hl', hk hheld]
    | refuseHub w =>
        simp only [hv, Option.some.injEq] at hs; subst σ'
        simpa [noLost] using hl
    | refuseSelf w =>
        simp only [hv, Option.some.injEq] at hs; subst σ'
        have hheld := held_of_refuseSelf p σ w hv
        simp [noLost, hl', hk hheld]
    | malformed => simp only [hv] at hs; simp at hs

/-! ### I4 — no hand-in with `race` above the ceiling

`raceSafe` is about what was submitted, so it is stated over `submittedRace`,
a history variable: a later `inspect` must not be able to launder a task that
was already handed in.  The ceiling is inclusive: r = `maxRace` is inside the
policy and r = `maxRace + 1` is the first task outside it. -/

def raceSafe (p : Policy) (σ : St) : Prop :=
  (σ.phase = .submitted ∨ σ.phase = .closed) →
    ∃ r, σ.submittedRace = some r ∧ r ≤ p.maxRace

theorem raceSafe_step (p : Policy) (hp : p.checkRace = true) {σ : St}
    (h : raceSafe p σ) (e : Ev) {σ' : St} (hs : step p σ e = some σ') :
    raceSafe p σ' := by
  intro hphase
  obtain ⟨k, a, r, key⟩ := e
  cases k <;> simp only [step] at hs
  case door =>
    split at hs
    · simp only [Option.some.injEq] at hs; subst σ'
      simp at hphase
    · simp at hs
  case submit =>
    cases hv : submitVerdict p σ with
    | accept =>
        simp only [hv, Option.some.injEq] at hs; subst σ'
        have hf := accept_facts p σ hv
        have hro : raceOver p σ = false := by
          by_cases hx : raceOver p σ = true
          · exact absurd ⟨hp, hx⟩ hf.2.2.2.1
          · simpa using hx
        exact raceOver_false p σ hro
    | refuseHub w =>
        simp only [hv, Option.some.injEq] at hs; subst σ'
        exact h hphase
    | refuseSelf w =>
        simp only [hv, Option.some.injEq] at hs; subst σ'
        simp at hphase
    | malformed => simp only [hv] at hs; simp at hs
  case inspect =>
    simp only [Option.some.injEq] at hs; subst σ'
    exact h hphase
  case renew =>
    split at hs
    · simp only [Option.some.injEq] at hs; subst σ'
      exact h hphase
    · simp at hs
  case drop =>
    split at hs
    · simp only [Option.some.injEq] at hs; subst σ'
      simp at hphase
    · simp at hs
  case tick =>
    split at hs
    · simp only [Option.some.injEq] at hs; subst σ'
      simp at hphase
    · simp only [Option.some.injEq] at hs; subst σ'
      exact h hphase
  case kill =>
    simp only [Option.some.injEq] at hs; subst σ'
    exact h hphase
  case audit =>
    simp only [Option.some.injEq] at hs; subst σ'
    exact h hphase
  case record =>
    split at hs
    · simp only [Option.some.injEq] at hs; subst σ'
      exact h hphase
    · simp at hs
  case verdict =>
    split at hs
    · simp only [Option.some.injEq] at hs; subst σ'
      exact h (Or.inl ‹_›)
    · simp at hs

end Rd
