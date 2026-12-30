import Mathlib.Basic.Real.Basic
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Finset.Max
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Logic.Function.Iterate

/-!
Finite switch graphs. Surgery, the common orientation sign, and the filtered
instanton estimates are inputs. Use the signed height on the incident types
and any finite height on isolated types. Take gap = 1/8, and the permutation
of four grading classes supplied by the comparison of the two surgeries.
-/
namespace Jones.Height

variable {V : Type*} {E : V → V → Prop} {x y : V} {n : ℕ}

inductive Walk (E : V → V → Prop) : V → V → ℕ → Prop
  | here (x : V) : Walk E x x 0
  | step {x y z : V} {n : ℕ} : E x y → Walk E y z n → Walk E x z (n + 1)

variable {height : V → ℝ} {gap : ℝ}

/-- The strict edge gap adds along a nonempty directed walk. -/
theorem drop (bound : ∀ a b, E a b → height b + gap < height a)
    (path : Walk E x y n) (pos : 0 < n) : height y + n • gap < height x := by
  induction path with
  | here _ => exact False.elim ((lt_irrefl 0) pos)
  | @step a b c k arrow rest ih =>
      have est : height c + k • gap ≤ height b := by
        cases k with
        | zero =>
            cases rest
            simp
        | succ k => exact (ih (Nat.succ_pos k)).le
      rw [succ_nsmul, ← add_assoc]
      exact lt_of_le_of_lt (add_le_add_left est gap) (bound a b arrow)

/-- In particular there are no directed cycles, even after identifying
vertices represented by different diagrams of the same knot type. -/
theorem acyclic (bound : ∀ a b, E a b → height b + gap < height a)
    (nonneg : 0 ≤ gap) (path : Walk E x x n) : n = 0 := by
  by_contra h
  have below := drop bound path (Nat.pos_of_ne_zero h)
  exact (not_lt_of_ge (le_add_of_nonneg_right (nsmul_nonneg nonneg n))) below

/-- If an operation such as reflection reverses all arrows, then distinct
fixed vertices cannot be joined by a directed path. -/
theorem fixed (bound : ∀ a b, E a b → height b + gap < height a)
    (nonneg : 0 ≤ gap) (mirror : V → V)
    (rev : ∀ a b, E a b → E (mirror b) (mirror a))
    (hx : mirror x = x) (hy : mirror y = y)
    (path : Walk E x y n) : n = 0 := by
  by_contra h
  have forward := drop bound path (Nat.pos_of_ne_zero h)
  have neg : ∀ a b, E a b → -height (mirror b) + gap < -height (mirror a) := by
    intro a b e
    apply lt_neg_iff_add_neg.mpr
    rw [add_assoc, add_comm gap]
    have r := add_lt_add_right (bound _ _ (rev a b e)) (-height (mirror b))
    rw [neg_add_cancel] at r
    exact r
  have back := drop (height := fun v => -height (mirror v)) neg path (Nat.pos_of_ne_zero h)
  rw [hx, hy] at back
  have positive := nsmul_nonneg nonneg n
  have u := lt_of_le_of_lt (le_add_of_nonneg_right positive) forward
  have v := lt_of_le_of_lt (le_add_of_nonneg_right positive) back
  exact (not_lt_of_ge u.le) (neg_lt_neg_iff.mp v)

/-- Oppositely extremal knot types can be chosen across all diagrams. -/
theorem extrema [Fintype V] [Nonempty V]
    (bound : ∀ a b, E a b → height b + gap < height a) (nonneg : 0 ≤ gap) :
    (∃ a, ∀ b, ¬ E a b) ∧ (∃ a, ∀ b, ¬ E b a) := by
  have strict : ∀ a b, E a b → height b < height a := by
    intro a b e
    exact lt_of_le_of_lt (le_add_of_nonneg_right nonneg) (bound a b e)
  obtain ⟨a, _, ha⟩ := Finset.univ.exists_min_image height Finset.univ_nonempty
  obtain ⟨b, _, hb⟩ := Finset.univ.exists_max_image height Finset.univ_nonempty
  exact ⟨⟨a, fun i e => (ha i (Finset.mem_univ i)).not_gt (strict a i e)⟩,
         ⟨b, fun i e => (hb i (Finset.mem_univ i)).not_gt (strict i b e)⟩⟩

variable {profile : V → Fin 4 → ℕ} {shift : Equiv.Perm (Fin 4)}

/-- The grading shift composes around a directed path. -/
theorem grades (rotate : ∀ a b, E a b → ∀ i, profile a i = profile b (shift i))
    (path : Walk E x y n) (i : Fin 4) : profile x i = profile y (shift^[n] i) := by
  induction path generalizing i with
  | here _ => rfl
  | @step a b c k arrow _ ih =>
      rw [Function.iterate_succ_apply, rotate a b arrow i, ih (shift i)]

/-- Total rank is constant even along paths ignoring orientation. -/
theorem rank (rotate : ∀ a b, E a b → ∀ i, profile a i = profile b (shift i))
    (path : Walk (fun a b => E a b ∨ E b a) x y n) :
    ∑ i, profile x i = ∑ i, profile y i := by
  have edge : ∀ a b, E a b → ∑ i, profile a i = ∑ i, profile b i := by
    intro a b e
    rw [funext (rotate a b e)]
    exact Equiv.sum_comp shift (profile b)
  induction path with
  | here _ => rfl
  | step e _ ih =>
      rcases e with f | f
      · exact (edge _ _ f).trans ih
      · exact (edge _ _ f).symm.trans ih

#print axioms drop
#print axioms acyclic
#print axioms fixed
#print axioms extrema
#print axioms grades
#print axioms rank
end Jones.Height
