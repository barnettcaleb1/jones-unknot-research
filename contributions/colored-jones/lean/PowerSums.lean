import Mathlib.LinearAlgebra.Vandermonde

/-!
Separation of a finite power sum on an arithmetic progression. The nodes
must remain distinct after taking the power given by the step.
-/
namespace Jones.PowerSums

/-- Absorb the initial exponent into the coefficients, then use the
Vandermonde matrix of the powered nodes. -/
theorem coefficients_zero {F ι : Type*} [CommRing F] [IsDomain F] [Fintype ι]
    (z c : ι → F) (h D : ℕ) (nz : ∀ i, z i ≠ 0)
    (distinct : Function.Injective (fun i => z i ^ D))
    (vanish : ∀ j < Fintype.card ι, ∑ i, c i * z i ^ (h + j * D) = 0) :
    ∀ i, c i = 0 := by
  let e := (Fintype.equivFin ι).symm
  have scaled : (fun k => c (e k) * z (e k) ^ h) = 0 := by
    apply Matrix.eq_zero_of_forall_pow_sum_mul_pow_eq_zero (distinct.comp e.injective)
    intro j
    have row := vanish j.val j.isLt
    rw [← Equiv.sum_comp e] at row
    simpa only [Function.comp_apply, Nat.mul_comm j.val D, pow_add, pow_mul,
      mul_assoc] using row
  intro i
  obtain ⟨k, rfl⟩ := e.surjective i
  exact (mul_eq_zero.mp (congrFun scaled k)).resolve_right (pow_ne_zero _ (nz _))

end Jones.PowerSums
#print axioms Jones.PowerSums.coefficients_zero
