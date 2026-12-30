import Mathlib.Data.Fintype.BigOperators
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Ring.Abs
import Mathlib.Tactic.Ring

/-!
A common integer direction escaping finitely many affine level sets.
The directions work from every lattice point, with the threshold allowed
to depend on the starting point, the constants and the requested bound.
-/
namespace Jones.Escape
open Finset

variable {r : ℕ} {I : Type*} [Fintype I]

def linear (a x : Fin r → ℤ) : ℤ := ∑ j, a j * x j

private theorem expand (a x d : Fin r → ℤ) (t : ℤ) :
    linear a (fun j => x j + t * d j) = linear a x + t * linear a d := by
  unfold linear
  rw [mul_sum, ← sum_add_distrib]
  exact sum_congr rfl fun _ _ => by ring

private theorem dominates (x y t : ℤ) (hy : y ≠ 0) :
    |t| ≤ |x| + |x + t * y| := by
  calc
    |t| = |t| * 1 := (mul_one _).symm
    _ ≤ |t| * |y| := mul_le_mul_of_nonneg_left (by have := abs_pos.mpr hy; omega) (abs_nonneg _)
    _ = |t * y| := (abs_mul _ _).symm
    _ ≤ |x| + |x + t * y| := by
      have h := abs_sub (x + t * y) x
      simpa only [add_sub_cancel_left, add_comm] using h

private theorem single (b : I → ℤ) (i : I) :
    |b i| ≤ ∑ j, |b j| :=
  single_le_sum (f := fun j => |b j|) (fun _ _ => abs_nonneg _) (mem_univ i)

/-- One lattice direction on which none of the linear parts vanishes. -/
theorem direction (a : I → Fin r → ℤ) (ha : ∀ i, ∃ j, a i j ≠ 0) :
    ∃ d : Fin r → ℤ, ∀ i, linear (a i) d ≠ 0 := by
  classical
  suffices ∀ S : Finset I, ∃ d : Fin r → ℤ, ∀ i ∈ S, linear (a i) d ≠ 0 by
    obtain ⟨d, hd⟩ := this univ
    exact ⟨d, fun i => hd i (mem_univ i)⟩
  intro S
  induction S using Finset.induction_on with
  | empty => exact ⟨0, by simp⟩
  | @insert i S _ ih =>
    obtain ⟨d, hd⟩ := ih
    by_cases h : linear (a i) d = 0
    · obtain ⟨k, hk⟩ := ha i
      let e : Fin r → ℤ := fun j => if j = k then 1 else 0
      let t := (∑ l, |linear (a l) e|) + 1
      refine ⟨fun j => e j + t * d j, ?_⟩
      intro l hl
      rw [expand]
      rcases mem_insert.mp hl with rfl | hl
      · rw [h, mul_zero, add_zero]
        simpa [e, linear] using hk
      · have b := single (fun i => linear (a i) e) l
        have c := dominates (linear (a l) e) (linear (a l) d) t (hd l hl)
        intro he
        rw [he, abs_zero, add_zero] at c
        have hle := (le_abs_self t).trans c
        dsimp [t] at hle
        omega
    · exact ⟨d, fun l hl => (mem_insert.mp hl).elim (fun e => e.symm ▸ h) (hd l)⟩

/-- Uniform escape from a finite family of strips along the chosen line. -/
theorem escape (a : I → Fin r → ℤ) (ha : ∀ i, ∃ j, a i j ≠ 0) :
    ∃ d : Fin r → ℤ, (∀ i, linear (a i) d ≠ 0) ∧
      ∀ (x : Fin r → ℤ) (b : I → ℤ) (B : ℤ), ∃ N : ℤ,
        ∀ t : ℤ, N ≤ |t| → ∀ i, B < |linear (a i) (fun j => x j + t * d j) + b i| := by
  obtain ⟨d, hd⟩ := direction a ha
  refine ⟨d, hd, ?_⟩
  intro x b B
  refine ⟨(∑ j, |linear (a j) x + b j|) + B + 1, ?_⟩
  intro t ht i
  rw [expand, add_right_comm]
  have hs := single (fun j => linear (a j) x + b j) i
  have hc := dominates (linear (a i) x + b i) (linear (a i) d) t (hd i)
  omega

#print axioms direction
#print axioms escape
end Jones.Escape
