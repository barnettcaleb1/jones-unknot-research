import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Ring

/-!
# Four coefficients at one common parameter

The coefficient vector is ordered by ascending powers of the argument.
Reduction modulo the monic quartic and both shifts use only ring
operations. Interpolation at four distinct points uses a field.
-/
namespace Jones.GermPair

section Ring
variable {R : Type*} [CommRing R]

def value (a : Fin 4 → R) (q : R) := a 0 + q * a 1 + q^2 * a 2 + q^3 * a 3

def forward (w : R) (a : Fin 4 → R) : Fin 4 → R :=
  ![-a 3, a 0, a 1 + (w+2) * a 3, a 2]

def backward (w : R) (a : Fin 4 → R) : Fin 4 → R :=
  ![a 1, a 2 + (w+2) * a 0, a 3, -a 0]

theorem shifts (w : R) (a : Fin 4 → R) :
    backward w (forward w a) = a ∧ forward w (backward w a) = a := by
  constructor <;> funext i <;> fin_cases i <;> simp [backward, forward]

def companion (w : R) : Matrix (Fin 4) (Fin 4) R :=
  !![0,0,0,-1; 1,0,0,0; 0,1,0,w+2; 0,0,1,0]

theorem matrix_action (w : R) (a : Fin 4 → R) :
    (companion w).mulVec a = forward w a := by
  funext i
  fin_cases i <;> simp [companion, forward, Matrix.mulVec, dotProduct, Fin.sum_univ_succ]

theorem determinant (w : R) : (companion w).det = 1 := by
  rw [Matrix.det_succ_column_zero]
  simp [companion, Fin.sum_univ_succ, Matrix.det_fin_three, Matrix.submatrix, Fin.succAbove]

theorem inverse_q {q w : R} (rel : q^4 - (w+2)*q^2 + 1 = 0) :
    q * ((w+2)*q - q^3) = 1 := by
  calc
    _ = 1 - (q^4 - (w+2)*q^2 + 1) := by ring
    _ = _ := by rw [rel, sub_zero]

theorem forward_value (a : Fin 4 → R) {q w : R} (rel : q^4 - (w+2)*q^2 + 1 = 0) :
    value (forward w a) q = q * value a q := by
  calc
    _ = q * value a q - (q^4 - (w+2)*q^2 + 1) * a 3 := by simp [value, forward]; ring
    _ = _ := by rw [rel, zero_mul, sub_zero]

theorem backward_value (a : Fin 4 → R) {q w : R} (rel : q^4 - (w+2)*q^2 + 1 = 0) :
    value (backward w a) q = ((w+2)*q - q^3) * value a q := by
  have h := forward_value (backward w a) rel
  rw [(shifts w a).2] at h
  rw [h, ← mul_assoc, mul_comm _ q, inverse_q rel, one_mul]

end Ring


section Field
variable {F : Type*} [Field F]

def even (f : F → F) (z : F) := (f z + f (-z)) / 2
def odd (f : F → F) (z : F) := (f z - f (-z)) / (2*z)

def recover (f : F → F) (z : F) : Fin 4 → F :=
  let d := z^2 - (z⁻¹)^2
  let c := (even f z - even f z⁻¹) / d
  let e := (odd f z - odd f z⁻¹) / d
  ![even f z - z^2*c, odd f z - z^2*e, c, e]

variable [CharZero F]

theorem even_value (a : Fin 4 → F) (z : F) :
    even (value a) z = a 0 + z^2 * a 2 := by
  apply (div_eq_iff (two_ne_zero : (2 : F) ≠ 0)).mpr
  unfold value
  ring

theorem odd_value (a : Fin 4 → F) {z : F} (hz : z ≠ 0) :
    odd (value a) z = a 1 + z^2 * a 3 := by
  apply (div_eq_iff (mul_ne_zero two_ne_zero hz)).mpr
  unfold value
  ring

/-- Recovery from the four arguments z, -z, z⁻¹ and -z⁻¹. -/
theorem recovery (a : Fin 4 → F) {z : F} (hz : z ≠ 0) (sep : z^2 ≠ (z⁻¹)^2) :
    recover (value a) z = a := by
  have column (x y : F) : ((x + z^2*y) - (x + (z⁻¹)^2*y)) / (z^2 - (z⁻¹)^2) = y :=
    (div_eq_iff (sub_ne_zero.mpr sep)).mpr (by ring)
  simp only [recover, even_value, odd_value a hz, odd_value a (inv_ne_zero hz), column]
  funext i
  fin_cases i <;> simp

end Field

#print axioms shifts
#print axioms matrix_action
#print axioms determinant
#print axioms inverse_q
#print axioms forward_value
#print axioms backward_value
#print axioms even_value
#print axioms odd_value
#print axioms recovery
end Jones.GermPair
