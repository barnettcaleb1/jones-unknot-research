import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.Algebra.Polynomial.Roots

/-!
# Rank loss and multiplicity for a polynomial matrix

The argument over a field works in arbitrary characteristic. It assumes
that the chosen minor is square, with nonzero determinant in the sum bound.
-/
namespace Jones.Multiplicity
open Polynomial Matrix
variable {K ι : Type*} [Field K] [Fintype ι] [DecidableEq ι]

theorem zero_columns (M : Matrix ι ι K[X]) (a : K) (s : Finset ι)
    (h : ∀ i ∈ s, ∀ j, (M j i).eval a = 0) :
    (X - C a) ^ s.card ∣ M.det := by
  rw [det_apply']
  refine Finset.dvd_sum fun σ _ ↦ dvd_mul_of_dvd_right ?_ _
  refine dvd_trans ?_ (Finset.prod_dvd_prod_of_subset s Finset.univ
    (fun i ↦ M (σ i) i) (Finset.subset_univ _))
  rw [← Finset.prod_const]
  exact Finset.prod_dvd_prod_of_dvd _ _ fun i hi ↦ dvd_iff_isRoot.mpr (h i hi (σ i))

private theorem eval_const_matrix (a : K) (P : Matrix ι ι K) :
    (evalRingHom a).mapMatrix (C.mapMatrix P) = P := by
  ext i j
  change eval a (C (P i j)) = _
  exact eval_C

open TransvectionStruct in
theorem rank_loss_dvd (M : Matrix ι ι K[X]) (a : K) :
    (X - C a) ^ (Fintype.card ι - ((evalRingHom a).mapMatrix M).rank) ∣ M.det := by
  classical
  let A := (evalRingHom a).mapMatrix M
  obtain ⟨L,R,D,h⟩ := Matrix.Pivot.exists_list_transvec_mul_mul_list_transvec_eq_diagonal A
  let P := (L.map toMatrix).prod
  let Q := (R.map toMatrix).prod
  have hP : P.det = 1 := det_toMatrix_prod L
  have hQ : Q.det = 1 := det_toMatrix_prod R
  change P * A * Q = diagonal D at h
  let N := C.mapMatrix P * M * C.mapMatrix Q
  have hN : (evalRingHom a).mapMatrix N = diagonal D := by
    unfold N
    rw [map_mul, map_mul, eval_const_matrix, eval_const_matrix]
    exact h
  have hdet : N.det = M.det := by
    unfold N
    rw [det_mul,det_mul,← RingHom.map_det,← RingHom.map_det,hP,hQ,map_one,one_mul,mul_one]
  have hrank : A.rank = Fintype.card {i // D i ≠ 0} := by
    rw [← rank_diagonal D, ← h, rank_mul_eq_left_of_det_ne_zero Q _ (by rw [hQ]; exact one_ne_zero),
        rank_mul_eq_right_of_det_ne_zero P _ (by rw [hP]; exact one_ne_zero)]
  change (X - C a) ^ (Fintype.card ι - A.rank) ∣ M.det
  rw [hrank, ← Fintype.card_subtype_compl, Fintype.card_subtype, ← hdet]
  apply zero_columns
  intro i hi j
  have hDi : D i = 0 := by simpa using hi
  change (evalRingHom a).mapMatrix N j i = 0
  rw [hN,diagonal_apply]
  split
  · subst j; exact hDi
  · rfl

theorem sum_rank_loss_le (M : Matrix ι ι K[X]) (h : M.det ≠ 0) (s : Finset K) :
    (∑ a ∈ s, (Fintype.card ι - ((evalRingHom a).mapMatrix M).rank)) ≤ M.det.natDegree := by
  classical
  calc
    _ ≤ ∑ a ∈ s, M.det.roots.count a := by
      apply Finset.sum_le_sum
      intro a _
      rw [count_roots,le_rootMultiplicity_iff h]
      exact rank_loss_dvd M a
    _ ≤ ∑ a ∈ s ∪ M.det.roots.toFinset, M.det.roots.count a :=
      Finset.sum_le_sum_of_subset Finset.subset_union_left
    _ = M.det.roots.card :=
      Multiset.sum_count_eq_card fun _ ha ↦ Finset.mem_union_right _ (Multiset.mem_toFinset.mpr ha)
    _ ≤ _ := card_roots' M.det

#print axioms zero_columns
#print axioms rank_loss_dvd
#print axioms sum_rank_loss_le
end Jones.Multiplicity
