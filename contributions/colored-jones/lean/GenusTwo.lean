import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NoncommRing

/-!
# Two determinant tests in genus two

The three-manifold argument supplies the integral graph of a Lagrangian
and two orders of first homology. No knot, cover or disk is postulated to
be determined by its homology. The last lemma checks the separate
commutator identity used for the sharpness of four closures.
-/

namespace Jones.GenusTwo

/-- The two twists act by opposite shears in a symplectic basis. -/
def order (k x y z w : ℤ) : ℤ :=
  |(1 + k*x)*(1 + k*w) - (k*y)*(k*z)|

private theorem test (x y z w : ℤ) (t : order 4 x y z w = 1) :
    x + w + 4*(x*w-y*z) = 0 := by
  have e : |1 + 4*(x + w + 4*(x*w-y*z))| = 1 := by
    convert t using 1
    unfold order
    congr 1
    ring
  rw [abs_eq (by decide : (0:ℤ) ≤ 1)] at e
  omega

/-- A graph which is isotropic and passes both order tests has
vanishing matrix over the integers. This does not identify a marked
handlebody without the additional disk argument. -/
theorem recover (x y z w : ℤ) (isotropic : y = z)
    (pos : order 4 x y z w = 1) (neg : order (-4) x y z w = 1) :
    x = 0 ∧ y = 0 ∧ z = 0 ∧ w = 0 := by
  subst z
  have e := test _ _ _ _ pos
  have neg' : order 4 (-x) (-y) (-y) (-w) = 1 := by
    convert neg using 1
    unfold order
    congr 1
    ring
  have f := test _ _ _ _ neg'
  have tr : x + w = 0 := by linarith
  have det : x*w-y*y = 0 := by linarith
  have sq : x^2 + y^2 = 0 := by nlinarith [congrArg (fun u : ℤ => u * x) tr]
  have a : x = 0 := by nlinarith [sq_nonneg y]
  have b : y = 0 := by nlinarith [sq_nonneg x]
  exact ⟨a,b,b,by omega⟩

variable {R : Type*} [Ring R]

def bracket (x y : R) : R := x*y-y*x

private theorem twice (p q : R) (hp : p*p = p) :
    bracket (bracket (bracket p q) p) p = bracket p q := by
  unfold bracket
  calc
    _ = (p*p*p)*q - (p*p)*q*p - (p*p)*q*p - (p*p)*q*p
       + p*q*(p*p) + p*q*(p*p) + p*q*(p*p) - q*(p*p*p) := by noncomm_ring
    _ = _ := by rw [hp, hp]; noncomm_ring

/-- Two successive commutators with each of the two idempotents recover
the original direction of the first variation. -/
theorem roundTrip (p q : R) (hp : p*p = p) (hq : q*q = q) :
    bracket (bracket (bracket (bracket (bracket p q) p) p) q) q = bracket p q := by
  rw [twice p q hp]
  have a := twice q p hq
  unfold bracket at a ⊢
  calc
    _ = -(((q*p-p*q)*q-q*(q*p-p*q))*q-q*((q*p-p*q)*q-q*(q*p-p*q))) := by noncomm_ring
    _ = _ := by rw [a]; noncomm_ring

end Jones.GenusTwo

#print axioms Jones.GenusTwo.recover
#print axioms Jones.GenusTwo.roundTrip
