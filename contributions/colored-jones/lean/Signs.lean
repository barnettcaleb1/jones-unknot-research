import Mathlib.Algebra.Polynomial.Div
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# Integral factors at paired arguments

Root hypotheses are supplied by the application. All divisions below are
exact over the integers, including in the presence of the common prime 2.
-/
namespace Jones.Signs
open Polynomial

private theorem append {p f : ℤ[X]} {x : ℤ} (hf : f ∣ p) (hp : p.eval x = 0)
    (hx : f.eval x ≠ 0) : f * (X - C x) ∣ p := by
  obtain ⟨r, rfl⟩ := hf
  rw [eval_mul] at hp
  have hr : X - C x ∣ r := dvd_iff_isRoot.mpr (eq_zero_of_ne_zero_of_mul_left_eq_zero hx hp)
  exact mul_dvd_mul_left _ hr

noncomputable def f : ℤ[X] := X * (X - 1) * (X - 3) * (X + 3)

theorem four_roots {p : ℤ[X]} (h0 : p.eval 0 = 0) (h1 : p.eval 1 = 0)
    (hp : p.eval 3 = 0) (hm : p.eval (-3) = 0) : f ∣ p := by
  have h : X ∣ p := by simpa using (dvd_iff_isRoot.mpr h0)
  have h' := append h h1 (by norm_num)
  have h'' := append h' hp (by norm_num)
  simpa [f] using append h'' hm (by norm_num)

theorem two_roots {p : ℤ[X]} (hp : p.eval 2 = 0) (hm : p.eval (-2) = 0) :
    X^2 - 4 ∣ p := by
  have h : X - C (2 : ℤ) ∣ p := dvd_iff_isRoot.mpr hp
  have e : (X - C (2 : ℤ)) * (X - C (-2 : ℤ)) = X^2 - 4 := by norm_num; ring
  rw [← e]
  exact append h hm (by norm_num)

theorem pair_mod_four (q : ℤ[X]) : (4 : ℤ) ∣ q.eval 2 - q.eval (-2) := by
  simpa using sub_dvd_eval_sub 2 (-2) q

theorem values : f.eval 2 = -10 ∧ f.eval (-2) = -30 := by
  norm_num [f]

/-- The normalized evaluations agree modulo four. -/
theorem residues {p : ℤ[X]} (h0 : p.eval 0 = 0) (h1 : p.eval 1 = 0)
    (hp : p.eval 3 = 0) (hm : p.eval (-3) = 0) :
    ∃ u v : ℤ, p.eval 2 = -10*u ∧ p.eval (-2) = -30*v ∧ 4 ∣ u - v := by
  obtain ⟨q, rfl⟩ := four_roots h0 h1 hp hm
  refine ⟨q.eval 2, q.eval (-2), ?_, ?_, pair_mod_four q⟩
  · rw [eval_mul, values.1]
  · rw [eval_mul, values.2]

theorem paired {p : ℤ[X]} (h0 : p.eval 0 = 0) (h1 : p.eval 1 = 0)
    (hp : p.eval 3 = 0) (hm : p.eval (-3) = 0) :
    120 ∣ p.eval (-2) - 3*p.eval 2 := by
  obtain ⟨u, v, h, h', k, hk⟩ := residues h0 h1 hp hm
  refine ⟨k, ?_⟩
  rw [h, h', show -30*v - 3*(-10*u) = 30*(u-v) by ring, hk]
  ring

theorem seed_factor {R : Type*} [CommRing R] (x : R) :
    2*4*(x - 1)^2 - 3*2*4*(x - 1) = 8*(x - 1)*(x - 4) := by
  ring

theorem seed_nine : 2*4*((9 : ℤ) - 1)^2 - 3*2*4*(9 - 1) = 320 := by
  rw [seed_factor]
  decide

#print axioms four_roots
#print axioms two_roots
#print axioms pair_mod_four
#print axioms values
#print axioms residues
#print axioms paired
#print axioms seed_factor
#print axioms seed_nine
end Jones.Signs
