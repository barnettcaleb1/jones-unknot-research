import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Analysis.Complex.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Exponential bases for repeated branch closures

The input to the Jones comparison is a polynomial upper loss and the
two-channel evaluation at points approaching the circle maximum. The
Khovanov comparison takes a through count and bounds for the lengths
and the rational summand. The inputs are separate from the limit proofs.
-/

namespace Jones.BranchRate

open Filter Topology

/-- Multiply the reduced bracket pairing by the loop value. The two
eigenvalues of a stack multiply separately, so no division by a
potentially zero loop value is needed here. -/
theorem contraction {R : Type*} [CommRing R] (d a b α β : R) (m : ℕ) (r : R)
    (hr : a ^ m + d * r = (a + d * b) ^ m) :
    d * (d * (α * a ^ m + β * r) + α * r + β * a ^ m) =
      (d ^ 2 - 1) * α * a ^ m + (α + d * β) * (a + d * b) ^ m := by
  rw [← hr]
  ring

/-- Any fixed polynomial loss is absorbed by a strictly larger base. -/
theorem absorb {x y : ℝ} (hx : 0 < x) (hxy : x < y) (C : ℝ) (d : ℕ) :
    ∀ᶠ n : ℕ in atTop, C * (n : ℝ) ^ d * x ^ n < y ^ n := by
  have hl := tendsto_pow_const_div_const_pow_of_one_lt d
    (show 1 < y / x from (one_lt_div hx).mpr hxy)
  have h := (hl.const_mul C).eventually_lt_const (show C * 0 < 1 by simp)
  filter_upwards [h] with n hn
  change C * ((n : ℝ) ^ d / (y / x) ^ n) < 1 at hn
  rw [← mul_div_assoc, div_pow, div_div_eq_mul_div] at hn
  exact (div_lt_one (pow_pos (hx.trans hxy) n)).mp hn

/-- The lower bounds may come from different tests for different bases.
No single test is required to see the maximal base. -/
theorem rate {f : ℕ → ℝ} {M C : ℝ} {d : ℕ} (hM : 1 ≤ M)
    (hf : ∀ᶠ n in atTop, 1 ≤ f n)
    (hup : ∀ᶠ n in atTop, f n ≤ C * (n : ℝ) ^ d * M ^ n)
    (htests : ∀ x : ℝ, 1 ≤ x → x < M → ∃ b D : ℝ, x < b ∧
      ∀ᶠ n in atTop, b ^ n ≤ D * f n) :
    Tendsto (fun n : ℕ => (f n) ^ (n : ℝ)⁻¹) atTop (𝓝 M) := by
  apply tendsto_order.mpr
  constructor
  · intro x hx
    rcases lt_or_ge x 1 with h | h
    · filter_upwards [hf] with n hn
      exact h.trans_le (Real.one_le_rpow hn (by positivity))
    obtain ⟨b, D, xb, hb⟩ := htests x h hx
    have pos : 0 < x := zero_lt_one.trans_le h
    filter_upwards [hb, absorb pos xb (max D 0) 0, hf, eventually_gt_atTop 0]
      with n hn hu hlo hn0
    rw [pow_zero, mul_one] at hu
    have lt : x ^ n < f n := by
      by_contra! hle
      have := mul_le_mul (le_max_left D 0) hle (zero_le_one.trans hlo) (le_max_right D 0)
      exact (not_lt_of_ge (hn.trans this)) hu
    have hroot := Real.rpow_lt_rpow (pow_nonneg pos.le n) lt
      (show 0 < (n : ℝ)⁻¹ by positivity)
    rwa [Real.pow_rpow_inv_natCast pos.le hn0.ne'] at hroot
  · intro y hy
    have pos : 0 < M := zero_lt_one.trans_le hM
    filter_upwards [hup, absorb pos hy C d, hf, eventually_gt_atTop 0]
      with n hn hu hlo hn0
    have hroot := Real.rpow_lt_rpow (zero_le_one.trans hlo) (hn.trans_lt hu)
      (show 0 < (n : ℝ)⁻¹ by positivity)
    rwa [Real.pow_rpow_inv_natCast (pos.trans hy).le hn0.ne'] at hroot

/-- The term independent of the power and the fixed multiplier on the
left can both be absorbed into a constant. The multiplier may vary in
phase with the choice of normalization. -/
theorem twoChannel {f : ℕ → ℝ} {M C : ℝ} {d : ℕ} (hM : 1 ≤ M)
    (hf : ∀ᶠ n in atTop, 1 ≤ f n)
    (hup : ∀ᶠ n in atTop, f n ≤ C * (n : ℝ) ^ d * M ^ n)
    (htests : ∀ x : ℝ, 1 ≤ x → x < M →
      ∃ (z a b : ℂ) (u v : ℕ → ℂ) (B : ℝ), x < ‖z‖ ∧ a ≠ 0 ∧
        ∀ᶠ n in atTop, u n * v n = a * z ^ n + b ∧ ‖u n‖ ≤ B ∧ ‖v n‖ ≤ f n) :
    Tendsto (fun n : ℕ => (f n) ^ (n : ℝ)⁻¹) atTop (𝓝 M) := by
  refine rate hM hf hup ?_
  intro x hx hxm
  obtain ⟨z,a,b,u,v,B,hz,ha,ht⟩ := htests x hx hxm
  refine ⟨‖z‖, (B + ‖b‖) / ‖a‖, hz, ?_⟩
  filter_upwards [hf,ht] with n hn h
  obtain ⟨eq, hu, hv⟩ := h
  rw [div_mul_eq_mul_div, le_div_iff₀ (norm_pos_iff.mpr ha), mul_comm, ← norm_pow, ← norm_mul]
  calc
    ‖a * z ^ n‖ = ‖u n * v n - b‖ := by rw [eq, add_sub_cancel_right]
    _ ≤ ‖u n‖ * ‖v n‖ + ‖b‖ := by simpa only [norm_mul] using norm_sub_le (u n * v n) b
    _ ≤ B * f n + ‖b‖ * f n :=
      add_le_add (mul_le_mul hu hv (norm_nonneg _) ((norm_nonneg _).trans hu))
        (le_mul_of_one_le_right (norm_nonneg _) hn)
    _ = (B + ‖b‖) * f n := (add_mul _ _ _).symm

/-- Count the rational contribution separately. Only a linear bound on
the individual special lengths is needed. The count identity incorporates
the two through generators per special after removing the cone factor. -/
theorem through {f : ℕ → ℝ} {N q C : ℝ} (hN : 1 ≤ N) (hq : 1 ≤ q) (hC : 0 ≤ C)
    (hdata : ∀ᶠ n : ℕ in atTop, ∃ (s : Finset ℕ) (r : ℕ → ℝ) (b : ℝ),
      1 + 2 * (s.card : ℝ) = N ^ n ∧ 1 ≤ b ∧ b ≤ C * n ∧
      (∀ i ∈ s, 2 ≤ r i ∧ r i ≤ C * n) ∧ f n = q * (∑ i ∈ s, r i) + b) :
    Tendsto (fun n : ℕ => (f n) ^ (n : ℝ)⁻¹) atTop (𝓝 N) := by
  have hb : ∀ᶠ n : ℕ in atTop, N ^ n ≤ f n ∧ f n ≤ (q + 1) * C * (n : ℝ) ^ 1 * N ^ n := by
    filter_upwards [hdata] with n hn
    obtain ⟨s,r,b,hcount,hlo,hhi,hr,hf⟩ := hn
    have lo : (s.card : ℝ) * 2 ≤ ∑ i ∈ s, r i := by
      simpa using Finset.sum_le_sum (s := s) (f := fun _ => (2 : ℝ))
        (g := r) (fun i hi => (hr i hi).1)
    have hi : ∑ i ∈ s, r i ≤ (s.card : ℝ) * (C * n) := by
      simpa using Finset.sum_le_sum (s := s) (f := r) (g := fun _ => C * n)
        (fun i hi => (hr i hi).2)
    have card : (s.card : ℝ) ≤ N ^ n := by linarith [Nat.cast_nonneg (α := ℝ) s.card]
    have pow : 1 ≤ N ^ n := one_le_pow₀ hN
    rw [hf]
    constructor
    · have lq := le_mul_of_one_le_left ((by positivity : 0 ≤ (s.card : ℝ) * 2).trans lo) hq
      linarith
    · have u := hi.trans (mul_le_mul_of_nonneg_right card (by positivity))
      have v := hhi.trans (le_mul_of_one_le_left (by positivity) pow)
      rw [pow_one]
      linarith only [add_le_add (mul_le_mul_of_nonneg_left u (zero_le_one.trans hq)) v]
  refine rate hN (hb.mono fun n hn => (one_le_pow₀ hN).trans hn.1)
    (hb.mono fun n hn => hn.2) ?_
  intro x _ hx
  exact ⟨N, 1, hx, hb.mono fun n hn => by simpa only [one_mul] using hn.1⟩

#print axioms contraction
#print axioms absorb
#print axioms rate
#print axioms twoChannel
#print axioms through

end Jones.BranchRate
