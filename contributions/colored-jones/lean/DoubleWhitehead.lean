import Mathlib.Tactic.Ring

/-!
# Two prescribed values at every finite stage

The two new inputs correspond to the last two companion coordinates.
Their independent availability and the derivation of the affine rows
for the two evaluations of a double satellite are external hypotheses.
-/
namespace Jones.DoubleWhitehead

variable {F : Type*} [CommRing F]

/-- Eliminate the first input by subtracting r times the first row.
This needs units only at the two column factors and the slope difference. -/
theorem solve (a b u v r s : F) (hu : IsUnit u) (hv : IsUnit v) (hd : IsUnit (s - r))
    (y₁ y₂ : F) :
    ∃ x y : F, a + u*x + v*y = y₁ ∧ b + r*(u*x) + s*(v*y) = y₂ := by
  obtain ⟨U, hU⟩ := hu.exists_right_inv
  obtain ⟨V, hV⟩ := hv.exists_right_inv
  obtain ⟨D, hD⟩ := hd.exists_right_inv
  let z := D * (y₂ - b - r * (y₁ - a))
  have hz : (s - r) * z = y₂ - b - r * (y₁ - a) := by
    unfold z
    rw [← mul_assoc, hD, one_mul]
  refine ⟨U * (y₁ - a - z), V * z, ?_⟩
  simp only [← mul_assoc u U, ← mul_assoc v V, hU, hV, one_mul]
  constructor
  · ring
  · calc
      _ = b + r * (y₁ - a) + (s - r) * z := by ring
      _ = y₂ := by rw [hz]; ring

/-- The target (a,b+1) alone forces all three units. -/
theorem onto_iff (a b u v r s : F) :
    (∀ y₁ y₂ : F, ∃ x y : F, a + u*x + v*y = y₁ ∧ b + r*(u*x) + s*(v*y) = y₂) ↔
      IsUnit u ∧ IsUnit v ∧ IsUnit (s - r) := by
  refine ⟨?_, fun ⟨hu, hv, hd⟩ => solve a b u v r s hu hv hd⟩
  intro onto
  obtain ⟨x, y, hx, hy⟩ := onto a (b + 1)
  have h : (s - r) * (v * y) = 1 := by
    calc
      _ = (b + r*(u*x) + s*(v*y)) - b - r * ((a + u*x + v*y) - a) := by ring
      _ = 1 := by rw [hx, hy]; ring
  refine ⟨IsUnit.of_mul_eq_one ((r - s) * x) ?_,
    IsUnit.of_mul_eq_one ((s - r) * y) ?_, IsUnit.of_mul_eq_one _ h⟩
  · calc
      _ = (b + r*(u*x) + s*(v*y)) - b - s * ((a + u*x + v*y) - a) := by ring
      _ = 1 := by rw [hx, hy]; ring
  · rw [mul_left_comm, h]

/-- Stage i may use its own ring, for instance a product of residue
rings at the requested precisions. The coefficients may depend on the
current representative. The predicate P carries all fixed conditions. -/
theorem tower {K : Type*} {R : ℕ → Type*} [∀ i, CommRing (R i)] {N : ℕ}
    (P : K → Prop) (row : (i : ℕ) → K → R i × R i)
    (start : ∃ k, P k)
    (extend : ∀ i < N, ∀ k, P k → ∃ a b u v r s : R i,
      IsUnit u ∧ IsUnit v ∧ IsUnit (s - r) ∧
      ∀ x y : R i, ∃ k', P k' ∧ (∀ j < i, row j k' = row j k) ∧
        row i k' = (a + u*x + v*y, b + r*(u*x) + s*(v*y)))
    (target : (i : ℕ) → R i × R i) :
    ∃ k, P k ∧ ∀ i < N, row i k = target i := by
  induction N with
  | zero =>
    obtain ⟨k, hk⟩ := start
    exact ⟨k, hk, fun i hi => by omega⟩
  | succ n ih =>
    obtain ⟨k, hk, old⟩ := ih (fun i hi => extend i (by omega))
    obtain ⟨a, b, u, v, r, s, hu, hv, hd, place⟩ := extend n (by omega) k hk
    obtain ⟨x, y, hx, hy⟩ := solve a b u v r s hu hv hd (target n).1 (target n).2
    obtain ⟨w, hw, keep, last⟩ := place x y
    refine ⟨w, hw, fun i hi => ?_⟩
    rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ hi) with h | rfl
    · exact (keep i h).trans (old i h)
    · rw [last, hx, hy]

#print axioms solve
#print axioms onto_iff
#print axioms tower
end Jones.DoubleWhitehead
