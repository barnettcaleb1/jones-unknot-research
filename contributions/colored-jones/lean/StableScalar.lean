import Mathlib.LinearAlgebra.Matrix.Determinant.Basic

/-!
# Scalars factoring through a finite free module

In the converse direction a free coordinate system on cycles must
be supplied. The polynomial freeness argument is separate.
-/
namespace Jones.StableScalar
open Matrix

variable {R I J K : Type*} [CommRing R]
  [Fintype I] [DecidableEq I] [Fintype J]
  [Fintype K]

def scalars (D : Matrix I I R) : Ideal R where
  carrier := {a | ∃ S : Matrix I I R, D * S * D = a • D}
  zero_mem' := ⟨0, by simp⟩
  add_mem' := by
    rintro a b ⟨S,hS⟩ ⟨T,hT⟩
    exact ⟨S+T, by rw [Matrix.mul_add, Matrix.add_mul, hS, hT, add_smul]⟩
  smul_mem' := by
    rintro a b ⟨S,hS⟩
    exact ⟨a • S, by rw [Matrix.mul_smul, Matrix.smul_mul, hS, smul_smul]; rfl⟩

theorem fromFactor (D S : Matrix I I R) (a : R)
    (F : Matrix J I R) (G : Matrix I J R)
    (sq : D * D = 0) (cyc : D * G = 0)
    (hom : a • (1 : Matrix I I R) = G * F + D * S + S * D) :
    a ∈ scalars D := by
  refine ⟨S, ?_⟩
  have h := congrArg (D * ·) hom
  rw [Matrix.mul_smul, Matrix.mul_one, Matrix.mul_add, Matrix.mul_add,
    ← Matrix.mul_assoc D G, cyc, Matrix.zero_mul, ← Matrix.mul_assoc D D, sq,
    Matrix.zero_mul, add_zero, zero_add, ← Matrix.mul_assoc] at h
  exact h.symm

theorem residual (D S : Matrix I I R) (a : R)
    (sq : D * D = 0) (inner : D * S * D = a • D) :
    let B := a • (1 : Matrix I I R) - D * S - S * D
    D * B = 0 ∧ B * D = 0 := by
  constructor
  · simp only [Matrix.mul_sub, Matrix.mul_smul, Matrix.mul_one,
      ← Matrix.mul_assoc, sq, Matrix.zero_mul, inner, sub_zero, sub_self]
  · simp only [Matrix.sub_mul, Matrix.smul_mul, Matrix.one_mul,
      inner, Matrix.mul_assoc S D D, sq, Matrix.mul_zero, sub_self]

theorem toFactor (D : Matrix I I R) (a : R)
    (sq : D * D = 0) (ha : a ∈ scalars D)
    (G : Matrix I J R) (cyc : D * G = 0)
    (basis : ∀ B : Matrix I I R, D * B = 0 → ∃ F : Matrix J I R, G * F = B)
    (inj : ∀ F : Matrix J I R, G * F = 0 → F = 0) :
    ∃ (S : Matrix I I R) (F : Matrix J I R), F * D = 0 ∧ D * G = 0 ∧
      a • (1 : Matrix I I R) = G * F + D * S + S * D := by
  obtain ⟨S,hs⟩ := ha
  obtain ⟨h₁,h₂⟩ := residual D S a sq hs
  obtain ⟨F,hF⟩ := basis _ h₁
  exact ⟨S,F,inj _ (by rw [← Matrix.mul_assoc, hF]; exact h₂),cyc,
    by rw [hF, add_right_comm, sub_add_cancel, sub_add_cancel]⟩

omit [DecidableEq I] in
theorem twoLifts [DecidableEq J] (M : Matrix I J R) (N : Matrix J K R)
    (L : Matrix K J R) (T : Matrix J I R) (a b : R)
    (col : N * L = a • (1 : Matrix J J R))
    (row : T * M = b • (1 : Matrix J J R)) :
    (M * N) * (L * T) * (M * N) = (a*b) • (M * N) := by
  rw [Matrix.mul_assoc M N, ← Matrix.mul_assoc N L, col, Matrix.smul_mul,
    Matrix.one_mul, Matrix.mul_smul, Matrix.smul_mul, Matrix.mul_assoc M T,
    ← Matrix.mul_assoc T M, row, Matrix.smul_mul, Matrix.one_mul,
    Matrix.mul_smul, smul_smul]

#print axioms fromFactor
#print axioms residual
#print axioms toFactor
#print axioms twoLifts
end Jones.StableScalar
