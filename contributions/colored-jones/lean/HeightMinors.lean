import IdealFactor
import Mathlib.Algebra.Order.BigOperators.Group.Finset

/-!
# Minors of the part raising height by exactly one

The argument works over an arbitrary commutative ring.
-/
namespace Jones.HeightMinors
open Finset Matrix IdealFactor

variable {R α β : Type*} [CommRing R] (a : α → ℤ) (b : β → ℤ)

def first (D : Matrix α β R) : Matrix α β R :=
  Matrix.of fun x y => if a x = b y + 1 then D x y else 0

theorem fixed_minor (D : Matrix α β R)
    (up : ∀ x y, D x y ≠ 0 → b y + 1 ≤ a x)
    {r : ℕ} (i : Fin r → α) (j : Fin r → β) :
    ((first a b D).submatrix i j).det =
      if (∑ k, (b (j k) + 1)) = ∑ k, a (i k) then (D.submatrix i j).det else 0 := by
  classical
  have rows (σ : Equiv.Perm (Fin r)) :
      (∑ k, a (i (σ k))) = ∑ k, a (i k) := Equiv.sum_comp σ (fun k => a (i k))
  split
  · rename_i total
    rw [det_apply, det_apply]
    refine sum_congr rfl fun σ _ => ?_
    congr 1
    by_cases hu : ∀ k, b (j k) + 1 ≤ a (i (σ k))
    · have all := (sum_eq_sum_iff_of_le (s := univ) (fun k _ => hu k)).mp
        (total.trans (rows σ).symm)
      refine prod_congr rfl fun k hk => ?_
      simp only [submatrix_apply, first, of_apply, (all k hk).symm, ↓reduceIte]
    · obtain ⟨k, hk⟩ := not_forall.mp hu
      have hz : D (i (σ k)) (j k) = 0 := by
        by_contra h
        exact hk (up _ _ h)
      have h0 : first a b D (i (σ k)) (j k) = 0 := by simp [first, hz]
      simp only [submatrix_apply]
      rw [prod_eq_zero (mem_univ k) h0, prod_eq_zero (mem_univ k) hz]
  · rename_i total
    rw [det_apply]
    refine sum_eq_zero fun σ _ => ?_
    have miss : ∃ k, a (i (σ k)) ≠ b (j k) + 1 := by
      by_contra! good
      exact total ((sum_congr rfl (fun k _ => (good k).symm)).trans (rows σ))
    obtain ⟨k, hk⟩ := miss
    have h0 : first a b D (i (σ k)) (j k) = 0 := by simp [first, hk]
    simp only [submatrix_apply]
    rw [prod_eq_zero (mem_univ k) h0, smul_zero]

theorem inclusion (D : Matrix α β R)
    (up : ∀ x y, D x y ≠ 0 → b y + 1 ≤ a x) (r : ℕ) :
    minors r (first a b D) ≤ minors r D := by
  apply Ideal.span_le.mpr
  rintro _ ⟨i,j,rfl⟩
  rw [fixed_minor a b D up]
  split
  · exact Ideal.subset_span ⟨i,j,rfl⟩
  · exact Ideal.zero_mem _

/-- The opposite blocks of a folded differential. The common
ideal in the conclusion is supplied by complementary minors. -/
theorem to_square {r s : ℕ} (M : Matrix α (Fin r) R) (N : Matrix (Fin r) β R)
    (M' : Matrix β (Fin s) R) (N' : Matrix (Fin s) α R)
    (up : ∀ x y, (M*N) x y ≠ 0 → b y + 1 ≤ a x)
    (up' : ∀ x y, (M'*N') x y ≠ 0 → a y + 1 ≤ b x)
    (comp : cols N = rows M') (W : R) (e o : ℕ)
    (p : W^e ∈ minors r (first a b (M*N)))
    (q : W^o ∈ minors s (first b a (M'*N'))) :
    W^(e+o) ∈ (cols N)^2 * (cols N' * rows M) := by
  rw [← IdealFactor.square M N M' N' comp, pow_add]
  exact Ideal.mul_mem_mul (inclusion a b _ up r p) (inclusion b a _ up' s q)

#print axioms fixed_minor
#print axioms inclusion
#print axioms to_square
end Jones.HeightMinors
