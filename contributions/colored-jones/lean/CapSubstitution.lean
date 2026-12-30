import Mathlib.LinearAlgebra.Dual.Lemmas

/-!
# Removing a cap parameter by a change of basis

Given a finite matrix of scalar arrows, replace each entry i ← j by that
entry times Z^(a i − a j) on a second module. The grading a may be any
integer function. Conjugation by the diagonal Z^a restores the original
entries and changes the sign of the vertical differential by (−1)^a.

Apply with a the through half-quantum grading, or its negative before
eliminating returns. A dot lowering quantum degree by two then picks up
one Z. The geometric comparison giving the matrix is a separate input.
-/

namespace Jones.CapSubstitution

variable {R X I : Type*} [CommRing R] [AddCommGroup X] [Module R X]

def sign (n : ℤ) : R := if n % 2 = 0 then 1 else -1

private theorem sign_step (n : ℤ) : sign (R := R) (n+1) = -sign n := by
  unfold sign
  split <;> split <;> first | omega | simp

theorem sign_add (n m : ℤ) : sign (R := R) (n+m) = sign (R := R) n * sign m := by
  unfold sign
  split <;> split <;> split <;> first | omega | simp

theorem sign_neg (n : ℤ) : sign (R := R) (-n) = sign n := by
  unfold sign
  split <;> split <;> first | rfl | omega

variable (Z : X ≃ₗ[R] X) (d : X →ₗ[R] X)

theorem signed_power (anti : ∀ x, d (Z x) = -Z (d x)) (n : ℤ) (x : X) :
    d ((Z ^ n) x) = sign (R := R) n • (Z ^ n) (d x) := by
  induction n using Int.induction_on with
  | zero =>
    rw [zpow_zero, show sign (R := R) 0 = 1 from rfl, one_smul]
    rfl
  | succ i ih =>
    rw [sign_step, add_comm, zpow_add, zpow_one, LinearEquiv.mul_apply, anti, ih,
        map_smul, neg_smul, LinearEquiv.mul_apply]
  | pred i ih =>
    have step : Z * Z ^ (-(i:ℤ) - 1) = Z ^ (-(i:ℤ)) := by
      simpa only [zpow_one, show (1:ℤ) + (-↑i-1) = -↑i by omega] using
        (zpow_add Z 1 (-↑i - 1)).symm
    have signPred : -sign (R := R) (-↑i) = sign (R := R) (-↑i-1) := by
      simpa only [show (-↑i : ℤ)-1+1 = -↑i by omega, neg_neg] using
        congrArg Neg.neg (sign_step (R := R) (-↑i-1))
    apply Z.injective
    rw [← neg_neg (Z (d _)), ← anti, map_smul, ← LinearEquiv.mul_apply,
        ← LinearEquiv.mul_apply, step, ih, ← neg_smul, signPred]

theorem arrow (b a : ℤ) (x : X) :
    (Z ^ (b-a)) ((Z ^ a) x) = (Z ^ b) x := by
  rw [← LinearEquiv.mul_apply, ← zpow_add, sub_add_cancel]

variable (a h : I → ℤ)

def basisChange : (I → X) ≃ₗ[R] (I → X) :=
  LinearEquiv.piCongrRight fun i => Z ^ a i

variable [Fintype I] (c : I → I → R)

def twisted (x : I → X) (i : I) : X :=
  (∑ j, c i j • (Z ^ (a i - a j)) (x j)) + sign (R := R) (h i) • d (x i)

def ordinary (x : I → X) (i : I) : X :=
  (∑ j, c i j • x j) + sign (R := R) (h i + a i) • d (x i)

theorem straighten (anti : ∀ x, d (Z x) = -Z (d x)) (x : I → X) :
    twisted Z d a h c (basisChange Z a x) =
      basisChange Z a (ordinary d a h c x) := by
  funext i
  simp only [twisted, basisChange, ordinary, LinearEquiv.piCongrRight_apply, arrow,
    signed_power Z d anti, sign_add, map_add, map_sum, map_smul, mul_smul]

theorem square_iff (anti : ∀ x, d (Z x) = -Z (d x)) :
    (∀ x, twisted Z d a h c (twisted Z d a h c x) = 0) ↔
      (∀ x, ordinary d a h c (ordinary d a h c x) = 0) := by
  constructor
  · intro sq x
    apply (basisChange Z a).injective
    rw [← straighten Z d a h c anti, ← straighten Z d a h c anti, sq, map_zero]
  · intro sq x
    obtain ⟨y,rfl⟩ := (basisChange Z a).surjective x
    rw [straighten Z d a h c anti, straighten Z d a h c anti, sq, map_zero]

#print axioms signed_power
#print axioms arrow
#print axioms straighten
#print axioms square_iff
end Jones.CapSubstitution
