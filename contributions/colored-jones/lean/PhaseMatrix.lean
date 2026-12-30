import Mathlib.Analysis.Complex.Basic
import Mathlib.LinearAlgebra.Matrix.PosDef

/-!
# Positive semidefinite matrices of phases

The analytic and topological inputs are separate. Here positivity and
unit modulus force all pair phases to come from one column.
-/

namespace Jones.PhaseMatrix

open Matrix
open scoped ComplexOrder ComplexConjugate

variable {ι : Type*} {Z : Matrix ι ι ℂ}

theorem phase_diagonal (h : Z.PosSemidef) (hu : ∀ i j, ‖Z i j‖ = 1)
    (i : ι) : Z i i = 1 := by
  have h₀ : 0 ≤ Z i i := h.diag_nonneg
  rw [Complex.eq_coe_norm_of_nonneg h₀, hu, Complex.ofReal_one]

variable [Fintype ι]

/-- A column at any chosen index supplies all the phases. -/
theorem phase_column (h : Z.PosSemidef) (hu : ∀ i j, ‖Z i j‖ = 1)
    (b i j : ι) : Z i j = Z i b * conj (Z j b) := by
  classical
  let x : ι → ℂ := Pi.single j 1 - Pi.single b (Z b j)
  have hx (a : ι) : (Z *ᵥ x) a = Z a j - Z a b * Z b j := by
    simp only [x, mulVec, dotProduct_sub, dotProduct_single, mul_one]
  have hc : conj (Z j b) = Z b j := h.isHermitian.apply b j
  have hj : (Z *ᵥ x) j = 0 := by
    rw [hx, phase_diagonal h hu, ← hc, Complex.mul_conj, Complex.normSq_eq_norm_sq,
      hu, one_pow, Complex.ofReal_one, sub_self]
  have hb : (Z *ᵥ x) b = 0 := by
    rw [hx, phase_diagonal h hu, one_mul, sub_self]
  have hz : star x ⬝ᵥ Z *ᵥ x = 0 := by
    change star (Pi.single j 1 - Pi.single b (Z b j)) ⬝ᵥ Z *ᵥ x = 0
    rw [star_sub, Pi.star_single, Pi.star_single, sub_dotProduct, single_dotProduct,
      single_dotProduct, hj, hb, mul_zero, mul_zero, sub_zero]
  have hi := congrFun (h.dotProduct_mulVec_zero_iff.mp hz) i
  rw [hx, Pi.zero_apply, sub_eq_zero] at hi
  rw [hc, hi]

/-- A weighted double sum is the squared modulus of one coherent sum. -/
theorem phase_square (h : Z.PosSemidef) (hu : ∀ i j, ‖Z i j‖ = 1)
    (b : ι) (w : ι → ℂ) :
    (∑ i, ∑ j, Z i j * w i * conj (w j)) =
      (↑(‖∑ i, Z i b * w i‖ ^ 2) : ℂ) := by
  rw [← Complex.normSq_eq_norm_sq, ← Complex.mul_conj, map_sum, Finset.sum_mul]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [phase_column h hu b i j, map_mul]
  ac_rfl

#print axioms phase_diagonal
#print axioms phase_column
#print axioms phase_square

end Jones.PhaseMatrix
