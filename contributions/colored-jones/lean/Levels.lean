import Mathlib.LinearAlgebra.Matrix.Nondegenerate
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Algebra.Polynomial.BigOperators
import Mathlib.Tactic.Linarith

/-!
# Counting singular specializations

A linear constraint on the coefficients of a two-variable polynomial
represents the chosen periodic levels. For each nonzero filter there is a
square polynomial matrix, whose rows may be chosen differently for different
filters. A constraint solution makes it singular at the tested points.
The knot-theoretic construction of the matrices is external.
-/
namespace Jones.Levels
open Polynomial Matrix

variable {F : Type} [Field F] {r k : ℕ}

/-- A polynomial matrix with nonzero determinant cannot lose rank too often. -/
theorem singular_bound (M : Matrix (Fin r) (Fin r) F[X]) (points : Finset F)
    (nz : M.det ≠ 0) (bd : ∀ i j, (M i j).natDegree ≤ k)
    (sing : ∀ x ∈ points, ∃ v : Fin r → F, v ≠ 0 ∧
       (evalRingHom x).mapMatrix M *ᵥ v = 0) :
    points.card ≤ r * k := by
  classical
  have sub : points ⊆ M.det.roots.toFinset := by
    intro x hx
    obtain ⟨v,hv,he⟩ := sing x hx
    rw [Multiset.mem_toFinset, Polynomial.mem_roots nz]
    change evalRingHom x M.det = 0
    rw [RingHom.map_det]
    exact by_contra fun h ↦ hv (eq_zero_of_mulVec_eq_zero h he)
  refine (Finset.card_le_card sub).trans
    ((Multiset.toFinset_card_le _).trans ((Polynomial.card_roots' _).trans ?_))
  rw [Matrix.det_apply]
  apply natDegree_sum_le_of_forall_le
  intro σ _
  refine (natDegree_smul_le _ _).trans ((natDegree_prod_le _ _).trans ?_)
  calc
    _ ≤ ∑ _i : Fin r, k := Finset.sum_le_sum (fun i _ ↦ bd (σ i) i)
    _ = _ := by simp

/-- Choose a filter by dimension, then count the singular specializations of
its witness matrix. No uniform choice of rows as the filter varies is needed. -/
theorem filter_bound {K : Type} [Field K] {L H c : ℕ}
    (test : (Fin (L+1) × Fin (H+1) → K) →ₗ[K] (Fin c → K))
    (small : c < (L+1) * (H+1)) (points : Finset F)
    (rows : ∀ p, p ≠ 0 → test p = 0 →
      ∃ M : Matrix (Fin r) (Fin r) F[X], M.det ≠ 0 ∧
        (∀ i j, (M i j).natDegree ≤ k) ∧
        (∀ x ∈ points, ∃ v : Fin r → F, v ≠ 0 ∧
           (evalRingHom x).mapMatrix M *ᵥ v = 0)) :
    points.card ≤ r*k := by
  have no : ¬ Function.Injective test := by
    intro hi
    have h := LinearMap.finrank_le_finrank_of_injective hi
    simp only [Module.finrank_pi, Fintype.card_prod, Fintype.card_fin] at h
    exact (not_le.mpr small) h
  rw [Function.Injective] at no
  push Not at no
  obtain ⟨x,y,h,ne⟩ := no
  obtain ⟨M,nz,d,s⟩ := rows (x-y) (sub_ne_zero.mpr ne) (by rw [map_sub,h,sub_self])
  exact singular_bound M points nz d s

/-- Clearing all fixed linear and constant errors in the final comparison. -/
theorem cubic {n W g r C : ℕ}
    (bd : ∀ b : ℕ, (n-W)*b^2 ≤ (64*g^2*r^3)*b^2 + C*b + C) :
    n-W ≤ 64*g^2*r^3 := by
  by_contra! h
  have hl := Nat.mul_le_mul_right ((2*C+2)^2) (Nat.succ_le_of_lt h)
  nlinarith [bd (2*C+2)]

#print axioms singular_bound
#print axioms filter_bound
#print axioms cubic
end Jones.Levels
