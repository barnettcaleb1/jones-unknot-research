import Mathlib.Tactic.NoncommRing
import Mathlib.Tactic.Linarith

/-!
# Exchange with signed collars

Use the direct sum of the source and target as a common ambient module.
The dot variables in the intertwining statements include the denominator v.
The lattice and local pivot descriptions remain geometric inputs.
-/
namespace Jones.SignedCollar

variable {A : Type*} [Ring A]

theorem curvature (u x b z y h : A) :
    -u * (x+b-h) - u * (z-b) + u * (z+y-h) = u * (y-x) := by
  noncomm_ring

theorem lower_dot (h y z : A) (cy : y*y = -h*y) (cz : z*z = -h*z) :
    (y+h)*(y-z) = -(y-z)*z := by
  rw [add_mul, mul_sub, cy, mul_sub h, neg_mul, neg_mul, sub_mul, cz]
  noncomm_ring

theorem upper {s d p y e q t : A}
    (hp : s*p = -(q*s)) (hd : s*d = -(e*s)) (hy : s*y = t*s) :
    s * (p * (d-y)) = q * (e+t) * s := by
  rw [← mul_assoc, hp, neg_mul, mul_assoc, mul_sub s, hd, hy]
  noncomm_ring

theorem lower {j d p y e q t : A}
    (hp : q*j = -(j*p)) (hd : e*j = j*d) (hy : t*j = -(j*y))
    (pd : d*p = -(p*d)) (py : y*p = p*y) :
    q * (e+t) * (j*p) = (j*p) * (p*(d+y)) := by
  have r : q * (e+t) * j = -(j*p) * (d-y) := by
    rw [mul_assoc, add_mul, hd, hy, ← sub_eq_add_neg, ← mul_sub, ← mul_assoc, hp]
  rw [← mul_assoc, r, mul_assoc, sub_mul, pd, py]
  noncomm_ring

/-- Length and the exponent j are measured in v before setting w = v². -/
theorem plateau {θ R r i j : ℚ} (cut : R ≤ 2*θ) (hr : r ≤ R)
    (pos : 0 ≤ R) (shift : 2 ≤ i) (hj : 0 ≤ j) : 0 ≤ θ*i+j-r := by
  have he : 0 ≤ θ := by linarith
  linarith [mul_nonneg he (sub_nonneg.mpr shift)]

end Jones.SignedCollar

#print axioms Jones.SignedCollar.curvature
#print axioms Jones.SignedCollar.lower_dot
#print axioms Jones.SignedCollar.upper
#print axioms Jones.SignedCollar.lower
#print axioms Jones.SignedCollar.plateau
