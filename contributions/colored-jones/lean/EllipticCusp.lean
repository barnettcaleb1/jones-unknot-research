import Mathlib.Tactic.Ring
import Mathlib.Tactic.NoncommRing

/-!
Grading and elementary transfer for the polynomial elliptic comparison.
Take as inputs the geometric comparison, polynomial model, and cohomology data.
-/
namespace Jones.EllipticCusp

theorem weight (i j C t k : ℤ) :
    (j+C-(t+k)) - (i+C-t) = j-i-k := by ring

theorem cechVanish (p q i j : ℤ) (hp : 0 < p) (hq : 0 < q)
    (hn : i < 0) (hm : j < 0) : p*i + q*j < 0 := by
  exact Int.add_neg (Int.mul_neg_of_pos_of_neg hp hn) (Int.mul_neg_of_pos_of_neg hq hm)

theorem weights (u v : ℕ) (h : 4*u + 6*v ≤ 10) :
    (u = 0 ∧ v = 0) ∨ (u = 1 ∧ v = 0) ∨ (u = 0 ∧ v = 1) ∨
    (u = 2 ∧ v = 0) ∨ (u = 1 ∧ v = 1) := by omega

theorem shearDet (m : ℤ) :
    (m+1)*(m^2+m+1) - m*((m+1)+(m^2+m+1)) = 1 := by ring

theorem shearSquare (m z w : ℤ) :
    (m+1)*z^2 + (m^2+m+1)*w^2 - m*(z-w)^2 =
      (z+m*w)^2 + w^2 := by ring

theorem nodeEndpoint (w b : ℤ) (m : ℕ) :
    (-1:ℤ)^(m+1)*((-w)^m*b) = -(w^m*b) := by
  rw [neg_eq_neg_one_mul w, mul_pow, pow_succ (-1 : ℤ) m]
  have ht : ((-1:ℤ)^m)^2 = 1 := by
    rw [← pow_mul, Nat.mul_comm, pow_mul]
    simp
  calc
    _ = -((( -1:ℤ)^m)^2)*w^m*b := by ring
    _ = _ := by rw [ht]; ring

variable {R : Type*} [Ring R]

theorem inducedCycle (X Y z : R) (anti : X*Y + Y*X = 0)
    (cycle : X*z = 0) : X*(Y*z) = 0 := by
  rw [← mul_assoc, eq_neg_of_add_eq_zero_left anti, neg_mul,
    mul_assoc, cycle, mul_zero, neg_zero]

theorem transfer (X Y h p i : R) (anti : X*Y + Y*X = 0)
    (contr : X*h+h*X=1-i*p) (retract : p*X = 0) (incl : X*i = 0)
    (sq : Y*Y = 0) :
    (p*Y*i)*(p*Y*h*Y*i) + (p*Y*h*Y*i)*(p*Y*i) = 0 := by
  calc
    _ = p*Y*(i*p+(X*h+h*X)-1)*Y*h*Y*i +
        p*Y*h*Y*(i*p+(X*h+h*X)-1)*Y*i +
        p*(Y*Y)*h*Y*i + p*Y*h*(Y*Y)*i -
        p*(Y*X+X*Y)*h*Y*h*Y*i + (p*X)*Y*h*Y*h*Y*i -
        p*Y*h*(X*Y+Y*X)*h*Y*i -
        p*Y*h*Y*h*(X*Y+Y*X)*i + p*Y*h*Y*h*Y*(X*i) := by
      noncomm_ring
    _ = 0 := by
      rw [contr, add_sub_cancel, sub_self, add_comm (Y*X), anti, retract, incl, sq]
      simp

theorem pencil (U W : R)
    (sq : (U+W)*(U+W)=0) (a : U*U=0) (b : W*W=0) :
    U*W + W*U = 0 := by
  rw [add_mul, mul_add, mul_add, a, b, zero_add, add_zero] at sq
  exact sq

theorem poleWeights (u v : ℕ) (hw : 4*u+6*v=12) :
    (u = 3 ∧ v = 0) ∨ (u = 0 ∧ v = 2) := by omega

end Jones.EllipticCusp

#print axioms Jones.EllipticCusp.weight
#print axioms Jones.EllipticCusp.cechVanish
#print axioms Jones.EllipticCusp.weights
#print axioms Jones.EllipticCusp.shearDet
#print axioms Jones.EllipticCusp.shearSquare
#print axioms Jones.EllipticCusp.nodeEndpoint
#print axioms Jones.EllipticCusp.inducedCycle
#print axioms Jones.EllipticCusp.transfer
#print axioms Jones.EllipticCusp.pencil
#print axioms Jones.EllipticCusp.poleWeights
