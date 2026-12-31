import Mathlib.Data.Finset.Card
import Mathlib.Algebra.BigOperators.Group.Finset.Basic

/-!
A support obstruction in the reduced cube. The test cochain counts
transversals. Its boundary is forced away from the support of the cycle.
-/
namespace Jones.CubeDistance

variable {V : Type} [DecidableEq V]
variable (r : ℕ) (c : V → ℕ) (M : Finset V)

/-- Removing u leaves exactly one vertex of each color below r. -/
def Hit (u : V) : Prop :=
  u ∈ M ∧ (∀ v ∈ M, v ≠ u → c v < r) ∧
    ∀ i < r, ∃! v, v ∈ M ∧ v ≠ u ∧ c v = i

noncomputable def deletions : Finset V := by
  classical
  exact M.filter (Hit r c M)

omit [DecidableEq V] in
theorem hit_iff (u : V) : u ∈ deletions r c M ↔ Hit r c M u := by
  classical
  simp only [deletions, Finset.mem_filter, and_iff_right_iff_imp]
  exact fun h => h.1

/-- Deleting a colored vertex always has a second and only one other
successful deletion. -/
theorem pair {u : V} (h : Hit r c M u) (hc : c u < r) :
    (deletions r c M).card = 2 := by
  obtain ⟨v, hv, hu⟩ := h.2.2 (c u) hc
  have hitv : Hit r c M v := by
    refine ⟨hv.1, ?_, ?_⟩
    · intro a ma _
      by_cases e : a = u
      · rwa [e]
      · exact h.2.1 a ma e
    · intro i hi
      by_cases e : i = c u
      · subst i
        refine ⟨u, ⟨h.1, Ne.symm hv.2.1, rfl⟩, ?_⟩
        intro a ha
        by_contra ae
        exact ha.2.1 (hu a ⟨ha.1, ae, ha.2.2⟩)
      · obtain ⟨a, ha, un⟩ := h.2.2 i hi
        refine ⟨a, ⟨ha.1, ?_, ha.2.2⟩, ?_⟩
        · rintro rfl
          exact e (ha.2.2.symm.trans hv.2.2)
        · intro b hb
          apply un b
          refine ⟨hb.1, ?_, hb.2.2⟩
          rintro rfl
          exact e hb.2.2.symm
  have eq : deletions r c M = {u,v} := by
    ext b
    rw [hit_iff, Finset.mem_insert, Finset.mem_singleton]
    constructor
    · intro hb
      by_cases bu : b = u
      · exact Or.inl bu
      right
      by_contra bv
      have contra := (hb.2.2 (c u) hc).unique (y₁ := u) (y₂ := v)
          ⟨h.1, Ne.symm bu, rfl⟩ ⟨hv.1, Ne.symm bv, hv.2.2⟩
      exact hv.2.1 contra.symm
    · rintro (rfl | rfl)
      · exact h
      · exact hitv
  rw [eq, Finset.card_pair (Ne.symm hv.2.1)]

/-- Colors 0,...,r-1 occur in columns, with a last vertex of color r.
The forbidden third choices have color r+1. A Y vertex excludes the E
choice of the following column, including the final vertex. -/
def Rules (Y : V → Prop) : Prop :=
  (∀ v ∈ M, Y v → c v < r) ∧
  (∀ u ∈ M, Hit r c M u → c u ≤ r) ∧
  (∀ v ∈ M, Y v → ∀ a ∈ M, c a = c v + 1 → Y a)

/-- For odd incidence all vertices are E choices. -/
theorem far (Y : V → Prop) (rules : Rules r c M Y)
    (odd : (deletions r c M).card % 2 = 1) :
    ∀ v ∈ M, c v ≤ r ∧ ¬ Y v := by
  obtain ⟨u, hu⟩ := Finset.card_pos.mp
    (show 0 < (deletions r c M).card by omega)
  have h := (hit_iff r c M u).mp hu
  have top : c u = r := by
    apply le_antisymm (rules.2.1 u h.1 h)
    by_contra! lt
    rw [pair r c M h lt] at odd
    contradiction
  have full : ∀ i ≤ r, ∃ a ∈ M, c a = i := by
    intro i hi
    rcases hi.eq_or_lt with eq | lt
    · exact ⟨u, h.1, top.trans eq.symm⟩
    · obtain ⟨a, ha, _⟩ := h.2.2 i lt
      exact ⟨a, ha.1, ha.2.2⟩
  have noY : ∀ k : ℕ, ∀ v ∈ M, r ≤ c v + k → ¬ Y v := by
    intro k
    induction k with
    | zero =>
      intro v hv e y
      have less := rules.1 v hv y
      omega
    | succ k ih =>
      intro v hv e y
      obtain ⟨a, ha, val⟩ := full (c v + 1) (rules.1 v hv y)
      exact ih a ha (by omega) (rules.2.2 v hv y a ha val)
  intro v hv
  refine ⟨?_, noY r v hv (by omega)⟩
  by_cases eq : v = u
  · rw [eq,top]
  · exact (h.2.1 v hv eq).le

/-- In the nonzero pairing of the boundary with the proposed homotopy,
some matrix entry necessarily restores all r missing bits. -/
theorem large_entry {R : Type} [AddCommMonoid R]
    (Y : V → Prop) (source target : Finset (Finset V))
    (src : ∀ K ∈ source, K.card = r ∧ ∀ v ∈ K, Y v ∨ r < c v)
    (tgt : ∀ M ∈ target, Rules r c M Y)
    (entry : Finset V → Finset V → R)
    (detect : (∑ K ∈ source, ∑ M ∈ target,
       if (deletions r c M).card % 2 = 1 then entry K M else 0) ≠ 0) :
    ∃ K ∈ source, ∃ M ∈ target, entry K M ≠ 0 ∧ (K \ M).card = r := by
  by_contra! bad
  apply detect
  apply Finset.sum_eq_zero
  intro K hK
  apply Finset.sum_eq_zero
  intro B hB
  split
  next odd =>
    by_contra ne
    apply bad K hK B hB ne
    have eq : K \ B = K := by
      ext v
      rw [Finset.mem_sdiff, and_iff_left_iff_imp]
      intro vk vb
      have f := far r c B Y (tgt B hB) odd v vb
      exact (src K hK).2 v vk |>.elim f.2 (fun g => (not_lt_of_ge f.1) g)
    rw [eq, (src K hK).1]
  next => rfl

end Jones.CubeDistance

#print axioms Jones.CubeDistance.hit_iff
#print axioms Jones.CubeDistance.pair
#print axioms Jones.CubeDistance.far
#print axioms Jones.CubeDistance.large_entry
