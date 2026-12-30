import Mathlib.Tactic.Ring
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.Algebra.BigOperators.Ring.Finset

/-!
# Sampling different rows in different blocks

All unknown sequences obey the same recurrence. Each constant linear
combination therefore propagates from its own block of consecutive
zeros. The samples of distinct rows need not overlap at all.
-/
namespace Jones.SparseRows
open Finset

variable {R : Type*} [CommRing R] {s : ℕ} {c f : ℕ → R}

/-- Coefficients are ordered from the oldest sample to the newest.
Only the first s entries of c occur in the recurrence. -/
def Follows (s : ℕ) (c f : ℕ → R) : Prop :=
  ∀ n, f (n + s) = ∑ j ∈ range s, c j * f (n + j)

/-- Move the block back to zero, then propagate forward. -/
theorem propagate (rec : Follows s c f) (unit : IsUnit (c 0))
    (h : ℕ) (block : ∀ j < s, f (h + j) = 0) : ∀ n, f n = 0 := by
  by_cases hs : s = 0
  · intro n
    simpa [hs] using rec n
  induction h with
  | zero =>
    intro n
    induction n using Nat.strong_induction_on with
    | h n ih =>
      by_cases hn : n < s
      · simpa using block n hn
      have shift : n = (n - s) + s := by omega
      rw [shift, rec (n - s)]
      refine sum_eq_zero fun j hj => ?_
      have hj' := mem_range.mp hj
      rw [ih (n - s + j) (by omega), mul_zero]
  | succ h ih =>
    have shift (j : ℕ) (lo : 0 < j) (hi : j ≤ s) : f (h + j) = 0 := by
      rw [show h + j = h + 1 + (j - 1) by omega]
      exact block (j - 1) (by omega)
    have back := rec h
    rw [shift s (by omega) le_rfl, sum_eq_single_of_mem 0 (mem_range.mpr (by omega)),
      Nat.add_zero] at back
    · apply ih
      intro j hj
      by_cases hz : j = 0
      · subst j
        simpa using unit.mul_left_cancel (show c 0 * f h = c 0 * 0 by rw [mul_zero, ← back])
      · exact shift j (by omega) hj.le
    · intro j hj hj0
      rw [shift j (by omega) (mem_range.mp hj).le, mul_zero]

variable {ι κ : Type*} [Fintype ι]

theorem combine (w : ι → R) (v : ι → ℕ → R)
    (common : ∀ j, Follows s c (v j)) :
    Follows s c (fun n => ∑ j, w j * v j n) := by
  intro n
  change ∑ j, w j * v j (n + s) = _
  simp_rw [fun j => common j n, mul_sum]
  rw [sum_comm]
  exact sum_congr rfl fun i _ => sum_congr rfl fun j _ => mul_left_comm _ _ _

/-- A rectangular observation suffices if its rows jointly separate
vectors. The starting time is chosen independently for every row. -/
theorem separate (E : Matrix κ ι R) (inj : Function.Injective E.mulVec)
    (v : ι → ℕ → R) (common : ∀ j, Follows s c (v j)) (unit : IsUnit (c 0))
    (start : κ → ℕ)
    (samples : ∀ i, ∀ t < s, ∑ j, E i j * v j (start i + t) = 0) :
    ∀ j n, v j n = 0 := by
  intro j n
  have hit : (fun l => v l n) = 0 := by
    apply inj
    rw [Matrix.mulVec_zero]
    funext i
    exact propagate (combine (E i) v common) unit (start i) (samples i) n
  exact congrFun hit j

theorem sparse [DecidableEq ι] (E : Matrix ι ι R) (det : IsUnit E.det)
    (v : ι → ℕ → R) (common : ∀ j, Follows s c (v j)) (unit : IsUnit (c 0))
    (start : ι → ℕ)
    (samples : ∀ i, ∀ t < s, ∑ j, E i j * v j (start i + t) = 0) :
    ∀ j n, v j n = 0 :=
  separate E (Matrix.mulVec_injective_of_isUnit (E.isUnit_iff_isUnit_det.mpr det))
    v common unit start samples

/-- The same samples determine the entire family among solutions
of the chosen recurrence. -/
theorem determined [DecidableEq ι] (E : Matrix ι ι R) (det : IsUnit E.det)
    (v w : ι → ℕ → R) (hv : ∀ j, Follows s c (v j))
    (hw : ∀ j, Follows s c (w j)) (unit : IsUnit (c 0)) (start : ι → ℕ)
    (samples : ∀ i, ∀ t < s,
      ∑ j, E i j * v j (start i + t) = ∑ j, E i j * w j (start i + t)) :
    v = w := by
  have diff (j : ι) : Follows s c (fun n => v j n - w j n) := by
    intro n
    simp only [hv j n, hw j n, mul_sub, sum_sub_distrib]
  have zero := sparse E det _ diff unit start (by
    intro i t ht
    simp only [mul_sub, sum_sub_distrib, samples i t ht, sub_self])
  exact funext fun j => funext fun n => sub_eq_zero.mp (zero j n)

#print axioms propagate
#print axioms combine
#print axioms separate
#print axioms sparse
#print axioms determined
end Jones.SparseRows

namespace Jones.SparseRows
open Finset

variable {ι : Type*} [Fintype ι] {r : ℕ}

/-- If terms with distinct formal exponents cancel after an integral
specialization, a nonzero term lies on a genuine affine wall. -/
theorem collision {R : Type*} [CommRing R] (a : ι → Fin r → ℤ)
    (b : ι → ℤ) (c : ι → R) (z : Fin r → ℤ)
    (collected : ∀ i j, a i = a j → b i = b j → i = j)
    (vanish : ∀ k : ℤ, (∑ j, if (∑ t, a j t * z t) + b j = k then c j else 0) = 0)
    (i : ι) (nonzero : c i ≠ 0) :
    ∃ j, a j ≠ a i ∧ (∑ t, a j t * z t) + b j = (∑ t, a i t * z t) + b i := by
  classical
  by_contra h
  have he := vanish ((∑ t, a i t * z t) + b i)
  rw [sum_eq_single i] at he
  · exact nonzero (by simpa using he)
  · intro j _ hji
    split
    case isFalse => rfl
    rename_i eq
    have same : a j = a i := by
      by_contra ne
      exact h ⟨j, ne, eq⟩
    rw [same] at eq
    exact (hji (collected j i same (add_left_cancel eq))).elim
  · simp

/-- Two separated slopes cannot share a symbolic exponent twice. -/
theorem once (u v x y : Fin r → ℤ) (n m : ℕ) (ne : u ≠ v)
    (h : ∀ j, (n : ℤ) * u j + x j = n * v j + y j)
    (k : ∀ j, (m : ℤ) * u j + x j = m * v j + y j) :
    n = m := by
  by_contra hnm
  apply ne
  funext j
  have diff : ((n : ℤ) - m) * (u j - v j) = 0 := by
    calc
      _ = ((n : ℤ) * u j + x j - (n * v j + y j)) -
          ((m : ℤ) * u j + x j - (m * v j + y j)) := by ring
      _ = 0 := by rw [h, k]; simp
  exact sub_eq_zero.mp ((mul_eq_zero.mp diff).resolve_left (by omega))

#print axioms collision
#print axioms once
end Jones.SparseRows
