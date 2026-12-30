import Mathlib.LinearAlgebra.Matrix.Rank

/-!
The second moment is the Gram matrix of the columns of the sample matrix
under the ordinary bilinear dot product, including in characteristic two.
The vanishing of the first moment forces a nonzero relation among the rows.
-/
namespace Jones.Moment
open Matrix
variable {K S D : Type*} [Field K] [Fintype S] [Fintype D] [DecidableEq D]

/-- If the first moment vanishes and the second is nonsingular, the number
of samples is strictly larger than the (positive) number of coordinates. -/
theorem strict (X : Matrix S D K) (pos : 0 < Fintype.card D)
    (first : ∑ s, X s = 0) (second : (Xᵀ * X).det ≠ 0) :
    Fintype.card D < Fintype.card S := by
  have h : Fintype.card D ≤ Xᵀ.rank :=
    (rank_of_det_ne_zero second).symm.le.trans (rank_mul_le_left Xᵀ X)
  have : Nonempty S := Fintype.card_pos_iff.mp (lt_of_lt_of_le pos
    (h.trans Xᵀ.rank_le_card_width))
  have hk : 0 < Module.finrank K Xᵀ.mulVecLin.ker := by
    rw [Module.finrank_pos_iff, Submodule.nontrivial_iff_ne_bot, Submodule.ne_bot_iff]
    refine ⟨1, ?_, one_ne_zero⟩
    rw [LinearMap.mem_ker, mulVecLin_apply, mulVec_one, transpose_transpose]
    exact first
  have sum := Xᵀ.mulVecLin.finrank_range_add_finrank_ker
  rw [Module.finrank_pi] at sum
  exact h.trans_lt ((Nat.lt_add_of_pos_right hk).trans_eq sum)

/-- With both cardinalities even, the gap is at least two. -/
theorem even_gap (X : Matrix S D K) (pos : 0 < Fintype.card D)
    (coords : Even (Fintype.card D)) (samples : Even (Fintype.card S))
    (first : ∑ s, X s = 0) (second : (Xᵀ * X).det ≠ 0) :
    Fintype.card D + 2 ≤ Fintype.card S := by
  have h := strict X pos first second
  rw [Nat.even_iff] at coords samples
  omega

/-- Eight coordinates, in particular for samples over the two-element field. -/
theorem eight (X : Matrix S (Fin 8) K) (samples : Even (Fintype.card S))
    (first : ∑ s, X s = 0) (second : (Xᵀ * X).det ≠ 0) :
    10 ≤ Fintype.card S := by
  simpa only [Fintype.card_fin] using
    even_gap X (by rw [Fintype.card_fin]; decide)
      (by rw [Fintype.card_fin, Nat.even_iff]) samples first second

#print axioms strict
#print axioms even_gap
#print axioms eight
end Jones.Moment
