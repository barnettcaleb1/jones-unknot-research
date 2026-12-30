import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Ring.Subring.Basic

/-!
# Clearing denominators in a triangular system

The graph may have any vertex type. Only the lists of predecessors are
finite, and the predecessor relation must be well founded. A topological
ordering gives this condition for a finite acyclic graph.

Membership in the chosen subring expresses integrality. The equations
are already multiplied through by the diagonal factors, so the proof
also works in a commutative ring without division.
-/

namespace Jones.PathPole

variable {K ι : Type*} [CommRing K]

/-- A bound on the sum of the diagonal exponents along each path
ending at a vertex clears the denominator of the solution there.
The bound is supplied by local inequalities at vertices and edges. -/
theorem integral (R : Subring K) (H : K) (hH : H ∈ R)
    (pred : ι → Finset ι) (wf : WellFounded fun j i => j ∈ pred i)
    (f v : ι → K) (c : ι → ι → K) (ℓ m : ι → ℕ)
    (hv : ∀ i, v i ∈ R) (hc : ∀ i, ∀ j ∈ pred i, c i j ∈ R)
    (eqn : ∀ i, H ^ ℓ i * f i = v i + ∑ j ∈ pred i, c i j * f j)
    (node : ∀ i, ℓ i ≤ m i)
    (edge : ∀ i, ∀ j ∈ pred i, ℓ i + m j ≤ m i) :
    ∀ i, H ^ m i * f i ∈ R := by
  intro i
  induction i using wf.induction with
  | h i ih =>
    have split : H ^ m i = H ^ (m i - ℓ i) * H ^ ℓ i := by
      rw [← pow_add, Nat.sub_add_cancel (node i)]
    rw [split, mul_assoc, eqn, mul_add, Finset.mul_sum]
    refine R.add_mem (R.mul_mem (R.pow_mem hH _) (hv i)) (R.sum_mem ?_)
    intro j hj
    have bound : m j ≤ m i - ℓ i := Nat.le_sub_of_add_le' (edge i j hj)
    have factor : H ^ (m i - ℓ i) = H ^ (m i - ℓ i - m j) * H ^ m j := by
      rw [← pow_add, Nat.sub_add_cancel bound]
    rw [factor, mul_mul_mul_comm]
    exact R.mul_mem (R.mul_mem (R.pow_mem hH _) (hc i j hj)) (ih j hj)

#print axioms integral

end Jones.PathPole
