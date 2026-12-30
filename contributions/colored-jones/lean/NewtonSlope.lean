import ExceptionalRows
import NewtonLocal

/-!
# A slope coordinate at the inner Newton meridian

Write the forward shift as `w = 1 + (x+1) z`. At a regular point we
recover the two difference symbols using the neighboring values `w⁻¹, 1, w`.
The simplified formulas extend to `x = -1` where those coefficients have
poles. In the order of `ExceptionalRows.Point`, the first difference
coordinate is `T` (index −1) and the second is `U` (index 0).
-/
namespace Jones.NewtonSlope
open Jones.ExceptionalRows Jones.NewtonLocal

variable {F : Type*} [Field F]

def k (x : F) := x + x⁻¹
def w (x z : F) := 1 + (x+1)*z
def T (x z : F) := -x*z*(1+z)/(w x z*(x-1))
def U (x z : F) := -x*z*(1+x*z)/(w x z*(x-1))
def point (x z : F) : Point F := ⟨k x, T x z, U x z⟩

variable {x z : F}

/-- The surface identity holds even at the exceptional meridian. -/
theorem surface (hm : x-1 ≠ 0) (hw : w x z ≠ 0) :
    defect (point x z) = 0 := by
  simp only [defect, point, k, T, U]
  field_simp
  unfold w
  ring

/-- Recover both symbols wherever their original coefficients are regular. -/
theorem symbols (hx : x ≠ 0) (hm : x-1 ≠ 0) (hp : x+1 ≠ 0) (hw : w x z ≠ 0) :
    Bminus 1 x (w x z)⁻¹ 1 (w x z) = T x z ∧
    Bzero 1 x (w x z)⁻¹ 1 (w x z) = U x z := by
  have f : forward 1 x = -x / ((x+1)^2 * (x-1)) := by
    unfold forward
    rw [one_mul, add_comm 1 x,
      show x - x⁻¹ = (x+1)*(x-1)/x by field_simp; ring]
    field_simp
  have b : forward 1 x⁻¹ = x^2 / ((x+1)^2 * (x-1)) := by
    unfold forward
    rw [inv_inv, one_mul, show 1 + x⁻¹ = (x+1)/x by field_simp,
      show x⁻¹ - x = -((x+1)*(x-1))/x by field_simp; ring]
    field_simp
  unfold Bminus Bzero T U
  rw [f,b]
  constructor <;> field_simp <;> unfold w <;> ring

/-- The half twist sends the shift to `-x w` and the slope to `-1 - x z`. -/
theorem step_point (hx : x ≠ 0) (hm : x-1 ≠ 0) (hw : w x z ≠ 0) :
    step (point x z) = point x (-1 - x*z) := by
  have hw' : w x (-1 - x*z) = -x * w x z := by unfold w; ring
  simp only [step, point, Point.mk.injEq, true_and, k, T, U, hw']
  constructor
  · field_simp
    ring
  · field_simp
    unfold w
    ring

/-- Under inversion of the lattice the slope becomes `x z` at fixed shift. -/
theorem flip_point (hx : x ≠ 0) (hm : x-1 ≠ 0) (hw : w x z ≠ 0) :
    ExceptionalRows.flip (point x z) = point x⁻¹ (x*z) := by
  have hw' : w x⁻¹ (x*z) = w x z := by unfold w; field_simp; ring
  have hm' : x⁻¹ - 1 = -(x-1)/x := by field_simp; ring
  simp only [ExceptionalRows.flip, point, Point.mk.injEq, k, T, U, hw', hm', inv_inv]
  refine ⟨add_comm _ _, ?_, ?_⟩ <;> field_simp

/-- The exceptional parameter is the negative of the incoming slope. -/
theorem exceptional [CharZero F] (z : F) :
    point (-1) z = ⟨-2, (-z)*(1-(-z))/2, (-z)*(1+(-z))/2⟩ := by
  simp only [point, Point.mk.injEq, k, T, U, w, inv_neg, inv_one]
  constructor
  · ring
  · rw [show (-1 : F) - 1 = -2 by ring]
    constructor <;> ring

theorem exceptional_sum [CharZero F] (z : F) :
    T (-1) z + U (-1) z = -z := by
  change (point (-1) z).u + (point (-1) z).v = -z
  rw [exceptional]
  dsimp
  ring

#print axioms surface
#print axioms symbols
#print axioms step_point
#print axioms flip_point
#print axioms exceptional
#print axioms exceptional_sum

end Jones.NewtonSlope
