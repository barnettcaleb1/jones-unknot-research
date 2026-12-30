import Mathlib.Algebra.Field.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.LinearCombination

/-!
# Filtration and phase arithmetic in the affine weight action

The geometry supplies the character congruences and the signed swap.
-/
namespace Jones.OrbitPhase

/-- The swap interchanges d(d-1)/2 pairs and negates o odd diagonal entries. -/
theorem swap_exponent (d o : ℕ) (sd : d = 2*o+1) :
    d*(d-1)/2 + o = 2*(o*(o+1)) := by
  rw [sd, Nat.add_sub_cancel, show (2*o+1)*(2*o) = 2*((2*o+1)*o) by ring]
  rw [Nat.mul_div_cancel_left _ (by decide : 0 < 2)]
  ring

variable {k : Type*} [Field k]

theorem swap_sign (d o : ℕ) (sd : d = 2*o+1) :
    (-1 : k)^(d*(d-1)/2 + o) = 1 := by
  rw [swap_exponent d o sd, pow_mul]
  simp

/-- A generator of even order Q-1 acts halfway around the cycle by -1. -/
theorem half_turn (c : k) (Q s : ℤ) (half : 2*s = Q-1)
    (period : c^(Q-1) = 1) (proper : c^s ≠ 1) : c^s = -1 := by
  have h : (c^s - 1)*(c^s + 1) = 0 := by
    rw [show (c^s - 1)*(c^s + 1) = (c^s)^2 - 1 by ring,
      ← zpow_natCast, ← zpow_mul, show s*(↑(2 : ℕ) : ℤ) = Q-1 by omega, period, sub_self]
  exact eq_neg_of_add_eq_zero_left ((mul_eq_zero.mp h).resolve_left (sub_ne_zero.mpr proper))

/-- A dilation cycles the Q-1 nonzero positions. For a constant word of
degree L, its Koszul sign and the Q copies of the quantum multiplier
give a single shifted character. -/
theorem diagonal_phase (c : k) (hc : c ≠ 0) (Q s a L : ℤ) (half : 2*s = Q-1)
    (period : c^(Q-1) = 1) (proper : c^s ≠ 1) :
    (-1 : k)^((Q-2)*L) * c^(Q*a) = c^(a+s*L) := by
  rw [← half_turn c Q s half period proper, ← zpow_mul, ← zpow_add₀ hc]
  have step : s*((Q-2)*L)+Q*a = (a+s*L)+(Q-1)*((s-1)*L+a) := by
    linear_combination -L * half
  rw [step, zpow_add₀ hc, zpow_mul c (Q-1), period, one_zpow, mul_one]

/-- On odd fields, the shift cancels modulo twice the period in height. -/
theorem height (Q s a b L : ℤ) (half : 2*s = Q-1)
    (phase : Q-1 ∣ b-(a+s*L)) :
    2*(Q-1) ∣ (Q*L+2*b)-(L+2*a) := by
  obtain ⟨t, ht⟩ := phase
  refine ⟨L+t, ?_⟩
  linear_combination 2 * ht + L * half

/-- Strict filtration decrease and a nonzero integer representative in
[1,Q-1] force at least that much decrease, even for the trivial character. -/
theorem drop (Q a b j : ℤ) (pos : 0 < j) (bound : j ≤ Q-1)
    (strict : b < a) (phase : Q-1 ∣ (a-b)-j) : j ≤ a-b := by
  obtain ⟨t, ht⟩ := phase
  by_cases h : 0 ≤ t
  · have := mul_nonneg (show 0 ≤ Q-1 by omega) h
    omega
  · have := mul_le_mul_of_nonneg_left (show t ≤ -1 by omega)
      (show 0 ≤ Q-1 by omega)
    rw [mul_neg_one] at this
    omega

#print axioms swap_exponent
#print axioms swap_sign
#print axioms half_turn
#print axioms diagonal_phase
#print axioms height
#print axioms drop

end Jones.OrbitPhase
