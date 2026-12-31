import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Unit offset of an affine reflection

The geometric bound and the one-axis shift tests are inputs. The
inequalities below use the two successive estimates for the distances
in the large-height branch. The algebraic identity gives the second
application of the bound after shifting both axes.
-/

namespace Jones.MirrorReturn

theorem factor {K : Type*} [CommRing K] (a b c t : K) :
    a*b + (1+a+b+t)*(c-a-b) =
    (c-a)*(c-b) + (1+t-(c-a-b))*(c-a-b) := by ring

theorem two_pass (h D gap : ℝ) (hh : h ≤ 64/1000)
    (upper : gap ≤ 242/100*h) (first : 59/100*D ≤ gap)
    (second : D ≤ 264/1000 → 117/100*D ≤ gap) :
    D ≤ 21/10*h := by
  have d : D ≤ 264/1000 := by linarith
  linarith [second d]

/-- A nonzero residual would have modulus at least one lattice spacing. -/
theorem residual {e h d f m : ℝ} (ep : 0 < e) (es : e ≤ 1/20)
    (hs : h ≤ 128/100*e)
    (dp : 0 ≤ d) (fp : 0 ≤ f)
    (gap : ℝ) (upper : gap ≤ 242/100*h) (first : 59/100*(d+f) ≤ gap)
    (second : d+f ≤ 264/1000 → 117/100*(d+f) ≤ gap)
    (center : m ≤ d+f+19/10*h)
    (lattice : m ≠ 0 → e ≤ m)
    (strict : m ≠ 0 → m*(1-e-2*m) < d*f) : m = 0 := by
  by_contra n
  have len := two_pass h (d+f) gap (by linarith) upper first second
  have hn : h ≤ 64/1000 := by linarith
  have mn := lattice n
  have bound : 2/5*e ≤ m*(1-e-2*m) := by
    have : 2/5 ≤ 1-e-2*m := by linarith
    nlinarith only [mn, mul_le_mul_of_nonneg_left this (by linarith : 0 ≤ m)]
  have df : 4*(d*f) ≤ (d+f)^2 := by nlinarith [sq_nonneg (d-f)]
  have sm : (d+f)^2 ≤ (3*e)^2 := by
    have l : d+f ≤ 3*e := by linarith
    nlinarith [mul_nonneg (sub_nonneg.mpr l) (by linarith : 0 ≤ 3*e+(d+f))]
  nlinarith only [strict n, bound, df, sm, mul_le_mul_of_nonneg_left es ep.le, ep]

/-- The graph equation and its conjugate force the two units to be inverses. -/
theorem align {K : Type*} [CommRing K] (a b A B r R : K)
    (ha : a*A = 1) (hb : b*B = 1)
    (g : r+a+b+1+a*b*R = 0) (j : R+A+B+1+A*B*r = 0) :
    a*b = 1 := by
  have w : a*b*(R+A+B+1+A*B*r) - (r+a+b+1+a*b*R) =
      a*b-1 + (a*A-1)*(b+r) + (b*B-1)*(a+a*A*r) := by ring
  rw [g, j, ha, hb] at w
  simpa [sub_eq_zero] using w.symm

end Jones.MirrorReturn

#print axioms Jones.MirrorReturn.factor
#print axioms Jones.MirrorReturn.two_pass
#print axioms Jones.MirrorReturn.residual
#print axioms Jones.MirrorReturn.align
