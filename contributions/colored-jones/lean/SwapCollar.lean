import Mathlib.Algebra.Module.LinearMap.Prod

/-!
# Binary exchange at the two collars

The geometric inputs are the displayed blocks in the translated top
coordinates and the ordinary bottom coordinates. The calculations use
Laurent scalars with v*w = 1. Restriction to the integral lattices and
projection of the exchange movie are separate geometric steps.
-/

namespace Jones.SwapCollar
variable {R V : Type*} [CommRing R] [AddCommGroup V] [Module R V]
  {v w : R} (d Z : V →ₗ[R] V)

abbrev Slots (V : Type*) := V × V × V

/-- Here d already includes the reduced bottom correction. The last
coordinate is the coefficient of the old top dot after translation. -/
def upperD (w : R) (x : Slots V) : Slots V :=
  (d x.1, d x.2.1, d x.2.2 + x.1 + w • x.2.1)

def upperH (v : R) (x : Slots V) : V := v • x.2.2

theorem upper (inv : v*w = 1) (binary : ∀ y : V, y + y = 0) (x : Slots V) :
    d (upperH v x) + upperH v (upperD d w x) = v • x.1 + x.2.1 := by
  change d (v • x.2.2) + v • (d x.2.2 + x.1 + w • x.2.1) = _
  rw [map_smul, smul_add, smul_add, smul_smul, inv, one_smul,
    ← add_assoc, ← add_assoc, binary, zero_add]

/-- Here d is the old cube map and Z is the old bottom action.
The last two slots use the labels one and Y on the added circle. -/
def lowerD (w : R) (x : Slots V) : Slots V :=
  (d x.1 + w • Z x.1 + (x.2.1 + Z x.2.2), d x.2.1, d x.2.2 + w • x.2.1)

def lowerH (v : R) (x : V) : Slots V := (0, v • x, 0)

theorem lower (inv : v*w = 1) (binary : ∀ y : V, y + y = 0) (x : V) :
    lowerD d Z w (lowerH v x) + lowerH v (d x + w • Z x) =
      (v • x, Z x, x) := by
  unfold lowerD lowerH
  ext <;> simp only [Prod.fst_add, Prod.snd_add, map_zero, map_smul,
    smul_zero, zero_add, add_zero, smul_add, smul_smul, inv,
    mul_comm w v, one_smul, ← add_assoc, binary]

/-- Divide the odd part of the homotopy equation on free matrices.
No injectivity on homotopy classes is assumed. -/
theorem divide (regular : Function.Injective (fun x : V => v • x))
    (H U : V →ₗ[R] V)
    (odd : ∀ x, v • (U x - x) = d (v • H x) + v • H (d x)) (x : V) :
    U x - x = d (H x) + H (d x) := by
  apply regular
  change v • (U x - x) = v • (d (H x) + H (d x))
  rw [odd, map_smul, smul_add]

theorem commute (regular : Function.Injective (fun x : V => v • x))
    (A : V →ₗ[R] V)
    (chain : ∀ x, d (x + v • A x) = d x + v • A (d x)) (x : V) :
    d (A x) = A (d x) := by
  have h := chain x
  rw [map_add, map_smul] at h
  exact regular (add_left_cancel h)

#print axioms upper
#print axioms lower
#print axioms divide
#print axioms commute
end Jones.SwapCollar
