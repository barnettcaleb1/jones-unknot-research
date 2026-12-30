import Mathlib.Algebra.Module.LinearMap.Prod
import Mathlib.Tactic.Abel

/-!
# Linearizing the dot on the lower part of a stack

Work before the seam specialization, with a regular scalar w and
Q = D + w L + w² M satisfying Q² = w². Assume J is an involution
anticommuting with D. The map U is the polynomial quotient
(QJ + JR)/w for R = D + w J. These identities do not require division
in the polynomial ring. Construction of J and termination of the
positive-filtration inverse are separate inputs.
-/

namespace Jones.CapCoupling

variable {k X : Type*} [CommRing k] [AddCommGroup X] [Module k X]

def Q (w : k) (D L M : X →ₗ[k] X) (x : X) : X :=
  D x + w • L x + w • w • M x

def R (w : k) (D J : X →ₗ[k] X) (x : X) : X :=
  D x + w • J x

def U (w : k) (J L M : X →ₗ[k] X) (x : X) : X :=
  x + L (J x) + w • M (J x)

variable (w : k) (D J L M : X →ₗ[k] X)
  (invol : ∀ x, J (J x) = x) (anti : ∀ x, D (J x) = -J (D x))

include invol anti in
theorem linear_square (x : X) :
    R w D J (R w D J x) = D (D x) + w • w • x := by
  simp only [R, map_add, map_smul, anti, invol, smul_add, smul_neg]
  abel

include invol anti in
theorem quotient (x : X) :
    w • U w J L M x = Q w D L M (J x) + J (R w D J x) := by
  simp only [U, Q, R, smul_add, map_add, map_smul, anti, invol]
  abel

include invol anti in
theorem intertwine (reg : Function.Injective fun x : X => w • x)
    (square : ∀ x, Q w D L M (Q w D L M x) = w • w • x)
    (zeroD : ∀ x, D (D x) = 0) (x : X) :
    Q w D L M (U w J L M x) = U w J L M (R w D J x) := by
  have linear (x : X) : w • Q w D L M x = Q w D L M (w • x) := by
    simp only [Q, smul_add, map_smul]
  have add (x y : X) : Q w D L M (x+y) = Q w D L M x + Q w D L M y := by
    simp only [Q, map_add, smul_add]
    abel
  apply reg
  change w • Q _ _ _ _ _ = w • U _ _ _ _ _
  rw [linear, quotient w D J L M invol anti, add, square,
      quotient w D J L M invol anti, linear_square w D J invol anti, zeroD,
      zero_add, map_smul, map_smul, add_comm]

include invol in
theorem residue (equalL : ∀ x, L x = J x) (zeroM : ∀ x, M x = 0) (x : X) :
    U w J L M x = x + x := by
  simp [U, equalL, zeroM, invol]

variable (P : X →ₗ[k] X)

def change (J P : X →ₗ[k] X) (x : X) : X := x - J (P x)

include invol in
theorem conjugate (ip : ∀ x, P (P x) = x) (x : X) :
    J (change J P x) = change J P (-P x) := by
  simp only [change, map_sub, map_neg, ip, invol]
  abel

#print axioms linear_square
#print axioms quotient
#print axioms intertwine
#print axioms residue
#print axioms conjugate

end Jones.CapCoupling
