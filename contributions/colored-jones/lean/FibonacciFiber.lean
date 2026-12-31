import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
# A separation estimate for six marked ends

The bidisk supplies a sharper bound than the sphere alone on the
sum of the absolute negative coordinates. Small and large changes
of star can then be treated separately.
-/

namespace Jones.FibonacciFiber

/-- The pole bound on a pair surface, after shifting to the required node.
The positive coordinate of the original vector contributes S. -/
theorem marked_shift {X a S R C z k : ℝ}
    (ha : 4.422 ≤ a) (hS' : S ≤ 2.619)
    (hr : 0 < R) (hc : 0 < C) (hC : C^2 ≤ 2.619)
    (norm : R^2 = a^2 - S^2 + 1)
    (hz : 1 ≤ z) (hk : 2*z*k = z^2 + 1)
    (miss : (a-S)*z ≤ R*C) (star : X ≤ 1.619*(R*C*k)) :
    X < 4*a := by
  have h : 0 ≤ (R*C - (a-S)*z) * (R*C*z - (a-S)) := by
    apply mul_nonneg (sub_nonneg.mpr miss)
    have h' := mul_le_mul_of_nonneg_left hz (mul_pos hr hc).le
    nlinarith only [h', miss, mul_nonneg (show 0 ≤ a-S by linarith)
      (sub_nonneg.mpr hz)]
  have h1 : 2*(a-S)*(R*C*k) ≤ R^2*C^2+(a-S)^2 := by
    apply le_of_mul_le_mul_left _ (by linarith : 0 < z)
    linarith only [h, congrArg (fun x : ℝ => x*((a-S)*(R*C))) hk]
  have h2 : R^2 ≤ (a-S)*(a+S+0.555) := by linarith
  have h3 : 2*(R*C*k) ≤ 2.619*(a+S+0.555)+(a-S) := by
    apply le_of_mul_le_mul_left _ (show 0 < a-S by linarith)
    linarith only [h1, h2, mul_le_mul_of_nonneg_left hC (sq_nonneg R)]
  linarith only [h3, star, ha, hS']

/-- At an upper star with three nonzero transverse coordinates, sort
their absolute ratios with t largest. The first inequality is the
sphere bound. The final one comes from the neighboring cut. -/
theorem upper_star {t b c : ℝ}
    (hb : 0 ≤ b) (hc : 0 ≤ c) (htb : b ≤ t) (htc : c ≤ t)
    (hs : t^2 + b^2 + c^2 ≤ 1) (hl : 0.978 ≤ t^2 + b^2 + c^2)
    (cut : (b+c)^2 ≤ 2.619 + 1.619*t^2 - 3.914*t) :
    t+b+c < 1.54 := by
  have ht : 0 ≤ t := hb.trans htb
  have ht' : t ≤ 1 := by nlinarith
  have hmin : 0.57 ≤ t := by
    by_contra! hn
    nlinarith only [hl, hb, hc, ht, htb, htc, hn]
  suffices h : (b+c)^2 < (1.54-t)^2 by
    by_contra! no
    nlinarith only [h, no, ht', hb, hc]
  by_cases ht0 : t ≤ 0.9
  · linarith only [cut, hmin, ht0, mul_nonneg
      (sub_nonneg.mpr hmin) (sub_nonneg.mpr ht0)]
  · push Not at ht0
    linarith only [hs, sq_nonneg (b-c), ht0, sq_nonneg (t-0.9)]

/-- A star which could improve or tie the given position lies in
the explicit arithmetic window. The motion itself is arbitrary. -/
theorem three_directions {X t b c : ℝ}
    (hx : 0 < X) (hx' : 46 ≤ X^2)
    (hb : 0 ≤ b) (hc : 0 ≤ c) (htb : b ≤ t) (htc : c ≤ t)
    (norm : X^2*(1-(t^2+b^2+c^2)) = 1)
    (cut : (b+c)^2 ≤ 2.619 + 1.619*t^2 - 3.914*t)
    (small : X*(1-0.598*(t+b+c)) ≤ 1) : X < 12.7 := by
  have hs : t^2+b^2+c^2 ≤ 1 := by
    apply le_of_mul_le_mul_left _ (by linarith : 0 < X^2)
    linarith only [norm]
  have hl : 0.978 ≤ t^2+b^2+c^2 := by
    apply le_of_mul_le_mul_left _ (by linarith : 0 < X^2)
    linarith only [norm,hx']
  have h := mul_lt_mul_of_pos_left (upper_star hb hc htb htc hs hl cut) hx
  linarith only [small,h]

/-- A change of star with at most two nonzero coordinates
cannot improve the marked value outside a smaller window. -/
theorem two_directions {X a b : ℝ}
    (hx : 0 < X) (norm : a^2+b^2 = X^2-1)
    (small : X - 0.598*(a+b) ≤ 1) : X < 6.6 := by
  by_contra! hn
  have h : a+b ≤ 1.415*X := by nlinarith [sq_nonneg (a-b)]
  linarith

#print axioms marked_shift
#print axioms upper_star
#print axioms three_directions
#print axioms two_directions

end Jones.FibonacciFiber
