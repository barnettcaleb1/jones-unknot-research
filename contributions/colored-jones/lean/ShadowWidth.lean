import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Ring

/-!
Algebraic parts of the simultaneous tree formula.
Matrices representing knot complexes and their geometric gradings
are inputs, as are the Smith interpretation and the two pairings.
-/
namespace Jones.ShadowWidth
open Matrix Finset

section Change
variable {R : Type*} [Ring R]

theorem twist (D H X h : R) (saddle : H*D+D*H=X) (square : H*H=0)
    (higher : X*H=h*H) :
    (1+H)*D*(1+H) = D+X+h*H := by
  rw [← saddle, add_mul, mul_assoc D H, square, mul_zero, add_zero] at higher
  rw [add_mul, one_mul, mul_add, mul_one, add_mul, higher, ← saddle]
  abel

/-- Terms at order r with p forward and q reverse moves. -/
theorem cutoff (r p q : ℕ) (cost : q ≤ r)
    (height : (p:ℤ)-q = 2-2*(r:ℤ)) :
    (r=0 ∧ p=2 ∧ q=0) ∨ (r=1 ∧ p=q ∧ q≤1) ∨ (r=2 ∧ p=0 ∧ q=2) := by
  omega

end Change

section Minor
variable {T I K : Type*} [Fintype T] [Fintype I] [DecidableEq I] [Field K]

omit [DecidableEq I] in
theorem symmetric (A : Matrix T T K) (Y : Matrix T I K) (P : Matrix I T K)
    (sym : Aᵀ = A) (cols : Y * P * A = A) :
    Y * (P * A * Pᵀ) * Yᵀ = A := by
  have rows := congrArg Matrix.transpose cols
  rw [transpose_mul, transpose_mul, sym] at rows
  rw [← Matrix.mul_assoc, ← Matrix.mul_assoc, cols, Matrix.mul_assoc, rows]

omit [Fintype T] in
theorem minor (Y : Matrix T I K) (B : Matrix I I K) (a b : I → T) :
    ((Y*B*Yᵀ).submatrix a b).det =
      (Y.submatrix a id).det * B.det * (Y.submatrix b id).det := by
  have h : (Y*B*Yᵀ).submatrix a b =
      Y.submatrix a id * B * (Y.submatrix b id)ᵀ := by
    ext i j
    simp only [submatrix_apply, mul_apply, transpose_apply, id]
  rw [h, det_mul, det_mul, det_transpose]

omit [Fintype T] in
theorem scaled_minor (A : Matrix T T K) (a b : I → T)
    (u v : T → K) :
    ((Matrix.of fun i j => u i * A i j * v j).submatrix a b).det =
      (∏ i, u (a i)) * (A.submatrix a b).det * (∏ i, v (b i)) := by
  have h : (Matrix.of fun i j => u i * A i j * v j).submatrix a b =
      diagonal (fun i => u (a i)) * A.submatrix a b *
        diagonal (fun i => v (b i)) := by
    ext i j
    simp only [submatrix_apply, of_apply, mul_diagonal, diagonal_mul]
  rw [h, det_mul, det_mul, det_diagonal, det_diagonal]
end Minor

section Scores
variable {I : Type*}

/-- The least valuation among pairs of coordinate bases. -/
theorem width (m : ℤ) (v : I → ℤ) (a b : I)
    (lo : ∀ x, v a ≤ v x) (hi : ∀ x, v x ≤ v b)
    (n : ℤ) (lb : ∀ x y, n ≤ m + v x - v y)
    (sharp : ∃ x y, n = m + v x - v y) :
    n = m - (v b - v a) := by
  obtain ⟨x,y,h⟩ := sharp
  have := lo x
  have := hi y
  have := lb a b
  omega

theorem scores (m big small C delta pivot p len : ℤ)
    (width_eq : len = m - (big - small)) (omitted : C = big+small+pivot)
    (free : p = delta+pivot) :
    len+p = m+delta+C-2*big ∧ len-p = m-delta-C+2*small := by
  omega

/-- The largest surplus between two bases is attained on the
set of indices where the first count strictly exceeds the second. -/
theorem surplus (a b : I → ℤ) (F P : Finset I)
    (pos : ∀ j ∈ P, b j ≤ a j)
    (out : ∀ j ∈ F, j ∉ P → a j ≤ b j) [DecidableEq I] :
    (∑ j ∈ F, (a j-b j)) ≤ ∑ j ∈ P, (a j-b j) := by
  rw [← sum_inter_add_sum_sdiff F P (fun j => a j - b j)]
  have first : (∑ j ∈ F ∩ P, (a j-b j)) ≤ ∑ j ∈ P, (a j-b j) :=
    sum_le_sum_of_subset_of_nonneg inter_subset_right
      (fun j hj _ => sub_nonneg.mpr (pos j hj))
  have second : (∑ j ∈ F \ P, (a j-b j)) ≤ 0 := by
    apply sum_nonpos
    intro j hj
    obtain ⟨hf,hp⟩ := mem_sdiff.mp hj
    exact sub_nonpos.mpr (out j hf hp)
  omega

end Scores

section Parity
/-- Contributions of a pair to the two signed first moments. -/
theorem bn_pair (a i j e : ℤ) :
    e*i - e*(i+1) = -e ∧ e*a - e*(a+j) = -(e*j) := by
  constructor <;> ring

theorem height_pair (a i j e : ℤ) :
    e*(2*a-3*i) - e*(2*(a+3*j)-3*(i+2*j+1)) = 3*e := by
  ring

theorem same_count (A I m p r s : ℤ) (moment : A=0)
    (height : I= -(p-(m-p)))
    (total : 2*A-3*I=3*(r-(m-r)))
    (one : s=m-p) : p=r ∧ s=m-r := by
  omega

/-- A positive chain starting at zero cannot terminate at
the same maximal position in the two survival gradings. -/
theorem last (a i : ℤ) (pos : 0<a) (bn : i=0)
    (ht : 2*a-3*i=0) : False := by
  omega

end Parity
end Jones.ShadowWidth

#print axioms Jones.ShadowWidth.twist
#print axioms Jones.ShadowWidth.cutoff
#print axioms Jones.ShadowWidth.symmetric
#print axioms Jones.ShadowWidth.minor
#print axioms Jones.ShadowWidth.scaled_minor
#print axioms Jones.ShadowWidth.width
#print axioms Jones.ShadowWidth.scores
#print axioms Jones.ShadowWidth.surplus
#print axioms Jones.ShadowWidth.bn_pair
#print axioms Jones.ShadowWidth.height_pair
#print axioms Jones.ShadowWidth.same_count
#print axioms Jones.ShadowWidth.last
