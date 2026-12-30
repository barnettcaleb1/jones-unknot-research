import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
# Six Fibonacci labels and a single vanishing channel

Real estimates in the distance convention cosh(d) = |pairing| on unit lines.
The triangle tilings, the two closest corners and the nonintersection
inequality for a bidisk are geometric inputs.
-/

namespace Jones.FibonacciCut

/-- The near root is the only possible one below 1. -/
theorem near_root {t d k : ℝ} (ht : t ≤ 1) (hd : 0 < d)
    (hk : 1 + d^2 < k*d) (h : k*t ≤ 1 + t^2) : t < d := by
  by_contra! hc
  have h1 : 0 < (k - d - 1) * d := by nlinarith
  have h2 : 0 < k - d - 1 := by
    by_contra! hn
    exact (not_lt_of_ge (mul_nonpos_of_nonpos_of_nonneg hn hd.le)) h1
  linarith only [hk, h, mul_nonneg (sub_nonneg.mpr hc) (sub_nonneg.mpr ht),
    mul_nonneg h2.le (sub_nonneg.mpr hc)]

/-- A two-axis corner in the five-marked component. X is the squared cosh. -/
theorem corner_bound {u v X : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v)
    (hu' : u ≤ 1) (hv' : v ≤ 1)
    (nu : 2.419*u ≤ 1+u^2) (nv : 2.419*v ≤ 1+v^2)
    (hx : 0 ≤ X) (norm : X*(1-u^2-v^2) = 1) : X < 2.4 := by
  have a := near_root (d := 0.54) hu' (by norm_num) (by norm_num) nu
  have b := near_root (d := 0.54) hv' (by norm_num) (by norm_num) nv
  have h : 0.4168 < 1-u^2-v^2 := by nlinarith
  linarith only [norm, mul_le_mul_of_nonneg_left h.le hx]

/-- Shift from the foot on the cut line to the required marked point.
Here c and k are coshes and s is exp of the shift distance. -/
theorem foot_bound {a R c s k : ℝ} (hr : 0 < R) (ha : R ≤ a)
    (_hc : 0 ≤ c) (hs : 1 ≤ s) (hh : a*s ≤ R*c)
    (hk : 2*s*k = s^2+1) : 2*(R*c*k) ≤ R*(c^2+1) := by
  have hsc : s ≤ c := by
    apply le_of_mul_le_mul_left _ hr
    exact (mul_le_mul_of_nonneg_right ha (by linarith : 0 ≤ s)).trans hh
  have h1 : 0 ≤ (c-s)*(c*s-1) :=
    mul_nonneg (by linarith) (by nlinarith)
  have h2 : 2*c*k ≤ c^2+1 := by
    apply le_of_mul_le_mul_left _ (by linarith : 0 < s)
    linarith only [h1, congrArg (fun x : ℝ => x*c) hk]
  linarith only [mul_le_mul_of_nonneg_left h2 hr.le]

/-- Lower bound at a minimizing three-pair corner. Pairings are in units
of the previous coefficient. -/
theorem coordinate_lower {t R c s k X u v : ℝ}
    (hu : 0 ≤ u) (hv : 0 ≤ v) (hu' : u ≤ 1) (hv' : v ≤ 1)
    (nu : 2.419*u ≤ 1+u^2) (nv : 2.419*v ≤ 1+v^2)
    (hx : 0 ≤ X) (norm : X*(1-u^2-v^2) = 1)
    (hd : c^2 ≤ 1 + 1.62*X)
    (hr : 0 < R) (ha : R ≤ t) (hc : 0 ≤ c) (hs : 1 ≤ s)
    (hh : t*s ≤ R*c) (hk : 2*s*k = s^2+1)
    (hmin : 1 ≤ 1.62*(R*c*k)) : 0.2 < t := by
  have h := corner_bound hu hv hu' hv' nu nv hx norm
  have h1 := foot_bound hr ha hc hs hh hk
  have h2 : c^2 < 5 := by linarith
  have h3 := mul_lt_mul_of_pos_left h2 hr
  linarith only [h1,h3,hmin,hr,ha]

/-- The necessary bidisk inequality contradicts the norm and the two
lower bounds, taking t at the largest of the three coordinates. -/
theorem bidisk_contradiction {t b c : ℝ} (hb : 0.2 < b) (hc : 0.2 < c)
    (htb : b ≤ t) (htc : c ≤ t) (ht : t ≤ 1)
    (adjacent : 2.058*t ≤ 1+t^2)
    (norm : 1 < t^2+b^2+c^2)
    (avoid : (b+c)^2 ≤ 2.62+1.62*t^2-3.91*t) : False := by
  have h8 := near_root (d := 0.8) ht (by norm_num) (by norm_num) adjacent
  have h5 : 0.57 ≤ t := by
    by_contra! hn
    nlinarith only [hn, htb, htc, hb, hc, norm]
  have h1 : 2*b*c < 0.49-0.34*t := by
    linarith only [norm, avoid, h5, h8, mul_nonneg
      (sub_nonneg.mpr h5) (sub_nonneg.mpr h8.le)]
  have h2 : (0.49-0.34*t)^2 < 0.16*(0.96-t^2) := by
    linarith only [h5, h8, mul_nonneg
      (sub_nonneg.mpr h5) (sub_nonneg.mpr h8.le)]
  have h3 : (2*b*c)^2 < (0.49-0.34*t)^2 := by
    have hp := mul_pos (mul_pos (by norm_num : (0:ℝ) < 2) (by linarith only [hb] : 0 < b)) (by linarith only [hc] : 0 < c)
    simp only [pow_two]
    exact mul_self_lt_mul_self hp.le h1
  have h4 : 0 ≤ (b^2-0.04)*(c^2-0.04) :=
    mul_nonneg (by nlinarith only [hb]) (by nlinarith only [hc])
  linarith only [h2, h3, h4, norm]

#print axioms near_root
#print axioms corner_bound
#print axioms foot_bound
#print axioms coordinate_lower
#print axioms bidisk_contradiction

end Jones.FibonacciCut
