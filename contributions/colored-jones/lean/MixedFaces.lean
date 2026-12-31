import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Powerset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
When a set of crossing choices is free, its entire signed cube
cancels up to a power of x. Use the face count in each mixed
resolution to compare the actual sum with a separated product.
-/

namespace Jones.MixedFaces
open Finset

variable {R ι α : Type} [CommRing R]

/-- The choices in D are the omitted bridges. -/
def packet (x : R) (r : ℕ) (B : Finset ι) (a : R) : R :=
  x ^ r * (∑ D ∈ B.powerset, (-(1+x)) ^ D.card) * a

theorem collapse (x : R) (r : ℕ) (B : Finset ι) (a : R) :
    packet x r B a = x ^ (r + B.card) * ((-1) ^ B.card * a) := by
  have h := prod_one_add (f := fun _ : ι => -(1+x)) B
  simp only [prod_const, show (1 : R) + -(1+x) = -x by ring] at h
  unfold packet
  rw [← h, pow_add, neg_eq_neg_one_mul x, mul_pow]
  ring

/-- p = positive edge count, c = negative cycle rank, f = faces,
    u = negative faces, a = number of mixed faces in one block.
    s counts activated bridges and r is the positive rank increment. -/
theorem mixed_block {p c f u a s r g : ℕ}
    (euler : f + r = p + c + 1) (indep : u ≤ c) (two : 2 ≤ a)
    (girth : 2 ≤ g) (count : 2 * p ≥ 2 * s + 2 * (f - u) + (g - 2) * a) :
    s + (g - 1) ≤ r := by
  have h := Nat.mul_le_mul_left (g - 2) two
  omega

/-- x can be an indeterminate. The input supplies the rank loss
    estimate on mixed resolutions and an exact match on the rest. -/
theorem comparison (x : R) (I : Finset α) (g : ℕ) (B : Finset ι)
    (Rk : α → ℕ) (left : α → Finset ι) (a z : α → R)
    (geometry : ∀ i ∈ I, (left i = B ∧ a i = z i) ∨
      (B.card + (g - 1) ≤ Rk i + (left i).card ∧ (left i).card ≤ B.card)) :
    x ^ (B.card + (g - 1)) ∣
      (∑ i ∈ I, packet x (Rk i) (left i) (a i)) -
      ∑ i ∈ I, packet x (Rk i) B (z i) := by
  rw [← sum_sub_distrib]
  refine dvd_sum fun i hi => ?_
  rcases geometry i hi with ⟨hb, ha⟩ | ⟨hr, hl⟩
  · rw [hb, ha, sub_self]
    exact dvd_zero _
  · rw [collapse, collapse]
    exact dvd_sub (dvd_mul_of_dvd_left (pow_dvd_pow x hr) _)
      (dvd_mul_of_dvd_left (pow_dvd_pow x (by omega)) _)

/-- Dual end positions and the two rank increments. -/
theorem span_bound {n m r f f' b b' g g' : ℕ}
    (rank : r ≤ n) (bridges : b + (g - 1) ≤ r - f)
    (bridges' : b' + (g' - 1) ≤ n - r - f')
    (sub : f ≤ r) (sub' : f' ≤ n - r) :
    (m : ℤ) + (↑(g - 1 : ℕ)) + (↑(g' - 1 : ℕ)) ≤
      n + (m : ℤ) - f - f' - b - b' := by
  omega

#print axioms collapse
#print axioms mixed_block
#print axioms comparison
#print axioms span_bound

end Jones.MixedFaces
