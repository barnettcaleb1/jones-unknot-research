import Mathlib.Tactic.Ring
import Mathlib.Tactic.FinCases
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.Algebra.BigOperators.Fin

/-!
# The first congruence layer at two

The characteristic-four expansion is supplied on paper. For a section,
b and l are the 21-entry and the sum of two diagonal entries of the
correction at x. The second result works over any commutative ring,
including a thickening of a residue field.
-/
namespace Jones.DyadicLayer

theorem obstruction {K : Type*} [Field K]
    (b l : K → K) (x y : K) (hx : x ≠ 0) (hy : y ≠ 0) (hs : x+y ≠ 0)
    (square : ∀ t, t * b t = 0 ∧ t * (1 + l t) = 0)
    (product : l (x+y) = l x + l y + x*b y + y*b x) : False := by
  have one : ∀ t : K, t ≠ 0 → b t = 0 ∧ l t = -1 := by
    intro t ht
    exact ⟨(mul_eq_zero.mp (square t).1).resolve_left ht,
      eq_neg_of_add_eq_zero_right ((mul_eq_zero.mp (square t).2).resolve_left ht)⟩
  rw [(one x hx).1,(one y hy).1,(one x hx).2,(one y hy).2,
    (one _ hs).2, mul_zero, mul_zero, add_zero, add_zero] at product
  exact neg_ne_zero.mpr one_ne_zero (add_left_cancel
    (show (-1 : K) + (-1) = -1 + 0 by rw [add_zero]; exact product.symm))

section
variable {R : Type*} [CommRing R]
abbrev Mat (R : Type*) := Matrix (Fin 3) (Fin 3) R

def diff (N M : Mat R) : Mat R := (1+N)*M*(1-N) - M

/-- Isolate an arbitrary multiple of the lower-left entry. -/
theorem extract (M : Mat R) (x y z : R) :
    diff !![0,0,0; 0,0,z; 0,0,0]
      (diff !![0,0,y; 0,0,0; 0,0,0]
        (diff !![0,x,0; 0,0,0; 0,0,0] M)) =
      !![0,0,x*y*z*M 2 0; 0,0,0; 0,0,0] := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [diff, Matrix.mul_apply, Fin.sum_univ_succ, Matrix.one_apply]
  ring

end
#print axioms obstruction
#print axioms extract
end Jones.DyadicLayer
