import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.LinearAlgebra.Matrix.ToLinearEquiv

/-!
The disjoint minors in the crossing argument are given as inputs. The
calculation applies over any field, including the field with two elements.
-/
namespace Jones.Cut
open Matrix
variable {K E D : Type*} [Field K] [Fintype E] [Fintype D] [DecidableEq D]

/-- A nonsingular principal block of maximal size selects columns spanning
the entire image. -/
theorem columns (B : Matrix E E K) (J : D → E)
    (bound : B.rank ≤ Fintype.card D) (right : (B.submatrix J J).det ≠ 0) :
    (B.submatrix id J).mulVecLin.range = B.mulVecLin.range := by
  apply Submodule.eq_of_le_of_finrank_le
  · rw [Matrix.range_mulVecLin, Matrix.range_mulVecLin]
    apply Submodule.span_mono
    rintro _ ⟨j, rfl⟩
    exact ⟨J j, rfl⟩
  · change B.rank ≤ (B.submatrix id J).rank
    calc
      B.rank ≤ Fintype.card D := bound
      _ = (B.submatrix J J).rank := (rank_of_det_ne_zero right).symm
      _ ≤ (B.submatrix id J).rank := (B.submatrix id J).rank_submatrix_le J id

/-- Any two maximal nonsingular principal blocks also give a nonsingular
mixed block, without any symmetry assumption on the original matrix. -/
theorem mixed (B : Matrix E E K) (I J : D → E)
    (bound : B.rank ≤ Fintype.card D)
    (left : (B.submatrix I I).det ≠ 0) (right : (B.submatrix J J).det ≠ 0) :
    (B.submatrix I J).det ≠ 0 := by
  rw [← isUnit_iff_ne_zero, ← Matrix.isUnit_iff_isUnit_det, ← Matrix.mulVec_surjective_iff_isUnit]
  have surj : Function.Surjective (B.submatrix I I).mulVec := by
    rw [Matrix.mulVec_surjective_iff_isUnit, Matrix.isUnit_iff_isUnit_det, isUnit_iff_ne_zero]
    exact left
  intro y
  obtain ⟨x, rfl⟩ := surj y
  have mem : (B.submatrix id I).mulVecLin x ∈ (B.submatrix id J).mulVecLin.range := by
    rw [columns B J bound right, ← columns B I bound left]
    exact ⟨x, rfl⟩
  obtain ⟨z, hz⟩ := mem
  exact ⟨z, funext fun i => congrFun hz (I i)⟩

/-- Preserving the selected rectangle already prevents a rank decrease.
The rest of the matrix may change. -/
theorem stable (B C : Matrix E E K) (I J : D → E)
    (bound : B.rank ≤ Fintype.card D)
    (left : (B.submatrix I I).det ≠ 0) (right : (B.submatrix J J).det ≠ 0)
    (fixed : ∀ i j, C (I i) (J j) = B (I i) (J j)) :
    B.rank ≤ C.rank := by
  have eq : B.submatrix I J = C.submatrix I J :=
    Matrix.ext (fun i j => (fixed i j).symm)
  calc
    B.rank ≤ Fintype.card D := bound
    _ = (B.submatrix I J).rank := (rank_of_det_ne_zero (mixed B I J bound left right)).symm
    _ = (C.submatrix I J).rank := by rw [eq]
    _ ≤ C.rank := C.rank_submatrix_le I J

/-- Disjoint witnesses for the rank prove optimality under every change
of the diagonal. -/
theorem optimal [DecidableEq E] (B : Matrix E E K) (I J : D → E)
    (bound : B.rank ≤ Fintype.card D)
    (left : (B.submatrix I I).det ≠ 0) (right : (B.submatrix J J).det ≠ 0)
    (disjoint : ∀ i j, I i ≠ J j) (d : E → K) :
    B.rank ≤ (B + diagonal d).rank := by
  apply stable B _ I J bound left right
  intro i j
  rw [Matrix.add_apply, diagonal_apply_ne d (disjoint i j), add_zero]

#print axioms columns
#print axioms mixed
#print axioms stable
#print axioms optimal
end Jones.Cut
