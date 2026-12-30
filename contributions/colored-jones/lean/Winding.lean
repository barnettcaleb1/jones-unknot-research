import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Nat.Find

/-!
# Descent for observations at integer windings

The ensemble can be infinite. A single member with a strictly signed
tail suffices. The transfer identity and the existence of this tail are
inputs. Indices in a finite sum can carry the same winding.
-/
namespace Jones.Winding
variable {X : Type*} {d : X → ℕ → ℚ}

/-- Every member has a successor with observation given by a finite
nonempty sum of its observations at expanded windings. -/
def Transfer (d : X → ℕ → ℚ) : Prop :=
  ∀ x, ∃ (y : X) (I : Type) (S : Finset I) (w : I → ℕ), S.Nonempty ∧
    (∀ i ∈ S, 2 ≤ w i) ∧ ∀ r : ℕ, 1 ≤ r → d y r = ∑ i ∈ S, d x (w i * r)

/-- Fix the sign at the outset. The least threshold in the
ensemble is at most one, because transfer reduces any larger threshold. -/
theorem descent (transfer : Transfer d) (x₀ : X) (s : ℚ) (N : ℕ)
    (tail : ∀ r, N ≤ r → 0 < s * d x₀ r) :
    ∃ y : X, ∀ r, 1 ≤ r → 0 < s * d y r := by
  classical
  let good (n : ℕ) := ∃ x : X, ∀ r, n ≤ r → 0 < s * d x r
  have start : ∃ n, good n := ⟨N, x₀, tail⟩
  obtain ⟨x, hx⟩ := Nat.find_spec start
  by_cases h : Nat.find start ≤ 1
  · exact ⟨x, fun r hr => hx r (le_trans h hr)⟩
  obtain ⟨y, I, S, w, ne, large, rule⟩ := transfer x
  have smaller : good (Nat.find start - 1) := by
    refine ⟨y, ?_⟩
    intro r hr
    rw [rule r (by omega), Finset.mul_sum]
    apply Finset.sum_pos _ ne
    intro i hi
    apply hx
    have step := Nat.mul_le_mul_right r (large i hi)
    omega
  have := Nat.find_min' start smaller
  omega

/-- No nonempty ensemble of pairs with vanishing first observations
and individually eventually strict signs can be closed under transfer. -/
theorem impossible [Nonempty X] (transfer : Transfer d) (zero : ∀ x, d x 1 = 0)
    (tails : ∀ x, ∃ (s : ℚ) (N : ℕ), (s = 1 ∨ s = -1) ∧ ∀ r, N ≤ r → 0 < s * d x r) :
    False := by
  obtain ⟨x⟩ := ‹Nonempty X›
  obtain ⟨s, N, _, tail⟩ := tails x
  obtain ⟨y, hy⟩ := descent transfer x s N tail
  have pos := hy 1 le_rfl
  rw [zero, mul_zero] at pos
  exact lt_irrefl _ pos

/-- One expanding winding per successor suffices. -/
theorem singleton (step : ∀ x : X, ∃ (y : X) (w : ℕ), 2 ≤ w ∧
    ∀ r : ℕ, 1 ≤ r → d y r = d x (w * r)) : Transfer d := by
  intro x
  obtain ⟨y, w, hw, rule⟩ := step x
  refine ⟨y, Unit, {()}, fun _ => w, Finset.singleton_nonempty _, fun _ _ => hw, ?_⟩
  intro r hr
  rw [Finset.sum_singleton]
  exact rule r hr

#print axioms descent
#print axioms impossible
#print axioms singleton
end Jones.Winding
