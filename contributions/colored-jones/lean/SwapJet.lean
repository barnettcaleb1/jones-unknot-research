import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Ring.NegOnePow
import Mathlib.Data.Int.ModEq
import Mathlib.Tactic.Ring

/-!
# The signed row count at minus one

An index is a single basis vector, so repeated row degrees count with
multiplicity. We use the two integer coefficient equations obtained by
restricting the two-curve factorization to the axes at (1,1). The existence
of this factorization and the geometric hypotheses are separate inputs.
-/

namespace Jones.SwapJet

/-- Coefficient of z² in (1+z)^n for any integer exponent. -/
def second (n : ℤ) : ℤ := n * (n - 1) / 2

theorem twice_second (n : ℤ) : 2 * second n = n * (n - 1) := by
  exact Int.mul_ediv_cancel' (even_iff_two_dvd.mp (Int.even_mul_pred_self n))

theorem doubled (n : ℤ) : second (2*n) = 2 * second n + n^2 := by
  apply mul_left_cancel₀ (by decide : (2 : ℤ) ≠ 0)
  rw [twice_second, twice_second]
  ring

/-- The integral Taylor formula at z = -2, including negative n. -/
theorem taylor (n : ℤ) :
    (n.negOnePow : ℤ) ≡ 1 - 2*n + 4*second n [ZMOD 8] := by
  rw [show 4 * second n = 2 * (2 * second n) by ring, twice_second]
  apply Int.modEq_of_dvd
  rcases Int.even_or_odd' n with ⟨k, rfl | rfl⟩
  · refine ⟨k*(k-1), ?_⟩
    simp only [Int.negOnePow_two_mul, Units.val_one]
    ring
  · refine ⟨k^2, ?_⟩
    simp only [Int.negOnePow_two_mul_add_one, Units.val_neg, Units.val_one]
    ring

theorem signed_taylor (n : ℤ) :
    (1 : ℤ) ≡ (n.negOnePow : ℤ) - 2*((n.negOnePow : ℤ)*n) +
      4*((n.negOnePow : ℤ)*second n) [ZMOD 8] := by
  have eq : (n.negOnePow : ℤ)*(n.negOnePow : ℤ) = 1 := by
    rw [← Units.val_mul, Int.units_mul_self, Units.val_one]
  have h := (taylor n).mul_left (n.negOnePow : ℤ)
  rw [eq] at h
  convert h using 1
  ring

variable {ι : Type*} [Fintype ι] (row : ι → ℤ)

def mass : ℤ := ∑ i, ((row i).negOnePow : ℤ)
def slope : ℤ := ∑ i, ((row i).negOnePow : ℤ) * row i
def quadratic : ℤ := ∑ i, ((row i).negOnePow : ℤ) * second (row i)

/-- The coefficient of z² left after subtracting (1+z)^m, with m the slope. -/
def defect : ℤ := quadratic row - second (slope row)

/-- The square of the row polynomial has twice the defect. -/
theorem square_defect (unit : mass row = 1) :
    mass row * quadratic row + slope row ^ 2 + quadratic row * mass row -
        second (2 * slope row) = 2 * defect row := by
  rw [unit, doubled]
  unfold defect
  ring

theorem rank_taylor (unit : mass row = 1) :
    (Fintype.card ι : ℤ) ≡ ((slope row).negOnePow : ℤ) +
       4 * defect row [ZMOD 8] := by
  have h : (∑ _i : ι, (1 : ℤ)) ≡
      ∑ i, (((row i).negOnePow : ℤ) - 2*(((row i).negOnePow : ℤ)*row i) +
        4*(((row i).negOnePow : ℤ)*second (row i))) [ZMOD 8] := by
    apply Int.modEq_of_dvd
    rw [← Finset.sum_sub_distrib]
    exact Finset.dvd_sum (fun i _ => (signed_taylor (row i)).dvd)
  rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, mul_one,
    Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum, ← Finset.mul_sum] at h
  change (Fintype.card ι : ℤ) ≡ mass row - 2*slope row +
    4*quadratic row [ZMOD 8] at h
  rw [unit] at h
  apply h.trans
  rw [defect, mul_sub, ← add_sub_assoc]
  unfold Int.ModEq
  have ht := taylor (slope row)
  unfold Int.ModEq at ht
  omega

/-- In the application G is the value of the residual polynomial at (1,1)
and c is the quadratic coefficient at the Jones specialization. -/
theorem uniform (s l G c : ℤ) (unit : mass row = 1)
    (ht : c = 2*s*l*G)
    (hx : (2*s-1)*(2*l-1)*G = 2*defect row) :
    ∃ D : ℤ, G = 2*D ∧ c = 4*s*l*D ∧
      (Fintype.card ι : ℤ) ≡ ((slope row).negOnePow : ℤ) + 4*D [ZMOD 8] := by
  let D := defect row - (2*s*l-s-l)*G
  have hg : G = 2*D := by
    unfold D
    rw [mul_sub, ← hx]
    ring
  refine ⟨D, hg, ?_, (rank_taylor row unit).trans ?_⟩
  · rw [ht, hg]
    ring
  · apply Int.modEq_of_dvd
    refine ⟨-(2*s*l-s-l)*D, ?_⟩
    calc
      _ = -4*(2*s*l-s-l)*G := by unfold D; ring
      _ = _ := by rw [hg]; ring

theorem zero_jet (s l G : ℤ) (hs : 0 < s) (hl : 0 < l) (unit : mass row = 1)
    (ht : 0 = 2*s*l*G)
    (hx : (2*s-1)*(2*l-1)*G = 2*defect row) :
    (Fintype.card ι : ℤ) ≡ ((slope row).negOnePow : ℤ) [ZMOD 8] := by
  obtain ⟨D, _, eq, hd⟩ := uniform row s l G 0 unit ht hx
  have h : D = 0 := (mul_eq_zero.mp eq.symm).resolve_left
    (mul_ne_zero (mul_ne_zero (by decide) hs.ne') hl.ne')
  simpa only [h, mul_zero, add_zero] using hd

#print axioms twice_second
#print axioms doubled
#print axioms taylor
#print axioms signed_taylor
#print axioms square_defect
#print axioms rank_taylor
#print axioms uniform
#print axioms zero_jet

end Jones.SwapJet
