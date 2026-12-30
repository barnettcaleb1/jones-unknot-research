import DiagonalCapacity

/-!
# A reflected pair away from the top quartet

The inputs are the adjacent pairing and the row counts. The row of
the top quartet is odd. A reflected pair on a distant even row has
only one possible neighboring odd slot, the central one.
-/
namespace Jones.FarPair
open Finset DiagonalCapacity

variable {ι : Type*} [Fintype ι] {D : ι → ℤ} {τ : ι → ι}

/-- If an even row outside the two neighbors of p is repeated, its
two slots must consume the survivor and one slot outside row p. -/
theorem central_neighbor (P : Matching D τ) {p r : ℤ} {c : ι}
    (even : r % 2 = 0)
    (far : r ≠ p - 1 ∧ r ≠ p + 1)
    (twice : 2 ≤ (row D r).card)
    (only : ∀ j, D j % 2 = 1 → D j ≠ p → j = c) :
    (D c = r - 1 ∨ D c = r + 1) ∧ D (τ c) = r ∧
    ∃ j, D j = r ∧ τ j = j := by
  classical
  obtain ⟨i, hi, k, hk, ne⟩ := Finset.one_lt_card.mp twice
  have di := (mem_filter.mp hi).2
  have dk := (mem_filter.mp hk).2
  have moved : ∀ j, D j = r → τ j ≠ j → τ j = c := by
    intro j hj hne
    have s := P.step j hne
    apply only <;> omega
  have fixed : τ i = i ∨ τ k = k := by
    by_contra! h
    exact ne (P.invol.injective
      ((moved i di h.1).trans (moved k dk h.2).symm))
  obtain ⟨j, dj, hn⟩ : ∃ j, D j = r ∧ τ j ≠ j := by
    obtain ⟨_, _, unique⟩ := P.survivor
    rcases fixed with h | h
    · exact ⟨k, dk, fun f => ne ((unique i h).trans (unique k f).symm)⟩
    · exact ⟨i, di, fun f => ne ((unique i f).trans (unique k h).symm)⟩
  have step := P.step j hn
  have mj := moved j dj hn
  rw [mj, dj] at step
  have mate : D (τ c) = r := by rw [← mj, P.invol j, dj]
  refine ⟨step, mate, ?_⟩
  exact fixed.elim (fun h => ⟨i, di, h⟩) (fun h => ⟨k, dk, h⟩)

/-- Once the center and the survivor are spent on the distant row,
every near slot must pair with the top quartet. -/
theorem near_matching (P : Matching D τ) {p r : ℤ} {c : ι}
    (odd : p % 2 = 1) (even : r % 2 = 0)
    (far : r ≠ p - 1 ∧ r ≠ p + 1)
    (twice : 2 ≤ (row D r).card)
    (only : ∀ j, D j % 2 = 1 → D j ≠ p → j = c)
    {j : ι} (near : D j = p - 1 ∨ D j = p + 1) : D (τ j) = p := by
  obtain ⟨_, mate, i, hi, fixed⟩ := central_neighbor P even far twice only
  have hn : τ j ≠ j := by
    obtain ⟨_, _, unique⟩ := P.survivor
    intro h
    have e := congrArg D ((unique j h).trans (unique i fixed).symm)
    omega
  have step := P.step j hn
  by_contra h
  have eq := only (τ j) (by omega) h
  rw [← eq, P.invol j] at mate
  omega

/-- If an extremal index on p occurs on a near row, that copy
must lie above p for a minimum and below p for a maximum. In the
application the odd quantum indices have to recur by Jones one.
A copy on the distant row is allowed. -/
theorem extremal_copy (P : Matching D τ) {p r : ℤ} {c : ι}
    (odd : p % 2 = 1) (even : r % 2 = 0)
    (far : r ≠ p - 1 ∧ r ≠ p + 1)
    (twice : 2 ≤ (row D r).card)
    (only : ∀ j, D j % 2 = 1 → D j ≠ p → j = c)
    (a : ι → ℤ) (increase : ∀ i, D (τ i) = D i - 1 → a i < a (τ i))
    {j : ι} (near : D j = p - 1 ∨ D j = p + 1) :
    ((∀ i, D i = p → a j ≤ a i) → D j = p + 1) ∧
    ((∀ i, D i = p → a i ≤ a j) → D j = p - 1) := by
  have mate := near_matching P odd even far twice only near
  constructor
  · intro low
    have h := low (τ j) mate
    by_contra h'
    have lt := increase (τ j) (by rw [P.invol j]; omega)
    rw [P.invol j] at lt
    omega
  · intro high
    have h := high (τ j) mate
    by_contra h'
    have lt := increase j (by omega)
    omega

#print axioms central_neighbor
#print axioms near_matching
#print axioms extremal_copy
end Jones.FarPair
