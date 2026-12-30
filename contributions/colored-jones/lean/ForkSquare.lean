import Mathlib.Algebra.Module.LinearMap.Defs
import Mathlib.Tactic.Abel

/-!
# A square obstruction for a paired triangular action

These are the scalar and linear algebra steps after evaluating U = V = 1.
The grading restrictions on the map and the prescribed square on the two
branches are hypotheses. An inactive middle pair requires no hypothesis
about its own image. The application uses R = ZMod 2.
-/

namespace Jones.ForkSquare

variable {R : Type*} [CommRing R] [Nontrivial R]

theorem scalarObstruction {a a' b b' c c' h : R}
    (ha : a + a' = 0) (hc : c + c' = 0)
    (hs : b + b' + a * c' = h) (ht : b + b' + a' * c = 1 + h) : False := by
  have e : a' * c = a * c' := by
    rw [eq_neg_of_add_eq_zero_right ha, eq_neg_of_add_eq_zero_right hc, neg_mul, mul_neg]
  rw [e, hs] at ht
  exact one_ne_zero (add_right_cancel (ht.symm.trans (zero_add h).symm))

variable {M : Type*} [AddCommGroup M] [Module R M]

/-- The last arrow into C must have the same coefficient on both branches.
The second alternative allows a correction through a middle pair Z,Z'. -/
theorem noForkSquare (F : M →ₗ[R] M) (Y Y' Z Z' C : M) (a a' b b' c c' h : R)
    (indep : ∀ x y : R, x • Z + y • C = 0 → x = 0 ∧ y = 0)
    (fc : F C = C)
    (fy : F Y = Y' + a • Z' + b • C)
    (fy' : F Y' = Y + a' • Z + b' • C)
    (sy : F (F Y) = Y + h • C)
    (sy' : F (F Y') = Y' + (1 + h) • C)
    (mid : (a = 0 ∧ a' = 0) ∨
      (F Z = Z' + c • C ∧ F Z' = Z + c' • C ∧ F (F Z) = Z)) : False := by
  have cinj : Function.Injective (fun x : R => x • C) := by
    intro x y eq
    change x • C = y • C at eq
    exact sub_eq_zero.mp (indep 0 (x-y) (by rw [zero_smul, zero_add, sub_smul, eq, sub_self])).2
  rw [fy, map_add, map_add, map_smul, map_smul, fy', fc] at sy
  rw [fy', map_add, map_add, map_smul, map_smul, fy, fc] at sy'
  rcases mid with ⟨ha, ha'⟩ | ⟨fz, fz', sz⟩
  · rw [ha, ha', zero_smul, zero_smul, add_zero, add_zero, add_assoc, ← add_smul,
        add_comm b' b] at sy
    rw [ha, ha', zero_smul, zero_smul, add_zero, add_zero, add_assoc, ← add_smul] at sy'
    have e := (cinj (add_left_cancel sy)).symm.trans (cinj (add_left_cancel sy'))
    exact one_ne_zero (add_right_cancel (e.symm.trans (zero_add h).symm))
  · rw [fz, map_add, map_smul, fz', fc, add_assoc, ← add_smul, add_comm c' c] at sz
    have hc : c + c' = 0 := cinj (by
      change (c+c') • C = (0:R) • C
      rw [zero_smul]
      exact add_left_cancel (sz.trans (add_zero Z).symm))
    rw [fz', smul_add, smul_smul] at sy
    rw [fz, smul_add, smul_smul] at sy'
    have u : (a+a') • Z + (b+b'+a*c'-h) • C = 0 := by
      rw [sub_smul, ← add_sub_assoc, sub_eq_zero]
      apply add_left_cancel (a := Y)
      rw [add_smul, add_smul, add_smul, ← sy]
      abel
    obtain ⟨ha,hb⟩ := indep _ _ u
    apply scalarObstruction ha hc (sub_eq_zero.mp hb)
    apply cinj
    change (b+b'+a'*c) • C = (1+h) • C
    apply add_left_cancel (a := Y')
    rw [← sy', ← add_zero (Y' + (b+b'+a'*c) • C), ← zero_smul R Z', ← ha]
    simp only [add_smul]
    abel

#print axioms scalarObstruction
#print axioms noForkSquare

end Jones.ForkSquare
