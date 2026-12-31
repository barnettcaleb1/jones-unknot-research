import Mathlib.Data.Matrix.Mul
import Mathlib.Algebra.CharP.Lemmas
import Mathlib.Algebra.Group.Hom.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
The checkerboard projection, the Thom cubic, and the vertical homotopy.
The identification of the labelled vector spaces and the geometric
interpretation of these calculations are external to this file.
-/
namespace Jones.ThomCube
open Matrix

section Projection
variable {I R : Type*} [Fintype I] [CommRing R]

theorem projection (P : Matrix I I R)
    (spans : ∀ x : I → R, ∃ v w : I → R, x = v + w ∧ P *ᵥ v = 0 ∧ P *ᵥ w = w)
    (x : I → R) : P *ᵥ (P *ᵥ x) = P *ᵥ x := by
  obtain ⟨v, w, rfl, hv, hw⟩ := spans x
  rw [mulVec_add, hv, hw, zero_add, hw]

theorem cubic (P : Matrix I I R) (c : I → R)
    (symm : Pᵀ = P) (proj : P *ᵥ (P *ᵥ c) = P *ᵥ c)
    [ExpChar R 2]
    (bit : ∀ i j, (P i j) ^ 2 = P i j) :
    (∑ i, ((P *ᵥ c) i) ^ 3) = ∑ i, (c i)^2 * (P *ᵥ c) i := by
  have sq (v : I → R) : (∑ i, v i) ^ 2 = ∑ i, v i ^ 2 :=
    map_sum (frobenius R 2) v Finset.univ
  let x := fun i => c i ^ 2
  have h : ∀ i, ((P *ᵥ c) i)^2 = (P *ᵥ x) i := by
    intro i
    simp only [mulVec, dotProduct, sq, mul_pow, bit, x]
  simp_rw [pow_succ _ 2, h]
  change (P *ᵥ x) ⬝ᵥ (P *ᵥ c) = x ⬝ᵥ (P *ᵥ c)
  rw [← symm, mulVec_transpose P x, ← dotProduct_mulVec, symm, proj]

end Projection

/-- At a radical vector the two types of sign lines cancel in groups of four.
Here d is the black bit and j the current bit. -/
theorem fourfold (d j : ℕ) (hd : d ≤ 1) (hj : j ≤ 1) (a b : ℕ)
    (rad : a = ((d+j)%2)*b) :
    4 ∣ (1+2*d)*a + ((d+4*(1-d))-j)*b := by
  rcases (show d=0 ∨ d=1 by omega) with rfl | rfl <;>
    rcases (show j=0 ∨ j=1 by omega) with rfl | rfl <;>
    simp only [rad] <;> norm_num <;> omega

def bin (n : ℕ) := (n * (n-1)/2) % 2

theorem bin_add (n : ℕ) : bin (n+1) = (bin n + n)%2 := by
  have eq : (n+1)*(n+1-1) = n*(n-1) + 2*n := by
    cases n with
    | zero => rfl
    | succ n =>
      simp only [Nat.add_sub_cancel]
      ring
  unfold bin
  rw [eq]
  omega

/-- The term along the same coordinate with a cubic jump. -/
theorem diagonal (n : ℕ) :
    ((n%2)*bin (n+3) + ((n+1)%2)*bin n)%2 = bin n := by
  have b : n%2 = 0 ∨ n%2 = 1 := by omega
  have k : (n+1)%2 = 1 - n%2 := by omega
  rw [k, bin_add (n+2), bin_add (n+1), bin_add n]
  have bound : bin n ≤ 1 := by unfold bin; omega
  rcases b with h|h <;> rw [h] <;> simp only [zero_mul, one_mul, Nat.sub_zero,
    Nat.sub_self, Nat.zero_add, Nat.add_zero] <;> omega

theorem edge (n : ℕ) : (bin (n+2)+bin n)%2 = 1 := by
  rw [bin_add (n+1), bin_add n]
  omega

theorem first (n : ℕ) :
    ((n%2)*bin (n+1) + ((n+1)%2)*bin n)%2 = (bin n + n)%2 := by
  have h : (n+1)%2 = 1 - n%2 := by omega
  rw [h, bin_add n]
  rcases (show n%2 = 0 ∨ n%2 = 1 by omega) with k | k <;> rw [k] <;>
    simp only [zero_mul, one_mul, Nat.sub_zero, Nat.sub_self, Nat.zero_add,
      Nat.add_zero] <;> omega

section Comparison
variable {C V : Type} [AddCommGroup C] [AddCommGroup V]

/-- Project a commutator before extracting the degree-two coefficient. -/
theorem project (T G P F : C →+ C) (p : C →+ V) (i : V →+ C) (d : V →+ V)
    (homotopy : ∀ x, P x + F x = T (G x) + G (T x))
    (proj : ∀ x, p (T x) = d (p x)) (incl : ∀ y, T (i y) = i (d y))
    (y : V) :
    p (P (i y)) + p (F (i y)) = d (p (G (i y))) + p (G (i (d y))) := by
  rw [← map_add, homotopy, map_add, proj, incl]

/-- Comparison on a cycle after the coefficient has been taken. -/
theorem on_cycles (p f d r : V →+ V)
    (homotopy : ∀ x, p x + f x = d (r x) + r (d x))
    (x : V) (hx : d x = 0) : ∃ y, p x + f x = d y := by
  exact ⟨r x, by rw [homotopy, hx, map_zero, add_zero]⟩
end Comparison

section Primitive
variable {R : Type} [Ring R]

/-- Adding the Thom term to the differential of a degree-one operation. -/
theorem transfer_primitive (P F T G R₀ : R)
    (h : P + F = T * G + G * T) (comm : R₀ * T = T * R₀) :
    P * R₀ + R₀ * P + (F * R₀ + R₀ * F) =
    T * (G * R₀ + R₀ * G) + (G * R₀ + R₀ * G) * T := by
  calc
    _ = (P + F) * R₀ + R₀ * (P + F) := by rw [add_mul, mul_add]; ac_rfl
    _ = _ := by rw [h]; simp only [add_mul, mul_add, ← mul_assoc, comm]
                rw [mul_assoc G R₀ T, comm, ← mul_assoc]
                simp only [add_assoc, add_left_comm]
end Primitive

end Jones.ThomCube

#print axioms Jones.ThomCube.projection
#print axioms Jones.ThomCube.cubic
#print axioms Jones.ThomCube.fourfold
#print axioms Jones.ThomCube.bin_add
#print axioms Jones.ThomCube.diagonal
#print axioms Jones.ThomCube.edge
#print axioms Jones.ThomCube.first
#print axioms Jones.ThomCube.project
#print axioms Jones.ThomCube.on_cycles
#print axioms Jones.ThomCube.transfer_primitive
