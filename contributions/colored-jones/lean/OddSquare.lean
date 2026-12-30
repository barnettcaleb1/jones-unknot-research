import Mathlib.Algebra.Module.LinearMap.Defs
import Mathlib.Algebra.CharP.Basic

/-!
# One coefficient of the square of exchange

Differentiate before specializing U and V to one. The functional r
reads the central coordinate on row one. The input Q L = Z' uses
that the connecting arc has odd length while the optional fourth
powers differentiate to zero. The allowed columns, commutation and
homotopy identity are geometric hypotheses.
-/

namespace Jones.OddSquare

variable {k M : Type*} [CommRing k] [Nontrivial k] [CharP k 2]
  [AddCommGroup M] [Module k M]

/-- A triangular exchange with no intermediate correction cannot
produce the odd mixed term in the square. -/
theorem impossible (D F P Q H : M →ₗ[k] M) (r : M →ₗ[k] k)
    (L R G Z Z' Y' : M) (a b c u : k)
    (rL : r L = 0) (rR : r R = 1) (rG : r G = 0)
    (fl : F L = L + a • R + b • G) (fr : F R = R + c • G)
    (fg : F G = G) (fz : F Z = Z' + u • Y')
    (comm : D (F Z) = F (D Z)) (hit : r (F (D Z)) = 1)
    (miss : r (D Y') = 0)
    (der : r (P Z') = r (D Z')) (ql : Q L = Z')
    (hl : H L = 0) (hd : r (H (D L)) = 0)
    (sq : F (F L) = L + P (Q L) + (D (H L) + H (D L))) : False := by
  have dd : r (D Z') = 1 := by
    rw [← comm, fz, map_add, map_smul, map_add, map_smul, miss, smul_zero, add_zero] at hit
    exact hit
  have eq := congrArg r sq
  simp only [fl, fr, fg, map_add, map_smul, rL, rR, rG, ql, der, dd, hl, hd,
    map_zero, mul_zero, zero_add, add_zero, smul_eq_mul, mul_one] at eq
  rw [← two_mul, CharP.ofNat_eq_zero k 2, zero_mul] at eq
  exact zero_ne_one eq

#print axioms impossible
end Jones.OddSquare
