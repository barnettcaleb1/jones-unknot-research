import Mathlib.Algebra.Module.LinearMap.Defs
import Mathlib.Algebra.CharP.Basic

/-!
# An exchange obstruction with two intermediate coordinates

Specialize U = V = 1 after differentiating. The inputs are the columns
deduced from the grading profile at genus three, commutation and the
square of the differential. The conclusion is only about these linear maps.
-/
namespace Jones.ForkPair

variable {k M : Type*} [CommRing k] [Nontrivial k] [CharP k 2]
  [AddCommGroup M] [Module k M]

/-- The two coefficients of HR must agree since dHR=0. On the other
hand, exchanging the two Y slots would force them to differ. -/
theorem impossible (D F P Q H : M →ₗ[k] M) (z z' : M →ₗ[k] k)
    (X X' Y Y' Z Z' R C : M) (a b a' b' c p p' h h' : k)
    (zZ : z Z = 1) (zZ' : z Z' = 0) (z'Z : z' Z = 0) (z'Z' : z' Z' = 1)
    (cinj : ∀ x : k, x • C = 0 → x = 0)
    (fy : F Y = Y' + a • Z + b • Z') (fy' : F Y' = Y + a' • Z + b' • Z')
    (fz : F Z = Z') (fz' : F Z' = Z) (fr : F R = R + c • C) (fc : F C = C)
    (dy : D Y = X + R + p • C) (dy' : D Y' = X' + R + p' • C)
    (dr : D R = Z + Z') (dz : D Z = C) (dz' : D Z' = C)
    (hy : D (H Y) = 0) (hy' : D (H Y') = 0) (hz : H Z = 0) (hz' : H Z' = 0)
    (hc : H C = 0) (hr : H R = h • Z + h' • Z') (hx : z' (H X) = 0)
    (hx' : z (H X') = 0) (qy : Q Y = 0) (qy' : Q Y' = X')
    (px' : P X' = Z + Z') (pr : P (Q R) = 0)
    (sq : ∀ v, F (F v) = v + P (Q v) + (D (H v) + H (D v))) : False := by
  have sum : h + h' = 0 := by
    apply cinj
    have eq := sq R
    rw [fr, map_add, map_smul, fr, fc, add_assoc, ← add_smul, ← two_mul,
      CharP.ofNat_eq_zero k 2, zero_mul, zero_smul, add_zero] at eq
    rw [pr, add_zero, dr, map_add H, hz, hz', add_zero, add_zero, hr,
      map_add, map_smul, map_smul, dz, dz', ← add_smul] at eq
    exact add_left_cancel (eq.symm.trans (add_zero R).symm)
  have hyb := congrArg z' (sq Y)
  have hya := congrArg z (sq Y')
  simp only [fy, fy', fz, fz', dy, qy, hy, map_add, map_smul, hc, hr,
    hx, z'Z, z'Z', map_zero, smul_zero, smul_eq_mul, mul_zero, mul_one,
    zero_add, add_zero] at hyb
  simp only [fy, fy', fz, fz', dy', qy', px', hy', map_add, map_smul, hc, hr,
    hx', zZ, zZ', smul_zero, smul_eq_mul, mul_zero, mul_one,
    zero_add, add_zero] at hya
  have eh : h = h' := by
    apply add_right_cancel (b := h')
    rw [sum, ← two_mul, CharP.ofNat_eq_zero k 2, zero_mul]
  rw [add_assoc] at hyb
  rw [add_assoc, add_assoc (z Y')] at hya
  have e : h = 1 + h := by
    rw [← eh] at hyb
    exact (add_left_cancel hyb).symm.trans ((add_comm b' a).trans (add_left_cancel hya))
  exact one_ne_zero (add_right_cancel (e.symm.trans (zero_add h).symm))

#print axioms impossible
end Jones.ForkPair
