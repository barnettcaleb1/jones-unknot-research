import Mathlib.RingTheory.Polynomial.Pochhammer
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Algebra.Ring.Commute

/-!
# Counting equal observations by taking finite differences

An additive observation L may include application to a fixed input,
comparison on two companions and extraction of a fixed coefficient.
When L kills (T-1)^i for i>j but sees i=j, the r-th iterate is
polynomial of degree j in r. No commutativity of the operator ring
is assumed. The filtration and the nonzero observation are inputs.
-/
namespace Jones.Unipotent
open Polynomial Finset
variable {F : Type*} [Field F] [CharZero F]

noncomputable def row (a : ℕ → F) (j : ℕ) : F[X] :=
  ∑ i ∈ range (j+1), C (a i / (i.factorial : F)) * descPochhammer F i

theorem eval_row (a : ℕ → F) (j r : ℕ) :
    (row a j).eval (r : F) = ∑ i ∈ range (j+1), (r.choose i : F) * a i := by
  rw [row, eval_finsetSum]
  refine sum_congr rfl ?_
  intro i _
  rw [eval_mul, eval_C, Nat.cast_choose_eq_descPochhammer_div,
      div_mul_eq_mul_div, div_mul_eq_mul_div, mul_comm (a i)]

theorem upper (a : ℕ → F) (j : ℕ) : (row a j).natDegree ≤ j := by
  apply natDegree_sum_le_of_forall_le
  intro i hi
  exact (natDegree_C_mul_le _ _).trans (by
    rw [descPochhammer_natDegree]
    exact Nat.le_of_lt_succ (mem_range.mp hi))

theorem top (a : ℕ → F) (j : ℕ) :
    (row a j).coeff j = a j / (j.factorial : F) := by
  have h : (descPochhammer F j).coeff j = 1 := by
    simpa only [descPochhammer_natDegree] using (monic_descPochhammer F j).coeff_natDegree
  rw [row, finsetSum_coeff, sum_range_succ, coeff_C_mul, h, mul_one]
  suffices (∑ i ∈ range j, (C (a i / (i.factorial : F)) * descPochhammer F i).coeff j) = 0 by
    rw [this, zero_add]
  refine sum_eq_zero ?_
  intro i hi
  apply coeff_eq_zero_of_natDegree_lt
  exact lt_of_le_of_lt (natDegree_C_mul_le _ _) (by
    rw [descPochhammer_natDegree]
    exact mem_range.mp hi)

theorem count {a : ℕ → F} {j : ℕ} (lead : a j ≠ 0) (E : Finset ℕ)
    (zero : ∀ r ∈ E, (∑ i ∈ range (j+1), (r.choose i : F) * a i) = 0) :
    E.card ≤ j := by
  classical
  by_contra! h
  have he : row a j = 0 := by
    apply eq_zero_of_natDegree_lt_card_of_eval_eq_zero' _ (E.image (Nat.cast : ℕ → F))
    · intro x hx
      obtain ⟨r, hr, rfl⟩ := mem_image.mp hx
      exact (eval_row a j r).trans (zero r hr)
    · rw [card_image_of_injective E Nat.cast_injective]
      exact (upper a j).trans_lt h
  have hc := top a j
  rw [he, coeff_zero] at hc
  exact (div_ne_zero lead (Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero j))) hc.symm

variable {R : Type*} [Ring R]

omit [CharZero F] in
theorem observe (T : R) (L : R →+ F) (j r : ℕ)
    (tail : ∀ i > j, L ((T-1)^i) = 0) :
    L (T^r) = ∑ i ∈ range (j+1), (r.choose i : F) * L ((T-1)^i) := by
  have key := (Commute.one_right (T-1)).add_pow r
  simp only [sub_add_cancel, one_pow, mul_one, ← nsmul_eq_mul'] at key
  rw [key, map_sum]
  simp only [map_nsmul]
  simp only [nsmul_eq_mul]
  rcases le_total r j with hr|hr
  · refine sum_subset (range_mono (Nat.succ_le_succ hr)) ?_
    intro i _ hi
    have hri : r < i := by simp only [mem_range] at hi; omega
    rw [Nat.choose_eq_zero_of_lt hri, Nat.cast_zero, zero_mul]
  · symm
    refine sum_subset (range_mono (Nat.succ_le_succ hr)) ?_
    intro i _ hi
    have hji : j < i := by simp only [mem_range] at hi; omega
    rw [tail i hji, mul_zero]

theorem agreements (T : R) (L : R →+ F) (j : ℕ)
    (lead : L ((T-1)^j) ≠ 0) (tail : ∀ i > j, L ((T-1)^i) = 0)
    (E : Finset ℕ) (zero : ∀ r ∈ E, L (T^r) = 0) :
    E.card ≤ j := by
  apply count (a := fun i => L ((T-1)^i)) lead
  intro r hr
  exact (observe T L j r tail).symm.trans (zero r hr)

#print axioms eval_row
#print axioms upper
#print axioms top
#print axioms count
#print axioms observe
#print axioms agreements
end Jones.Unipotent
