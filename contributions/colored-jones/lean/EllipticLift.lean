import Mathlib.Tactic.Ring
import Mathlib.Tactic.NoncommRing
import Mathlib.Algebra.Group.Hom.Basic

/-!
Signs for dualizing the cycle exterior algebra, transfer of
inversion, and the incompatibility of two perfect matchings on
six slots. The filtered comparison and its rank are paper inputs.
-/
namespace Jones.EllipticLift

/-- Twice the exponent of the vertex sign. -/
def gauge (p n u v : ℤ) : ℤ := 2*p*u + 2*(p+n)*v + v*(v-1)

theorem gaugeEven (p n u v : ℤ) : ∃ y, gauge p n u v = 2*y := by
  have hv : ∃ z, v = 2*z ∨ v = 2*z+1 := ⟨v/2, by omega⟩
  obtain ⟨z, h|h⟩ := hv
  · exact ⟨p*u+(p+n)*v+z*(v-1), by unfold gauge; rw [h]; ring⟩
  · exact ⟨p*u+(p+n)*v+z*v, by unfold gauge; rw [h]; ring⟩

theorem addDependent (p n u v : ℤ) :
    gauge p (n+1) u (v+1) - gauge p n u v =
      2*(p+n+1) + 4*v := by unfold gauge; ring

theorem removeIndependent (p n u v : ℤ) :
    gauge (p-1) n (u+1) v - gauge p n u v =
      2*(p-1+u+v) - 4*(u+v) := by unfold gauge; ring

theorem removeDependent (p n u v : ℤ) :
    gauge (p-1) (n-1) u v - gauge p n u v =
      2*u - 4*(u+v) := by unfold gauge; ring

section Lift
variable {R : Type*} [Ring R]

theorem halfRelation (d c p w : R)
    (h : d*w + c*p = p*c + w*d) (par : p*c = -(c*p))
    (com : p*d = d*p) (sq : p*p = 1) :
    d*(-w*p) - (-w*p)*d = c + c := by
  have a : d*w = w*d - (c*p + c*p) := by
    rw [par] at h
    calc
      d*w = (d*w+c*p)-c*p := by abel
      _ = _ := by rw [h]; abel
  calc
    _ = -(d*w)*p + w*(p*d) := by noncomm_ring
    _ = ((c*p)+(c*p))*p := by rw [a, com]; noncomm_ring
    _ = _ := by rw [add_mul, mul_assoc, sq, mul_one]

theorem squareZeroOnCycles (c d r : R)
    (h : c*c + d*r + r*d = 0) (x : R) (hx : d*x = 0) :
    c*(c*x) = d*(-(r*x)) := by
  have a := congrArg (fun y => y*x) h
  simp only [add_mul, mul_assoc, hx, mul_zero, zero_mul, add_zero] at a
  rw [mul_neg]
  exact eq_neg_of_add_eq_zero_left a

end Lift

theorem halfCycle {V : Type*} [AddCommGroup V] (d c h : V →+ V)
    (x y : V) (lift : d x = y + y)
    (rel : d (h x) - h (d x) = c x + c x) :
    d (h x) = (c x + h y) + (c x + h y) := by
  rw [lift, map_add] at rel
  calc
    _ = (d (h x) - (h y + h y)) + (h y + h y) := by abel
    _ = _ := by rw [rel]; abel

/-- Two multisets of exactly two integers, expressed without indexing. -/
def same (x y z w : ℤ) : Prop :=
  (x = z ∧ y = w) ∨ (x = w ∧ y = z)

/-- The elliptic and height pairings cannot each use a triangle
on three columns of size two with positive spacings d,e. -/
theorem sixSlots (L K J A B C d e : ℤ) (hd : 1 ≤ d) (he : 1 ≤ e)
    (x : same L K A B)
    (m : same (K+d-1) J (B-1) (C+1))
    (y : same (L+d+e-1) (J+e-1) (A-1) C) : False := by
  unfold same at *
  omega

theorem twoColumns (first last step rank : ℤ)
    (positive : 0 < rank) (dist : 1 ≤ step)
    (ell : last = first - rank)
    (ht : last = first + (step-1)*rank) : False := by
  have n := Int.mul_nonneg (show 0 ≤ step-1 by omega) (show 0 ≤ rank by omega)
  omega

end Jones.EllipticLift

#print axioms Jones.EllipticLift.gaugeEven
#print axioms Jones.EllipticLift.addDependent
#print axioms Jones.EllipticLift.removeIndependent
#print axioms Jones.EllipticLift.removeDependent
#print axioms Jones.EllipticLift.halfRelation
#print axioms Jones.EllipticLift.squareZeroOnCycles
#print axioms Jones.EllipticLift.halfCycle
#print axioms Jones.EllipticLift.sixSlots
#print axioms Jones.EllipticLift.twoColumns
