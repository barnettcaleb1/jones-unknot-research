import Mathlib.Data.Matrix.Reflection
import Mathlib.Data.ZMod.Basic

/-!
# A rank-one difference and its conjugate pairings modulo 23

The input matrices are explicit. Identifying them with operators on a
particular summand of a braid representation requires a separate argument.
-/
namespace Jones.Block
open Matrix

abbrev M := Matrix (Fin 3) (Fin 3) (ZMod 23)

def U : M := !![16, 0, 0; 10, 10, 0; 13, 14, 8]
def V : M := !![8, 14, 13; 0, 10, 10; 0, 0, 16]
def X := U ^ 2
def Y := V ^ 2
def w : Fin 3 → ZMod 23 := ![4, 21, 11]
def f : Fin 3 → ZMod 23 := ![1, 10, 14]
def H : M := (X ^ 4 * Y ^ 4) ^ 22 - 1

-- Expose the three terms of every matrix product for kernel reduction.
private def mul₃ (A B : M) : M := of fun i j ↦
  A i 0 * B 0 j + A i 1 * B 1 j + A i 2 * B 2 j

private theorem mul₃_eq (A B : M) : mul₃ A B = A * B := by
  ext i j
  rw [Matrix.mul_apply, Fin.sum_univ_three]
  rfl

private def pow₃ (A : M) : ℕ → M
  | 0 => 1
  | n + 1 => mul₃ (pow₃ A n) A

private theorem pow₃_eq (A : M) (n : ℕ) : pow₃ A n = A ^ n := by
  induction n with
  | zero => exact (pow_zero A).symm
  | succ _ ih => rw [pow₃, mul₃_eq, ih, pow_succ]

theorem mixed_entry : (U * V) 0 1 = 17 := by
  rw [← mul₃_eq]
  decide +kernel

theorem period : X ^ 11 = 1 := by
  unfold X
  simp only [← pow₃_eq]
  decide +kernel

theorem rank_one : H = vecMulVec w f := by
  unfold H X Y
  simp only [← pow₃_eq, ← mul₃_eq]
  decide +kernel

/-- The pairing of row i with column j, using the period to avoid inverses. -/
def pairings : M := of fun i j ↦ f ⬝ᵥ (X ^ (11 + j.val - i.val) *ᵥ w)

theorem pairing_table : pairings = !![0, 0, 18; 1, 0, 0; 20, 1, 0] := by
  unfold pairings X
  simp only [← pow₃_eq, ← mulVecᵣ_eq, ← dotProductᵣ_eq]
  decide +kernel

#print axioms rank_one
#print axioms pairing_table
#print axioms mixed_entry
#print axioms period
end Jones.Block
