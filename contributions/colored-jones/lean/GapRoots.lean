import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Tactic.Ring

/-!
# Short arcs between residues with controlled denominators

The variables measuring lengths and the representatives of residues
are integers. The step along the cyclic group is the class of one.
The argument even works for a composite modulus.
-/

namespace Jones.GapRoots
variable {p : ℕ} {b : ZMod p} {a c i j e f H L w : ℤ}

/-- A short cyclic gap lifts without a change by a nonzero multiple of p. -/
theorem gap (hL : 0 ≤ L) (hw : 0 ≤ w) (ha : |a| ≤ H) (hc : |c| ≤ H)
    (h₁ : (L : ZMod p) * b = a) (h₂ : (L : ZMod p) * (b+w) = c)
    (hshort : L*w + 2*H < (p : ℤ)) :
    L*w = c-a := by
  have h : ((L*w : ℤ) : ZMod p) = ↑(c-a : ℤ) := by
    rw [Int.cast_mul,Int.cast_sub,← h₂,← h₁, mul_add,add_sub_cancel_left]
  have hd := (ZMod.intCast_eq_intCast_iff_dvd_sub _ _ p).mp h
  have hn := mul_nonneg hL hw
  rw [abs_le] at ha hc
  have hz := Int.eq_zero_of_dvd_of_natAbs_lt_natAbs hd (by omega)
  omega

/-- Every intermediate point admits the explicit representative a+L*i. -/
theorem interior (hL : 0 ≤ L) (ha : |a| ≤ H) (hc : |c| ≤ H)
    (h₁ : (L : ZMod p) * b = a) (h₂ : (L : ZMod p) * (b+w) = c)
    (hshort : L*w + 2*H < (p : ℤ)) (hi : 0 ≤ i) (hiw : i ≤ w) :
    (L : ZMod p) * (b+i) = ↑(a+L*i : ℤ) ∧ |a+L*i| ≤ H := by
  have hg := gap hL (hi.trans hiw) ha hc h₁ h₂ hshort
  have hmin := mul_nonneg hL hi
  have hmax := mul_le_mul_of_nonneg_left hiw hL
  constructor
  · rw [mul_add,h₁,Int.cast_add,Int.cast_mul]
  · rw [abs_le] at ha hc ⊢
    omega

/-- A collision of distinct slopes bounds the numerator with any shared
denominator divisible by the slope difference. -/
theorem collision (hL : 0 ≤ L) (hd : i-j ∣ L) (hne : i ≠ j)
    (hbound : |f-e| ≤ H) (h : (e : ZMod p) + i*b = f + j*b) :
    ∃ a : ℤ, (L : ZMod p) * b = a ∧ |a| ≤ L*H := by
  have hcol : (↑(i-j : ℤ) : ZMod p) * b = ↑(f-e : ℤ) := by
    rw [Int.cast_sub,Int.cast_sub,sub_mul]
    calc
      _ = ((e : ZMod p) + i*b) - j*b - e := by ring
      _ = _ := by rw [h]; ring
  obtain ⟨d, hmul⟩ := hd
  refine ⟨d*(f-e),?_,?_⟩
  · rw [hmul,Int.cast_mul,Int.cast_mul,mul_comm _ (d : ZMod p),mul_assoc,hcol]
  · have hd' : |d| ≤ L := by
      calc
        _ = 1 * |d| := (one_mul _).symm
        _ ≤ |i-j| * |d| :=
          mul_le_mul_of_nonneg_right (Int.one_le_abs (sub_ne_zero.mpr hne)) (abs_nonneg d)
        _ = L := by rw [← abs_mul,← hmul,abs_of_nonneg hL]
    rw [abs_mul]
    exact (mul_le_mul_of_nonneg_right hd' (abs_nonneg _)).trans
      (mul_le_mul_of_nonneg_left hbound hL)

/-- One denominator D! works at once for all slope differences bounded by D. -/
theorem factorial_collision (D : ℕ) (hd : (i-j).natAbs ≤ D) (hne : i ≠ j)
    (hbound : |f-e| ≤ H) (h : (e : ZMod p) + i*b = f + j*b) :
    ∃ a : ℤ, (↑(D.factorial : ℤ) : ZMod p) * b = a ∧ |a| ≤ (D.factorial : ℤ)*H := by
  have hdiv : i-j ∣ (D.factorial : ℤ) := by
    apply Int.natAbs_dvd_natAbs.mp
    rw [Int.natAbs_natCast]
    exact Nat.dvd_factorial (Int.natAbs_pos.mpr (sub_ne_zero.mpr hne)) hd
  exact collision (Int.natCast_nonneg _) hdiv hne hbound h

#print axioms gap
#print axioms interior
#print axioms collision
#print axioms factorial_collision
end Jones.GapRoots
