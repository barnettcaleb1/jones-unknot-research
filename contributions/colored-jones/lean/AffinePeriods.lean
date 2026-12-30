import PowerSums

/-!
# Vanishing sums over repeated nodes

Group equal nodes before applying the progression argument at
successive positive exponents. No restriction on the characteristic
is needed, and the nodes need only lie in an integral domain.
-/
namespace Jones.AffinePeriods
open Finset

variable {F ι : Type*} [CommRing F] [IsDomain F] [Fintype ι]

/-- For k indices, vanishing against the first k positive powers
implies vanishing against every function of the node. -/
theorem weighted (z w : ι → F) (nz : ∀ i, z i ≠ 0)
    (tests : ∀ u : ℕ, 1 ≤ u → u ≤ Fintype.card ι → ∑ i, w i * z i ^ u = 0)
    (g : F → F) : ∑ i, w i * g (z i) = 0 := by
  classical
  let label := Set.rangeFactorization z
  let C (a : Set.range z) := ∑ i, if label i = a then w i else 0
  have collect (f : F → F) : (∑ a : Set.range z, C a * f a.val) = ∑ i, w i * f (z i) := by
    simp only [C, sum_mul]
    rw [sum_comm]
    simp [label]
  have size : Fintype.card (Set.range z) ≤ Fintype.card ι :=
    Fintype.card_le_of_surjective label Set.rangeFactorization_surjective
  have zero : ∀ a : Set.range z, C a = 0 := by
    apply PowerSums.coefficients_zero Subtype.val C 1 1
    · rintro ⟨_, i, rfl⟩
      exact nz i
    · simp
    · intro j hj
      rw [collect (fun t => t ^ (1 + j * 1))]
      have hj' := Nat.lt_of_lt_of_le hj size
      exact tests _ (by omega) (by omega)
  rw [← collect]
  simp [zero]

/-- The sum of the weights in each fiber vanishes, including at nodes
of arbitrary multiplicity and outside the range. -/
theorem fiber_zero [DecidableEq F] (z w : ι → F) (nz : ∀ i, z i ≠ 0)
    (tests : ∀ u : ℕ, 1 ≤ u → u ≤ Fintype.card ι → ∑ i, w i * z i ^ u = 0)
    (a : F) : ∑ i with z i = a, w i = 0 := by
  simpa [sum_filter, mul_ite] using
    weighted z w nz tests (fun t => if t = a then 1 else 0)

#print axioms weighted
#print axioms fiber_zero
end Jones.AffinePeriods
