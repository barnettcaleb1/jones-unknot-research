import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Data.Rat.Cast.Order

/-!
# Finite recovery from ranks

Successive differences remove the affine contribution to the ranks.
Eliminating one base at a time proves uniqueness from as many samples
as there are allowed bases. The curve formula is an input.
-/
namespace Jones.BarcodeRank
open Finset

def moment (s : Finset ℚ) (w : ℚ → ℚ) (n : ℕ) : ℚ := ∑ x ∈ s, w x * x^n

theorem recoverZero (s : Finset ℚ) (w : ℚ → ℚ)
    (h : ∀ n < s.card, moment s w n = 0) :
    ∀ x ∈ s, w x = 0 := by
  induction s using Finset.induction_on generalizing w with
  | empty => simp
  | @insert a s ha ih =>
    have card := card_insert_of_notMem ha
    have red : ∀ n < s.card, moment s (fun x => w x * (x-a)) n = 0 := by
      intro n hn
      have h0 := h n (by omega)
      have h1 := h (n+1) (by omega)
      unfold moment at *
      rw [sum_insert ha] at h0 h1
      rw [show (∑ x ∈ s, w x * (x-a)*x^n) =
           (∑ x ∈ s, w x*x^(n+1)) - a*(∑ x ∈ s, w x*x^n) by
             rw [mul_sum, ← sum_sub_distrib]
             exact sum_congr rfl fun x _ => by ring]
      rw [eq_neg_of_add_eq_zero_right h1, eq_neg_of_add_eq_zero_right h0]
      ring
    have hz : ∀ x ∈ s, w x = 0 := by
      intro x hx
      have neq : x ≠ a := fun e => ha (e ▸ hx)
      exact (mul_eq_zero.mp (ih _ red x hx)).resolve_right (sub_ne_zero.mpr neq)
    intro x hx
    rcases mem_insert.mp hx with e|b
    · subst x
      have first := h 0 (by omega)
      unfold moment at first
      rw [sum_insert ha, sum_eq_zero (fun y hy => by rw [hz y hy, zero_mul])] at first
      simpa using first
    · exact hz x b

def second (f : ℕ → ℚ) (n : ℕ) := f (n+2) - 2*f (n+1) + f n

theorem difference (s : Finset ℚ) (w : ℚ → ℚ) (a b : ℚ) (n : ℕ) :
    second (fun m => moment s w m + a*m + b) n =
    moment s (fun x => w x * (x-1)^2) n := by
  unfold second moment
  push_cast
  rw [show (∑ x ∈ s, w x * (x-1)^2*x^n) =
           (∑ x ∈ s, w x*x^(n+2)) - 2*(∑ x ∈ s, w x*x^(n+1)) +
           (∑ x ∈ s, w x*x^n) by
             rw [mul_sum, ← sum_sub_distrib, ← sum_add_distrib]
             exact sum_congr rfl fun x _ => by ring]
  ring

theorem recover (s : Finset ℚ) (w v : ℚ → ℚ) (a b c d : ℚ) (k : ℕ)
    (hs : ∀ x ∈ s, x ≠ 0 ∧ x ≠ 1)
    (same : ∀ n < s.card + 2,
       moment s w (k+n) + a*(k+n : ℕ) + b =
       moment s v (k+n) + c*(k+n : ℕ) + d) :
    ∀ x ∈ s, w x = v x := by
  have zeroes : ∀ n < s.card,
      moment s (fun x => (w x - v x)*(x-1)^2*x^k) n = 0 := by
    intro n hn
    have eq : second (fun m => moment s w m + a*m + b) (k+n) =
        second (fun m => moment s v m + c*m + d) (k+n) := by
      simp only [second]
      rw [Nat.add_assoc k n, Nat.add_assoc k n, same (n+2) (by omega),
          same (n+1) (by omega), same n (by omega)]
    rw [difference, difference] at eq
    unfold moment at *
    rw [← sub_eq_zero, ← sum_sub_distrib] at eq
    refine Eq.trans (sum_congr rfl fun x _ => ?_) eq
    rw [pow_add]
    ring
  intro x hx
  have zero := recoverZero s _ zeroes x hx
  have z1 := (mul_eq_zero.mp zero).resolve_right (pow_ne_zero _ (hs x hx).1)
  exact sub_eq_zero.mp ((mul_eq_zero.mp z1).resolve_right
    (pow_ne_zero _ (sub_ne_zero.mpr (hs x hx).2)))

#print axioms recoverZero
#print axioms difference
#print axioms recover

end Jones.BarcodeRank
