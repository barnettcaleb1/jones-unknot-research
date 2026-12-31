import Mathlib.Tactic.NoncommRing

/-! Noncommutative identities in the transfer and deformation argument.
We use ordinary commutators, specializing to characteristic two in the paper. -/
namespace Jones.FourthSquare

variable {R : Type*} [Ring R]

def δ (T a : R) := T*a - a*T

theorem deriv (T x y : R) :
    δ T (x*y) = δ T x * y + x * δ T y := by
  unfold δ
  noncomm_ring

theorem jac (T x y : R) :
    δ T (δ x y) = δ (δ T x) y + δ x (δ T y) := by
  unfold δ
  noncomm_ring

theorem linear (T x y : R) :
    δ T (x + y) = δ T x + δ T y := by
  unfold δ
  noncomm_ring

/-- At a product, replace insertion of a projection by a boundary. -/
theorem putProjection (T E K a b : R)
    (e : δ T K = E - 1) (ha : δ T a = 0) (hb : δ T b = 0) :
    a*E*b = a*b + δ T (a*K*b) := by
  rw [deriv, deriv, e, ha, hb]
  noncomm_ring

/-- Transfer the cubic summand with both internal projections. -/
theorem putTwo (T E K P A : R)
    (e : δ T K = E - 1) (e0 : δ T E = 0)
    (p : δ T P = 0) (a : δ T A = 0) :
    (P*E*A + A*E*P)*E*P = (P*A + A*P)*P +
      δ T ((P*A + A*P)*K*P + (P*K*A + A*K*P)*E*P) := by
  have f : δ T (P*A + A*P) = 0 := by
    rw [linear, deriv, deriv, p, a]
    simp
  rw [putProjection T E K P A e p a, putProjection T E K A P e a p,
      linear T ((P*A + A*P)*K*P), ← add_assoc ((P*A + A*P)*P),
      ← putProjection T E K _ P e f p,
      deriv T ((P*K*A + A*K*P)*E), deriv T (P*K*A + A*K*P) E, e0, p,
      linear T (P*K*A)]
  noncomm_ring

/-- The nullhomotopy used only in the first two powers of the edge variable. -/
theorem nullP (T E K P : R)
    (e : δ T K = E - 1) (e0 : δ T E = 0)
    (p : δ T P = 0) (small : E*P*E = 0) :
    δ T (P*K + K*P*E) = -P := by
  rw [linear, deriv, deriv T (K*P), deriv T K P, e, e0, p]
  calc
    _ = E*P*E - P := by noncomm_ring
    _ = -P := by rw [small, zero_sub]

theorem weightCorrection (T H I F P A : R)
    (h : δ T H = A*A + F*P) (f : δ T F = 0) (i : δ T I = -P) :
    δ T (H + F*I) = A*A := by
  rw [linear, deriv, h, f, i]
  noncomm_ring

theorem dotCorrection (T c I x G V L P F D : R)
    (i : δ T I = P) (dc : δ T c = x^2) (dx : δ T x = 0)
    (dv : δ T V = F) (dl : δ T L = 0) (dg : δ T G = D) :
    δ T (x^2*c*I + x*G + V*L) = x^4*I + x^2*c*P + x*D + F*L := by
  rw [linear, linear, deriv, deriv, show x^2 = x*x from sq x,
      deriv T x x, deriv T x G, deriv T V L, i, dc, dx, dv, dl, dg]
  noncomm_ring

/-- A primitive for the square from a primitive for the horizontal error. -/
theorem killError (d B M J G J₁ : R) (comm : δ d B = 0)
    (sq : M*M = δ B J + δ d J₁) (err : J = δ d G) :
    M*M = δ d (δ B G + J₁) := by
  rw [sq, err, linear, jac d B G, comm]
  simp [δ]

theorem secondaryCommutes (M W : R) (sq : M*M = 0) :
    δ M (W*M + M*W) = 0 := by
  unfold δ
  calc
    _ = (M*M)*W-W*(M*M) := by noncomm_ring
    _ = 0 := by simp [sq]

end Jones.FourthSquare

#print axioms Jones.FourthSquare.deriv
#print axioms Jones.FourthSquare.jac
#print axioms Jones.FourthSquare.linear
#print axioms Jones.FourthSquare.putProjection
#print axioms Jones.FourthSquare.putTwo
#print axioms Jones.FourthSquare.nullP
#print axioms Jones.FourthSquare.weightCorrection
#print axioms Jones.FourthSquare.dotCorrection
#print axioms Jones.FourthSquare.killError
#print axioms Jones.FourthSquare.secondaryCommutes
