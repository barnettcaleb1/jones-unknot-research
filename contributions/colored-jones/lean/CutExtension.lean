import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

/-!
A weighted extension on resolutions. Tree, orientation and incidence statements
are geometric inputs. The cut recurrence and isometric comparison are algebraic.
-/
namespace Jones.CutExtension
open Finset Matrix

section Extension
variable {K J : Type*} [Field K] [DecidableEq J]

def weight (s : Finset J) (z l : J → K) : K := ∏ j ∈ s, z j / l j

theorem remove (s : Finset J) (z l : J → K) (e : J)
    (he : e ∈ s) (hl : l e ≠ 0) :
    z e * weight (s.erase e) z l = l e * weight s z l := by
  unfold weight
  rw [← mul_prod_erase s (fun j => z j / l j) he, ← mul_assoc,
      mul_div_cancel₀ _ hl]

/-- The identity works with arbitrary signs on the row of the cut. -/
theorem extend (s : Finset J) (z l c : J → K) (d : K)
    (hl : ∀ i ∈ s, l i ≠ 0) (row : d = ∑ i ∈ s, c i * l i) :
    d * weight s z l =
      ∑ i ∈ s, c i * (z i * weight (s.erase i) z l) := by
  rw [row, sum_mul]
  apply sum_congr rfl
  intro i hi
  rw [remove s z l i hi (hl i hi), mul_assoc]

theorem cut_unique {K' : Type*} [Field K'] (x y d : K')
    (ne : d ≠ 0) (eq : d*x=d*y) : x=y := mul_left_cancel₀ ne eq

end Extension

section Restriction
variable {I J K : Type*} [Fintype I] [Fintype J] [DecidableEq J] [Field K]
variable (D : Matrix I I K) (P : Matrix I J K) (L : Matrix J J K)

/- The restriction and the orthogonal projection are both chain maps. -/
omit [DecidableEq J] in
theorem project (sym : Dᵀ = D) (self : Lᵀ = L) (sub : D*P = P*L) :
    Pᵀ * D = L * Pᵀ := by
  have t := congrArg Matrix.transpose sub
  rw [transpose_mul, transpose_mul, sym, self] at t
  exact t

theorem square (iso : Pᵀ*P = 1) (sub : D*P = P*L) (sq : D*D = 0) :
    L*L = 0 := by
  calc
    L*L = Pᵀ * P * (L*L) := by rw [iso, Matrix.one_mul]
    _ = Pᵀ * (D * D * P) := by simp only [Matrix.mul_assoc, sub]; rw [← Matrix.mul_assoc D P L, sub, Matrix.mul_assoc]
    _ = 0 := by rw [sq, Matrix.zero_mul, Matrix.mul_zero]

omit [DecidableEq J] in
theorem points {O : Type*} (isoD : Dᵀ = D) (sub : D*P = P*L)
    (self : Lᵀ = L) (cycle : Matrix I O K)
    (represent : ∃ X : Matrix I O K, P * (Pᵀ * cycle) = cycle + D * X)
    (closed : D * cycle = 0) :
    (Pᵀ * cycle)ᵀ * (Pᵀ * cycle) = cycleᵀ * cycle ∧ L * (Pᵀ * cycle) = 0 := by
  obtain ⟨X, rep⟩ := represent
  have zero : cycleᵀ * D = 0 := by
    have h := congrArg Matrix.transpose closed
    rw [transpose_mul, isoD, transpose_zero] at h
    exact h
  constructor
  · rw [transpose_mul, transpose_transpose, Matrix.mul_assoc, rep, Matrix.mul_add,
        ← Matrix.mul_assoc, zero, Matrix.zero_mul, add_zero]
  · rw [← Matrix.mul_assoc, ← project D P L isoD self sub, Matrix.mul_assoc,
        closed, Matrix.mul_zero]

end Restriction

section Scores
theorem disjoint_bases (m cost Ct s₀ A M L p q d : ℤ)
    (lower : L ≤ p) (upper : q ≤ M)
    (cover : p+q+s₀=Ct) (diff : q-p=cost)
    (plus : 6 ≤ m+d+Ct-2*M) (minus : 6 ≤ m-d-Ct+2*L)
    (free : A=d+s₀) :
    6 + |A| ≤ m-cost := by
  have h : |A| ≤ m-cost-6 := by rw [abs_le]; omega
  omega

theorem interval_count (m n₀ n₁ n₂ w len : ℤ) (size : m=n₀+n₁+n₂)
    (width : w=n₁+2*n₂) (gap : len=m-w) : n₀=len+n₂ := by omega

end Scores
end Jones.CutExtension

#print axioms Jones.CutExtension.remove
#print axioms Jones.CutExtension.extend
#print axioms Jones.CutExtension.cut_unique
#print axioms Jones.CutExtension.project
#print axioms Jones.CutExtension.square
#print axioms Jones.CutExtension.points
#print axioms Jones.CutExtension.disjoint_bases
#print axioms Jones.CutExtension.interval_count
