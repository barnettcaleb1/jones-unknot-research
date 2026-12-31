import Mathlib.Analysis.Complex.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Nonexistence of an incident direction on a null line

After normalizing r = 1, use conjugates a,b,c of the first, second
and last entries of the proposed normal. The geometric hypothesis on
allowed directions is the strict strip inequality of the preceding section.
-/
namespace Jones.EscapeCone

private theorem shift (a : ℂ) :
    ‖a+3‖^2 = ‖a‖^2 + 6*a.re + 9 := by
  rw [← Complex.normSq_eq_norm_sq, ← Complex.normSq_eq_norm_sq]
  simp [Complex.normSq_apply]
  ring

theorem far (a b : ℂ) (small : ‖a*b‖ < 1) :
    4 < ‖a+3‖^2 + ‖b+3‖^2 := by
  have h (w : ℂ) (l : ‖w‖ < 1) : 2 < ‖w+3‖ := by
    have tr := norm_sub_le (w+3) w
    rw [add_sub_cancel_left] at tr
    have n3 : ‖(3 : ℂ)‖ = 3 := by norm_num
    linarith
  rw [norm_mul] at small
  by_cases ha : ‖a‖ < 1
  · nlinarith [h a ha, sq_nonneg ‖b+3‖]
  have hb : ‖b‖ < 1 := by
    by_contra! bad
    nlinarith
  nlinarith [h b hb, sq_nonneg ‖a+3‖]

/-- Real part of the pairing against (-3,-3,-8-u,-9-u) in the
chosen order, where Re(u) = 1/2. -/
theorem distance (a b c u : ℂ) (re : 2*u.re = 1)
    (null : ‖a‖^2 + ‖b‖^2 + 2*c.re + 1 = 0) :
    -2 * (-3*a - 3*b - 8 - u + c).re = ‖a+3‖^2 + ‖b+3‖^2 := by
  rw [shift,shift]
  simp
  linarith

/-- With q = 4m(u-v), m nonzero, no allowed direction with r nonzero
is orthogonal to the constructed column. -/
theorem escape (a b c u q : ℂ) (re : 2*u.re = 1)
    (large : 6 ≤ ‖q‖) (null : ‖a‖^2 + ‖b‖^2 + 2*c.re + 1 = 0)
    (small : ‖a*b‖ < 1) :
    a+b+1 + q * (-3*a - 3*b - 8 - u + c) ≠ 0 := by
  intro orth
  let p := -3*a - 3*b - 8 - u + c
  have eq : q*p = -(a+b+1) := by
    exact eq_neg_of_add_eq_zero_right orth
  have low : 3 * (‖a+3‖^2 + ‖b+3‖^2) ≤ ‖q*p‖ := by
    rw [norm_mul, ← distance a b c u re null]
    have hh : -p.re ≤ ‖p‖ :=
      (neg_le_abs _).trans (Complex.abs_re_le_norm p)
    change 3 * (-2 * p.re) ≤ ‖q‖ * ‖p‖
    nlinarith [norm_nonneg p]
  have up : ‖a+b+1‖ ≤ ‖a+3‖ + ‖b+3‖ + 5 := by
    have id : a+b+1 = (a+3)+(b+3)-5 := by ring
    rw [id]
    have n5 : ‖(5 : ℂ)‖ = 5 := by norm_num
    linarith [norm_sub_le ((a+3)+(b+3)) (5 : ℂ), norm_add_le (a+3) (b+3)]
  rw [eq,norm_neg] at low
  nlinarith [far a b small, sq_nonneg (‖a+3‖-1), sq_nonneg (‖b+3‖-1)]

#print axioms far
#print axioms distance
#print axioms escape
end Jones.EscapeCone
