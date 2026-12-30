import Mathlib.Algebra.Polynomial.Taylor
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Tactic.Ring

/-!
# Exponential polynomials on a positive tail

Subtract k times an identity from its translate by one. At base k
the polynomial loses a degree. The other bases keep their leading
coefficient up to a nonzero factor. Induct on the sum of lengths.
-/
namespace Jones.Variations
open Polynomial Finset

variable {F ι : Type*} [Field F] [Fintype ι]

noncomputable def step (k a : F) (p : F[X]) := C k * taylor 1 p - C a * p

private theorem top (k a : F) (p : F[X]) :
    (step k a p).coeff p.natDegree = (k - a) * p.leadingCoeff := by
  rw [step, coeff_sub, coeff_C_mul, coeff_C_mul, coeff_taylor_natDegree,
    coeff_natDegree, sub_mul]

private noncomputable def weight (p : F[X]) : ℕ := by
  classical
  exact if p = 0 then 0 else p.natDegree + 1

private theorem degree_bound (k a : F) (p : F[X]) :
    (step k a p).natDegree ≤ p.natDegree := by
  apply (natDegree_sub_le _ _).trans
  exact max_le ((natDegree_C_mul_le _ _).trans_eq (natDegree_taylor p 1))
    (natDegree_C_mul_le _ _)

private theorem weak (k a : F) (p : F[X]) :
    weight (step k a p) ≤ weight p := by
  classical
  by_cases hp : p = 0
  · simp [hp, step, weight]
  by_cases hq : step k a p = 0
  · simp [hq, weight]
  simp [weight, hq, hp, degree_bound]

private theorem strict (k : F) (p : F[X]) (hp : p ≠ 0) :
    weight (step k k p) < weight p := by
  classical
  by_cases hq : step k k p = 0
  · simp [weight, hq, hp]
  have lt : (step k k p).natDegree < p.natDegree := by
    apply lt_of_le_of_ne (degree_bound _ _ _)
    intro he
    have hz := top k k p
    rw [sub_self, zero_mul, ← he, coeff_natDegree] at hz
    exact (leadingCoeff_ne_zero.mpr hq) hz
  simpa [weight, hq, hp] using lt

private theorem translate (k : ι → F) (p : ι → F[X]) (a : F) (n : ℕ) :
    (∑ i, k i ^ n * (step (k i) a (p i)).eval (n : F)) =
    (∑ i, k i ^ (n+1) * (p i).eval ((n+1 : ℕ) : F)) -
      a * ∑ i, k i ^ n * (p i).eval (n : F) := by
  rw [mul_sum, ← sum_sub_distrib]
  refine sum_congr rfl fun i _ => ?_
  simp only [step, eval_sub, eval_mul, eval_C, taylor_apply, eval_comp,
    eval_add, eval_X, Nat.cast_add, Nat.cast_one, pow_succ]
  ring

/-- Distinct nonzero bases give independent polynomial variations
even after discarding an arbitrary initial segment. -/
theorem independent [CharZero F] (k : ι → F) (p : ι → F[X]) (N : ℕ)
    (nz : ∀ i, k i ≠ 0) (distinct : Function.Injective k)
    (vanish : ∀ n : ℕ, N ≤ n → ∑ i, k i ^ n * (p i).eval (n : F) = 0) :
    ∀ i, p i = 0 := by
  classical
  generalize hw : (∑ i, weight (p i)) = m
  induction m using Nat.strong_induction_on generalizing p with
  | h m ih =>
    intro r
    by_contra hr
    let q (i : ι) := step (k i) (k r) (p i)
    have less : (∑ i, weight (q i)) < m := by
      rw [← hw]
      exact sum_lt_sum (fun i _ => weak _ _ _) ⟨r, mem_univ _, strict _ _ hr⟩
    have shifted : ∀ n : ℕ, N ≤ n → ∑ i, k i ^ n * (q i).eval (n : F) = 0 := by
      intro n hn
      dsimp only [q]
      rw [translate k p (k r), vanish _ (by omega), vanish n hn, mul_zero, sub_zero]
    have zero : ∀ i, q i = 0 := ih _ less q shifted rfl
    have other (i : ι) (hi : i ≠ r) : p i = 0 := by
      have hz := top (k i) (k r) (p i)
      rw [show step (k i) (k r) (p i) = 0 from zero i, coeff_zero] at hz
      exact leadingCoeff_eq_zero.mp
        ((mul_eq_zero.mp hz.symm).resolve_left (sub_ne_zero.mpr (distinct.ne hi)))
    have root (n : ℕ) (hn : N ≤ n) : (p r).eval (n : F) = 0 := by
      have h := vanish n hn
      rw [sum_eq_single_of_mem r (mem_univ _)
        (fun i _ hi => by rw [other i hi, eval_zero, mul_zero])] at h
      exact (mul_eq_zero.mp h).resolve_left (pow_ne_zero _ (nz r))
    apply hr
    apply eq_zero_of_infinite_isRoot
    have inj : Function.Injective (fun t : ℕ => ((N + t : ℕ) : F)) := by
      intro i j he
      exact Nat.add_left_cancel (Nat.cast_injective he)
    apply (Set.infinite_range_of_injective inj).mono
    rintro _ ⟨t, rfl⟩
    exact root (N+t) (by omega)

#print axioms independent
end Jones.Variations
