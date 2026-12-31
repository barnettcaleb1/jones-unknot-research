import Mathlib.Tactic.NoncommRing
import Mathlib.Tactic.Abel
import Mathlib.Algebra.Group.Hom.Basic

/-!
Operator identities used to identify the fourth transfer. The curved
lift, exterior action and graph rigidity are inputs on paper. We use
subtraction for the commutator, also when reducing in characteristic two.
-/
namespace Jones.OddComparison

section Operators
variable {A : Type*} [Ring A]

def br (a b : A) := a*b-b*a

theorem prod (d a b : A) : br d (a*b) = br d a * b + a * br d b := by
  unfold br
  noncomm_ring

theorem jac (a b c : A) :
    br a (br b c) = br (br a b) c + br b (br a c) := by
  unfold br
  noncomm_ring

theorem lin (d a b : A) : br d (a+b) = br d a + br d b := by
  unfold br
  noncomm_ring

theorem closed (d a b : A) (ha : br d a = 0) (hb : br d b = 0) :
    br d (br a b) = 0 := by
  rw [jac, ha, hb]
  simp [br]

/-- Transport the residual curvature to the retained summand. -/
theorem residual (d p a k g f e : A)
    (hp : br d p = 0) (ha : br d a = 0)
    (hk : br d k = 1-e) (hg : br d g = br p a - f) :
    f + br d (g + (-p*k*a + a*k*p)) = p*e*a - a*e*p := by
  have h : br d (-p) = 0 := by rw [show br d (-p) = -br d p by unfold br; noncomm_ring, hp, neg_zero]
  rw [lin, hg, lin, prod d (-p*k), prod d (a*k), prod d (-p), prod d a,
    hp, ha, hk, h]
  unfold br
  noncomm_ring

/-- Vanishing of transferred p gives a primitive before transfer. -/
theorem primitive (d p k e : A)
    (hp : br d p = 0) (he : br d e = 0)
    (hk : br d k = 1-e) (h : e*p*e = 0) :
    br d (k*p + e*p*k) = p := by
  rw [lin, prod d k, prod d (e*p), prod d e, hp, he, hk]
  calc
    _ = p - e*p*e := by noncomm_ring
    _ = p := by rw [h, sub_zero]

theorem dotPrimitive (d p a c g h j l x y z : A)
    (dc : br d c = x) (dp : br d p = 0)
    (dg : br d g = p) (dh : br d h = a)
    (dj : br d j = 0) (dl : br d l = 0)
    (hj : j = y+c*p) (hl : l = z+c)
    (two : ∀ t : A, t+t=0) :
    br d (c*h+c*p*g+g*j+h*l) =
      x*h + x*p*g + p*y + a*z + br a c + br p c * p := by
  rw [lin, lin, lin, prod d c h, prod d (c*p), prod d c p,
    prod d g, prod d h, dc, dp, dg, dh, dj, dl, hj, hl]
  unfold br
  calc
    _ = (x*h+x*p*g+p*y+a*z+(a*c-c*a)+(p*c-c*p)*p) +
        ((c*a+c*p*p)+(c*a+c*p*p)) := by noncomm_ring
    _ = _ := by rw [two, add_zero]

theorem lower (n β b B w m : A)
    (pair : br n (br w m) = m) (beta : br n β = 0)
    (lowering : br n B = b) (comparison : br β B = br w m) :
    m = br β b := by
  rw [← pair, ← comparison, jac, beta, lowering]
  simp [br]

theorem second (β b : A) (b2 : β*β = 0) (two : ∀ x : A, x+x=0) :
    br β (br β b) = 0 := by
  calc
    _ = β*β*b + b*(β*β) - (β*b*β + β*b*β) := by unfold br; noncomm_ring
    _ = _ := by rw [two, b2]; simp

end Operators

section Division
variable {C : Type*} [AddCommGroup C]

/-- In a free mod-four model, compute the lift of the Bockstein
on Bx using the curved relation. -/
theorem divide (d B j : C →+ C)
    (curve : ∀ x : C, d (B x) + B (d x) = j x + j x)
    (x y : C) (dy : d x = y+y) :
    d (B x) = (j x - B y) + (j x - B y) := by
  have eq := curve x
  rw [dy, map_add] at eq
  rw [eq_sub_of_add_eq eq]
  abel

/-- Any other choice of half gives the same binary result. -/
theorem independent {V : Type*} [AddCommGroup V]
    (r : C →+ V) (free : ∀ y : C, y+y=0 → r y = 0)
    (d B j : C →+ C)
    (curve : ∀ x : C, d (B x) + B (d x) = j x + j x)
    (x y z : C) (dy : d x = y+y) (dz : d (B x) = z+z) :
    r z + r (B y) = r (j x) := by
  have e := divide d B j curve x y dy
  rw [dz] at e
  have hx : (z-(j x-B y))+(z-(j x-B y))=0 := by
    rw [show (z-(j x-B y))+(z-(j x-B y)) =
      (z+z)-((j x-B y)+(j x-B y)) by abel, e, sub_self]
  have h := free _ hx
  rw [map_sub, map_sub, sub_eq_zero] at h
  rw [h, sub_add_cancel]

end Division

end Jones.OddComparison

#print axioms Jones.OddComparison.prod
#print axioms Jones.OddComparison.jac
#print axioms Jones.OddComparison.lin
#print axioms Jones.OddComparison.closed
#print axioms Jones.OddComparison.residual
#print axioms Jones.OddComparison.primitive
#print axioms Jones.OddComparison.dotPrimitive
#print axioms Jones.OddComparison.lower
#print axioms Jones.OddComparison.second
#print axioms Jones.OddComparison.divide
#print axioms Jones.OddComparison.independent
