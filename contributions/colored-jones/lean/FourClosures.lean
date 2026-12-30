import Mathlib.Algebra.Polynomial.Laurent
import Mathlib.Algebra.Polynomial.FieldDivision
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring

/-!
# Recovering a six-point matching vector from four closures

The geometric inputs are the reduced Gram pairing, the four
measurements and preservation of the Hermitian form by a braid.
The norm-one constraint on the missing coordinate is a consequence.
-/

namespace Jones.FourClosures

open LaurentPolynomial
open scoped Polynomial

private theorem monoForm {u : LaurentPolynomial ℚ} (hu : IsUnit u) :
    ∃ (c : ℚ) (n : ℤ), u = C c * T n := by
  obtain ⟨v, hv⟩ := isUnit_iff_exists_inv.mp hu
  obtain ⟨n, f, hf⟩ := u.exists_T_pow
  obtain ⟨m, g, hg⟩ := v.exists_T_pow
  have prod : f * g = Polynomial.X ^ (n + m) := by
    apply Polynomial.toLaurent_injective
    rw [map_mul, hf, hg, Polynomial.toLaurent_X_pow, Nat.cast_add, T_add,
      mul_mul_mul_comm, hv, one_mul]
  obtain ⟨i, _, h⟩ := (dvd_prime_pow Polynomial.prime_X (n + m)).mp
    (show f ∣ Polynomial.X ^ (n + m) from ⟨g, prod.symm⟩)
  obtain ⟨w, hw⟩ := h.symm
  obtain ⟨c, _, hc⟩ := Polynomial.isUnit_iff.mp w.isUnit
  rw [← hc, mul_comm] at hw
  rw [← hw, Polynomial.toLaurent_C_mul_X_pow] at hf
  refine ⟨c, (i:ℤ) - n, ?_⟩
  rw [T_sub, ← mul_assoc, hf, mul_T_assoc, add_neg_cancel, T_zero, mul_one]

private noncomputable def euler (f : LaurentPolynomial ℚ) : LaurentPolynomial ℚ :=
  .ofCoeff (Finsupp.onFinset f.coeff.support (fun i => (i:ℚ) * f.coeff i) (by
    intro i hi
    apply Finsupp.mem_support_iff.mpr
    exact fun hz => hi (by rw [hz, mul_zero])))

private theorem euler_add (f g : LaurentPolynomial ℚ) :
    euler (f + g) = euler f + euler g := by
  apply LaurentPolynomial.ext
  intro i
  simp only [euler, AddMonoidAlgebra.coeff_ofCoeff, Finsupp.onFinset_apply,
    AddMonoidAlgebra.coeff_add, Finsupp.add_apply, mul_add]

private theorem euler_mono (n : ℤ) (c : ℚ) :
    euler (C c * T n) = C (n:ℚ) * (C c * T n) := by
  rw [← mul_assoc, ← map_mul]
  apply LaurentPolynomial.ext
  intro i
  simp only [euler, AddMonoidAlgebra.coeff_ofCoeff, Finsupp.onFinset_apply,
    ← single_eq_C_mul_T, AddMonoidAlgebra.coeff_single, Finsupp.single_apply]
  by_cases hn : n = i
  · subst i
    simp
  · simp [hn]

private theorem euler_mul (f g : LaurentPolynomial ℚ) :
    euler (f*g) = euler f * g + f * euler g := by
  induction f using LaurentPolynomial.induction_on' with
  | add p q hp hq => rw [add_mul, euler_add, hp, hq, euler_add]; ring
  | C_mul_T n c =>
    induction g using LaurentPolynomial.induction_on' with
    | add p q hp hq => rw [mul_add, euler_add, hp, hq, euler_add]; ring
    | C_mul_T m a =>
      have product : C c * T n * (C a * T m) = C (c*a) * T (n+m) := by
        rw [T_add, map_mul]; ring
      rw [product, euler_mono, euler_mono, euler_mono, ← product, Int.cast_add, map_add]
      ring

/-- A Laurent unit over the rationals cannot agree with one modulo
the square of any nonunit unless it is one. -/
theorem noDouble {u d b : LaurentPolynomial ℚ} (hu : IsUnit u)
    (hn : ¬ IsUnit d) (eq : d^2*b = 2*(u-1)) : u = 1 := by
  obtain ⟨c, n, hc⟩ := monoForm hu
  have hdu : euler u = C (n:ℚ) * u := by rw [hc, euler_mono]
  have h₁ : euler 1 = 0 := by simpa using euler_mono 0 1
  have eq' : d * d * b + (1 + 1) = u + u := by
    rw [← pow_two, eq]
    ring
  have hdiv : d ∣ C ((n:ℚ) + n) * u := by
    have h := congrArg euler eq'
    rw [euler_add, euler_mul, euler_mul, euler_add, h₁, euler_add, hdu] at h
    rw [map_add, add_mul, ← h]
    refine ⟨2 * euler d * b + d * euler b, ?_⟩
    ring
  have nz : n = 0 := by
    by_contra hnz
    have hi : (n:ℚ) ≠ 0 := Int.cast_ne_zero.mpr hnz
    have hs : IsUnit ((n:ℚ) + n) := isUnit_iff_ne_zero.mpr (by
      rw [← two_mul]
      exact mul_ne_zero (by decide) hi)
    exact hn (isUnit_of_dvd_unit hdiv ((hs.map C).mul hu))
  rw [nz, T_zero, mul_one] at hc
  by_contra hd
  have hne : c ≠ 1 := by
    intro he
    exact hd (by rw [hc, he, map_one])
  have hs : IsUnit (2*(c-1)) := isUnit_iff_ne_zero.mpr
    (mul_ne_zero (by decide) (sub_ne_zero.mpr hne))
  have hv : IsUnit (C (2*(c-1))) := hs.map C
  rw [map_mul, map_sub, map_one, ← hc, map_ofNat, ← eq, pow_two, mul_assoc] at hv
  exact hn (isUnit_of_dvd_unit (dvd_mul_right d _) hv)

variable {R : Type*} [CommRing R] [IsDomain R]

/-- Coordinates on p, q and the three turnbacks of q. -/
structure Column (R : Type*) where
  u : R
  b : R
  x : R
  y : R
  z : R

def top (d : R) (v : Column R) : R :=
  d^2 * v.u + v.b + d * (v.x + v.y + v.z)

def bottom (d : R) (v : Column R) : R :=
  v.u + d^2 * v.b + d * (v.x + v.y + v.z)

def turn (d : R) (v : Column R) (a : R) : R :=
  d * (v.u + v.b) + (d^2-1) * a + v.x + v.y + v.z

def pair (d : R) (w v : Column R) : R :=
  w.u * top d v + w.b * bottom d v + w.x * turn d v v.x +
    w.y * turn d v v.y + w.z * turn d v v.z

def Matches (d : R) (v : Column R) : Prop :=
  bottom d v = 1 ∧ turn d v v.x = d ∧ turn d v v.y = d ∧ turn d v v.z = d

/-- The four rows determine the whole difference in terms of u - 1. -/
theorem eliminate {d : R} (h : d^2 - 1 ≠ 0) {v : Column R} (r : Matches d v) :
    v.y = v.x ∧ v.z = v.x ∧ d * v.x = 1 - v.u ∧ d^2 * v.b = 2 * (v.u - 1) ∧
    d^2 * (top d v - d^2) = (d^2 - 1) * (d^2 - 2) * (v.u - 1) := by
  rcases r with ⟨q,x,y,z⟩
  unfold turn at x y z
  have byx : v.y = v.x := by
    apply mul_left_cancel₀ h
    linear_combination y - x
  have bzx : v.z = v.x := by
    apply mul_left_cancel₀ h
    linear_combination z - x
  unfold bottom at q
  rw [byx, bzx] at q x
  have ex : d * v.x = 1 - v.u := by
    apply mul_left_cancel₀ h
    linear_combination d * x - q
  have eb : d^2 * v.b = 2 * (v.u - 1) := by
    linear_combination q - 3 * ex
  refine ⟨byx, bzx, ex, eb, ?_⟩
  unfold top
  rw [byx, bzx]
  linear_combination eb + 3 * d^2 * ex

/-- Take w to be the reflection of v. The two sets of measurements
and the single preserved pairing force reciprocal first entries. -/
theorem reciprocal {d : R} (h : d^2 - 1 ≠ 0) (k : d^2 - 2 ≠ 0)
    {v w : Column R} (rv : Matches d v) (rw : Matches d w)
    (norm : pair d w v = d^2) : v.u * w.u = 1 := by
  have hv := (eliminate h rv).2.2.2.2
  have hw := (eliminate h rw).2.2.2.2
  have hh : w.u * (top d v - d^2) + top d w = d^2 := by
    unfold pair at norm
    rw [rv.1, rv.2.1, rv.2.2.1, rv.2.2.2] at norm
    unfold top at norm ⊢
    linear_combination norm
  apply mul_left_cancel₀ (mul_ne_zero h k)
  linear_combination d^2 * hh - w.u * hv - hw

/-- Once the Laurent unit congruence is known, recover the column. -/
theorem recover {d : LaurentPolynomial ℚ} (hd : d ≠ 0) (hn : ¬ IsUnit d)
    (h : d^2 - 1 ≠ 0) (k : d^2 - 2 ≠ 0)
    {v w : Column (LaurentPolynomial ℚ)} (rv : Matches d v) (rw : Matches d w)
    (norm : pair d w v = d^2) :
    v.u = 1 ∧ v.b = 0 ∧ v.x = 0 ∧ v.y = 0 ∧ v.z = 0 := by
  obtain ⟨yx,zx,dx,db,_⟩ := eliminate h rv
  have hu := IsUnit.of_mul_eq_one w.u (reciprocal h k rv rw norm)
  have one := noDouble hu hn db
  have x : v.x = 0 := by
    apply mul_left_cancel₀ hd
    rw [dx, one, sub_self, mul_zero]
  refine ⟨one, ?_, x, yx.trans x, zx.trans x⟩
  apply mul_left_cancel₀ (pow_ne_zero 2 hd)
  rw [db, one, sub_self, mul_zero, mul_zero]

end Jones.FourClosures

#print axioms Jones.FourClosures.eliminate
#print axioms Jones.FourClosures.reciprocal
#print axioms Jones.FourClosures.noDouble
#print axioms Jones.FourClosures.recover
