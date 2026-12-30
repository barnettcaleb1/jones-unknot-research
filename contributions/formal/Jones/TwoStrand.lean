import Mathlib.Algebra.QuadraticAlgebra.Defs
import Mathlib.Tactic.Ring

/-!
# Two-strand Temperley–Lieb coordinates

The coefficient ring may have zero divisors. A single loop evaluates to 1,
and each additional loop multiplies the value by δ. All statements here are
about the two-coordinate algebra. Interpreting diagrams is a separate step.
-/

namespace Jones

variable {R : Type*} [CommRing R]

/-- The bracket loop factor, with the parameter supplied as a unit. -/
def delta (A : Rˣ) : R := - (A : R)^2 - (↑(A⁻¹) : R)^2

/-- Coordinates on the basis I, e. The quadratic relation is e² = δe. -/
abbrev TL₂ (δ : R) := QuadraticAlgebra R 0 δ

namespace TL₂

variable {δ : R}

def I (δ : R) : TL₂ δ := ⟨1, 0⟩
def e (δ : R) : TL₂ δ := ⟨0, 1⟩

theorem decompose (x : TL₂ δ) : x = x.re • I δ + x.im • e δ := by
  apply QuadraticAlgebra.ext <;> simp [I, e]

theorem product (x y : TL₂ δ) :
    x * y = ⟨x.re * y.re, x.re * y.im + x.im * y.re + δ * x.im * y.im⟩ := by
  apply QuadraticAlgebra.ext <;> simp

theorem assoc (x y z : TL₂ δ) : (x * y) * z = x * (y * z) := mul_assoc x y z

@[simp] theorem I_mul (x : TL₂ δ) : I δ * x = x := one_mul x
@[simp] theorem mul_I (x : TL₂ δ) : x * I δ = x := mul_one x

@[simp] theorem e_mul_e (δ : R) : e δ * e δ = δ • e δ := by
  apply QuadraticAlgebra.ext <;> simp [e]

/-- Close with the two through strands. I gives two loops and e gives one. -/
def tr : TL₂ δ →ₗ[R] R where
  toFun x := δ * x.re + x.im
  map_add' x y := by simp; ring
  map_smul' r x := by simp; ring

/-- Close with a turnback. The two loop counts are reversed. -/
def turn : TL₂ δ →ₗ[R] R where
  toFun x := x.re + δ * x.im
  map_add' x y := by simp; ring
  map_smul' r x := by simp; ring

theorem tr_apply (x : TL₂ δ) : tr x = δ * x.re + x.im := rfl
theorem turn_apply (x : TL₂ δ) : turn x = x.re + δ * x.im := rfl

@[simp] theorem tr_I (δ : R) : tr (I δ) = δ := by simp [tr_apply, I]
@[simp] theorem tr_e (δ : R) : tr (e δ) = 1 := by simp [tr_apply, e]
@[simp] theorem turn_I (δ : R) : turn (I δ) = 1 := by simp [turn_apply, I]
@[simp] theorem turn_e (δ : R) : turn (e δ) = δ := by simp [turn_apply, e]

theorem turn_mul (x y : TL₂ δ) : turn (x * y) = turn x * turn y := by
  simp [turn_apply]
  ring

theorem mul_e (x : TL₂ δ) : x * e δ = turn x • e δ := by
  apply QuadraticAlgebra.ext <;> simp [turn_apply, e]

/-- Stack and close. The normalized Gram matrix has rows (δ, 1) and (1, δ). -/
def pair (x y : TL₂ δ) : R := tr (x * y)

theorem pair_apply (x y : TL₂ δ) :
    pair x y = (δ * x.re + x.im) * y.re + (x.re + δ * x.im) * y.im := by
  simp [pair, tr_apply]
  ring

theorem pair_comm (x y : TL₂ δ) : pair x y = pair y x := by
  unfold pair
  rw [mul_comm]

@[simp] theorem pair_I (x : TL₂ δ) : pair x (I δ) = tr x := by simp [pair]
@[simp] theorem pair_e (x : TL₂ δ) : pair x (e δ) = turn x := by
  simp [pair, mul_e]

/-- Recover the coordinates times the Gram determinant without dividing. -/
theorem recover (x : TL₂ δ) :
    δ * tr x - turn x = (δ^2 - 1) * x.re ∧
    δ * turn x - tr x = (δ^2 - 1) * x.im := by
  simp only [tr_apply, turn_apply]
  constructor <;> ring

theorem eq_of_closures (h : IsLeftRegular (δ^2 - 1)) {x y : TL₂ δ}
    (ht : tr x = tr y) (hu : turn x = turn y) : x = y := by
  apply QuadraticAlgebra.ext
  · apply h
    dsimp only
    rw [← (recover x).1, ← (recover y).1, ht, hu]
  · apply h
    dsimp only
    rw [← (recover x).2, ← (recover y).2, ht, hu]

theorem eq_I_of_closures (h : IsLeftRegular (δ^2 - 1)) {x : TL₂ δ}
    (ht : tr x = δ) (hu : turn x = 1) : x = I δ :=
  eq_of_closures h (ht.trans (tr_I δ).symm) (hu.trans (turn_I δ).symm)

/-- The regularity hypothesis is sharp even for just the fibre of I.
If (δ²−1)r = 0, adding the vector (−δr,r) to I preserves both tests. -/
theorem identity_test_iff (δ : R) :
    (∀ x : TL₂ δ, tr x = δ → turn x = 1 → x = I δ) ↔ IsLeftRegular (δ^2 - 1) := by
  constructor
  · intro ht
    rw [isLeftRegular_iff_right_eq_zero_of_mul]
    intro r hr
    let x : TL₂ δ := ⟨1 - δ * r, r⟩
    have h₁ : tr x = δ := by
      calc
        tr x = δ - (δ^2 - 1) * r := by simp only [tr_apply, x]; ring
        _ = δ := by rw [hr, sub_zero]
    have h₂ : turn x = 1 := by simp [turn_apply, x]
    exact congrArg QuadraticAlgebra.im (ht x h₁ h₂)
  · exact fun h _ => eq_I_of_closures h

section Crossing

variable (A : Rˣ)

def positive : TL₂ (delta A) := ⟨A, ↑(A⁻¹)⟩
def negative : TL₂ (delta A) := ⟨↑(A⁻¹), A⟩

theorem positive_mul_negative : positive A * negative A = I (delta A) := by
  apply QuadraticAlgebra.ext
  · simp [positive, negative, I]
  · simp only [positive, negative, I, QuadraticAlgebra.im_mul]
    rw [mul_assoc (delta A), Units.inv_mul, mul_one]
    unfold delta
    ring

theorem negative_mul_positive : negative A * positive A = I (delta A) := by
  rw [mul_comm, positive_mul_negative]

/-- Integer powers are available even when the coefficient ring is not a field. -/
def crossing : (TL₂ (delta A))ˣ :=
  ⟨positive A, negative A, positive_mul_negative A, negative_mul_positive A⟩

theorem tr_positive : tr (positive A) = - (A : R)^3 := by
  rw [tr_apply]
  simp only [positive, delta, pow_two, sub_mul, mul_assoc, Units.inv_mul, mul_one]
  ring

theorem tr_negative : tr (negative A) = - (↑(A⁻¹) : R)^3 := by
  rw [tr_apply]
  simp only [negative, delta, pow_two, sub_mul, neg_mul, mul_assoc, Units.mul_inv,
    mul_one]
  ring

theorem turn_positive : turn (positive A) = - (↑(A⁻¹) : R)^3 := by
  rw [← tr_negative A]
  exact add_comm _ _

theorem turn_negative : turn (negative A) = - (A : R)^3 := by
  rw [← tr_positive A]
  exact add_comm _ _

end Crossing

#print axioms decompose
#print axioms product
#print axioms assoc
#print axioms I_mul
#print axioms mul_I
#print axioms e_mul_e
#print axioms tr_I
#print axioms tr_e
#print axioms turn_I
#print axioms turn_e
#print axioms turn_mul
#print axioms mul_e
#print axioms pair_apply
#print axioms pair_comm
#print axioms pair_I
#print axioms pair_e
#print axioms recover
#print axioms eq_of_closures
#print axioms eq_I_of_closures
#print axioms identity_test_iff
#print axioms positive_mul_negative
#print axioms negative_mul_positive
#print axioms crossing
#print axioms tr_positive
#print axioms tr_negative
#print axioms turn_positive
#print axioms turn_negative

end TL₂
end Jones
