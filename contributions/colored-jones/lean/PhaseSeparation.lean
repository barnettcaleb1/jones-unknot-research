import Mathlib.Analysis.Complex.Basic
import Mathlib.Tactic.Ring

/-!
# Frequency isolation for limiting amplitudes

A single unit frequency isolated from a finite set of others survives
in the limit. No global distinctness or periodicity hypothesis is needed.
-/
namespace Jones.PhaseSeparation
open Filter Topology

theorem isolated {ι : Type*} (s : Finset ι) (z : ℂ) (hz : ‖z‖ = 1)
    (w : ι → ℂ) (sep : ∀ i ∈ s, z ≠ w i)
    (a : ℂ) (c : ι → ℂ)
    (van : Tendsto (fun n : ℕ => a * z ^ n + ∑ i ∈ s, c i * w i ^ n) atTop (𝓝 0)) :
    a = 0 := by
  classical
  induction s using Finset.induction_on generalizing a c with
  | empty =>
    have h : Tendsto (fun _ : ℕ => ‖a‖) atTop (𝓝 (0 : ℝ)) := by
      simpa [norm_mul, norm_pow, hz] using van.norm
    exact norm_eq_zero.mp (tendsto_nhds_unique tendsto_const_nhds h)
  | @insert j s hj ih =>
    have h : Tendsto (fun n : ℕ => a * (z - w j) * z ^ n +
        ∑ i ∈ s, c i * (w i - w j) * w i ^ n) atTop (𝓝 0) := by
      have h' := (van.comp (tendsto_add_atTop_nat 1)).sub (van.mul_const (w j))
      rw [zero_mul, sub_zero] at h'
      refine h'.congr fun n => ?_
      simp only [Function.comp_apply, Finset.sum_insert hj, pow_succ]
      have eq : (∑ i ∈ s, c i * w i ^ n * w i) - (∑ i ∈ s, c i * w i ^ n) * w j =
          ∑ i ∈ s, c i * (w i - w j) * w i ^ n := by
        rw [Finset.sum_mul, ← Finset.sum_sub_distrib]
        exact Finset.sum_congr rfl fun i _ => by ring
      simp only [← mul_assoc] at eq ⊢
      rw [← eq]
      ring
    have step := ih (fun i hi => sep i (Finset.mem_insert_of_mem hi)) _ _ h
    exact (mul_eq_zero.mp step).resolve_right (sub_ne_zero.mpr (sep j (by simp)))

/-- A shift by d toggles the sign of the second packet. -/
theorem half_turn {a b c : ℂ} {d : ℕ} (hb : b ^ d = -1) (r : ℕ)
    (van : Tendsto (fun n : ℕ => a + c * b ^ (r + d * n)) atTop (𝓝 0)) :
    a = 0 := by
  apply isolated ({()} : Finset Unit) 1 (by simp) (fun _ => -1)
      (by intro i hi; norm_num) a (fun _ => c * b ^ r)
  simpa [pow_add, pow_mul, hb, mul_assoc] using van

#print axioms isolated
#print axioms half_turn
end Jones.PhaseSeparation
