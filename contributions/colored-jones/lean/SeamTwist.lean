import Mathlib.Algebra.Field.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-!
# Separating two twisting indices

The one-through and three-through weights, and the identification of the
top coefficient with a disk pairing, enter separately.
-/
namespace Jones.SeamTwist
variable {K : Type*} [Field K]

theorem evaluate (low top d w r : K) (hd : d ≠ 0) :
    w * (low*d + r*top*(d^3 - 2*d)) / d =
      w * (low*d + top*(d^3 - 2*d)) / d + w*(r-1)*(d^2-2)*top := by
  field_simp
  ring

theorem separate {α : Type*} (V r : α → K) (inj : Function.Injective r)
    (u w d h : K) (hw : w ≠ 0) (hd : d^2 - 2 ≠ 0)
    (eval : ∀ n, V n = u + w*(r n-1)*(d^2-2)*h)
    {n m : α} (ne : n ≠ m) :
    V n = V m ↔ h = 0 := by
  rw [eval, eval, ← sub_eq_zero]
  rw [show u + w*(r n-1)*(d^2-2)*h - (u + w*(r m-1)*(d^2-2)*h) =
      w * (r n - r m) * (d^2-2) * h by ring]
  have diff : r n - r m ≠ 0 := sub_ne_zero.mpr (inj.ne ne)
  simp [mul_eq_zero, hw, hd, diff]

#print axioms evaluate
#print axioms separate

end Jones.SeamTwist
