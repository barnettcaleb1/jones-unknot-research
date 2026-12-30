import Outside

/-!
A specialization proof of the last-term implication in Section 4.
R can be the ring of rational functions regular at v=1, z=v-1, e evaluation.
row j is the next Taylor row after dividing out the common power z^μ.
For a small odd observation, write f j for the j-th summand of the odd expansion.
Multiplying by z^j compares it with the next row, up to the regular factor u j.
-/
namespace Jones.LastTerm
open Finset
variable {R : Type*} [CommRing R] [IsDomain R]

theorem visible (z : R) (hz : z ≠ 0) (e : R →+* ℚ) (ez : e z = 0)
    (s μ : ℕ) (f u row : ℕ → R)
    (units : e (u s) ≠ 0)
    (eqn : ∀ j ≤ s, z^j * f j = z^μ * (u j * row j))
    (vanish : ∑ j ∈ range (s+1), f j = 0) : e (row s) = 0 := by
  have h : z^μ * (∑ j ∈ range (s+1), z^(s-j) * (u j * row j)) = 0 := by
    calc
      _ = z^s * (∑ j ∈ range (s+1), f j) := by
        rw [mul_sum, mul_sum]
        refine sum_congr rfl fun j hj => ?_
        have js : j ≤ s := Nat.le_of_lt_succ (mem_range.mp hj)
        rw [mul_left_comm, ← eqn j js, ← mul_assoc, ← pow_add, Nat.sub_add_cancel js]
      _ = 0 := by rw [vanish, mul_zero]
  have g := congrArg e ((mul_eq_zero.mp h).resolve_left (pow_ne_zero μ hz))
  rw [map_sum, sum_range_succ, map_zero] at g
  have short : (∑ j ∈ range s, e (z^(s-j) * (u j * row j))) = 0 := by
    refine sum_eq_zero fun j hj => ?_
    have pos := Nat.sub_pos_of_lt (mem_range.mp hj)
    rw [map_mul, map_pow, ez, zero_pow (ne_of_gt pos), zero_mul]
  rw [short, zero_add, Nat.sub_self, pow_zero, one_mul, map_mul] at g
  exact (mul_eq_zero.mp g).resolve_left units

/-- At a fixed stage, all the odd observations share the same regular rows.
A common rescaling of all rows clears the denominators of their leading
coefficients. The reciprocal rescaling is absorbed by the factors u. -/
structure Expansion (z : R) (e : R →+* ℚ) (w : ℕ → ℤ) where
  μ : ℕ
  row : ℕ → R
  u : ℕ → ℕ → R
  f : ℕ → ℕ → R
  leading : ∀ j, e (row j) = (w j : ℚ)
  regular : ∀ s, 0 < s → e (u s s) ≠ 0
  compare : ∀ s, 0 < s → ∀ j ≤ s, z^j * f s j = z^μ * (u s j * row j)

def Expansion.read {z : R} {e : R →+* ℚ} {w : ℕ → ℤ}
    (E : Expansion z e w) (s : ℕ) := ∑ j ∈ range (s+1), E.f s j

open Polynomial Jones.Even

theorem linear (z : R) (hz : z ≠ 0) (e : R →+* ℚ) (ez : e z = 0)
    (k : ℕ → ℕ) (w : ℕ → ℕ → ℤ) (p : ℕ → ℚ[X]) (A : ℕ → Finset ℕ)
    (low : ∀ i, ∀ n ∈ A i, 2 ≤ n)
    (positive : ∀ i, 0 < k i)
    (degree : ∀ i, (p i).natDegree = k i)
    (last : ∀ i, w i (k i) ≠ 0)
    (forced : ∀ i, Paths.roots (w i) (k i) (k (i+1)))
    (oddRoots : ∀ i, ∀ j < k (i+1), (p i).eval (oddPt j) = 0)
    (agreement : ∀ i, ∀ n ∈ A i, (p i).eval (point n) = 0)
    (E : ∀ i, Expansion z e (w (i+1)))
    (odd : ∀ i s, 0 < s → 2*s+1 ∈ A i → (E i).read s = 0) (N : ℕ) :
    (∑ i ∈ range N, (A i).card) ≤ 3*k 0 - 4 := by
  have small : ∀ i s, 0 < s → s < k (i+1) → 2*s+1 ∈ A i → w (i+1) s = 0 := by
    intro i s hs _ ha
    have v := visible z hz e ez s (E i).μ ((E i).f s) ((E i).u s) (E i).row
      ((E i).regular s hs) ((E i).compare s hs) (odd i s hs ha)
    rw [(E i).leading s] at v
    exact_mod_cast v
  exact Outside.Data.linear ⟨k, w, p, A, low, positive, degree, last, forced,
    oddRoots, agreement, small⟩ N

#print axioms visible
#print axioms linear
end Jones.LastTerm
