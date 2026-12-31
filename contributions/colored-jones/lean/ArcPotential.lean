import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Abel
import Mathlib.Tactic.NoncommRing
import Mathlib.Algebra.Group.Hom.Basic

/-! The closed walk hypothesis records the multiset of successive arc values. -/
namespace Jones.ArcPotential

section Scalar
variable {R : Type*} [CommRing R]

def pot (h y : R) := 2*y^3 + 3*h*y^2
def arc (h y : R) := y^2 + h*y
def entry (a b x h : R) := x*(b-a)*(b+a+x+h)

theorem potential (a b x h : R) :
    6 * entry a b x h =
      (pot h (b+x) + pot h a) - (pot h b + pot h (a+x)) := by
  unfold entry pot
  ring

theorem traversal {ι : Type*} (s : Finset ι) (a b x : ι → R) (h : R)
    (walk : ∀ f : R → R,
      (∑ i ∈ s, (f (b i + x i) + f (a i))) =
      ∑ i ∈ s, (f (b i) + f (a i + x i)))
    (cancel : ∀ z : R, 6*z = 0 → z = 0) :
    ∑ i ∈ s, entry (a i) (b i) (x i) h = 0 := by
  apply cancel
  rw [Finset.mul_sum]
  simp_rw [potential]
  rw [Finset.sum_sub_distrib, walk (pot h), sub_self]

theorem oriented (a b x h : R) :
    arc h (a+x) - arc h a = x*(b+a+x+h) - x*(b-a) := by
  unfold arc
  ring

theorem otherSign (a h : R) :
    arc h (-a-h) = arc h a := by
  unfold arc
  ring

theorem splitRelation (a b h : R) :
    (a-b)*(a+b-h) = (a^2-h*a) - (b^2-h*b) := by ring

theorem correction (x y z θ : R) :
    x*(-θ+2*y)*(-θ+2*y+2*z+x) =
    x*θ*(θ-x) + 2*(x*x*y - x*θ*z) + 4*x*y*(y+z-θ) := by ring
end Scalar

section Transfer
variable {S : Type*} [Ring S]

def br (a b : S) := a*b - b*a

/-- Inserting the intermediate projection changes the square by a boundary. -/
theorem liftSquare (T J A K E : S) (cycle : T*A = A*T)
    (lift : br T J = A*A) (proj : E = 1 + br T K) :
    br T (J + A*K*A) = A*E*A := by
  rw [proj]
  calc
    _ = br T J + (T*A)*K*A - A*K*(A*T) := by unfold br; noncomm_ring
    _ = _ := by rw [lift, cycle]; unfold br; noncomm_ring; rw [cycle]

theorem liftSymmetricProduct (T d A B K E : S) (ca : T*A = A*T) (cb : T*B = B*T)
    (lift : br T d = A*B+B*A) (proj : E = 1 + br T K) :
    br T (d + A*K*B + B*K*A) = A*E*B + B*E*A := by
  rw [proj]
  calc
    _ = br T d + (T*A)*K*B - A*K*(B*T) + (T*B)*K*A - B*K*(A*T) := by
      unfold br
      noncomm_ring
    _ = _ := by rw [lift, ca, cb]; unfold br; noncomm_ring; rw [ca, cb]; abel

theorem cancelled (d v k m g j : S)
    (hd : d*d = 0) (comm : d*v = v*d)
    (inj : ∀ x y, v*x = v*y → x = y)
    (first : br d k = v*(m*m)) (div : v*j = k + (d*g+g*d)) :
    br d j = m*m := by
  apply inj
  calc
    _ = br d (v*j) := by
      unfold br
      rw [← mul_assoc d, comm]
      noncomm_ring
    _ = br d k + d*d*g - g*(d*d) := by rw [div]; unfold br; noncomm_ring
    _ = _ := by rw [first, hd]; simp

theorem fermion (d x y a b : S) (left : d*x+x*d=a) (right : d*y+y*d=b) :
    br d (x*y) = a*y-x*b := by
  rw [← left, ← right]
  unfold br
  noncomm_ring

theorem partialShear (d x z : S) (dx : br d x = z) (xz : x*z=0)
    (xx : x*x=0) :
    (1-x)*d*(1+x) = d+z := by
  calc
    _ = d+(d*x-x*d)-x*(d*x-x*d)-(x*x)*d := by noncomm_ring
    _ = _ := by rw [show d*x-x*d=z from dx, xz, xx]; simp

end Transfer
end Jones.ArcPotential

#print axioms Jones.ArcPotential.potential
#print axioms Jones.ArcPotential.traversal
#print axioms Jones.ArcPotential.oriented
#print axioms Jones.ArcPotential.otherSign
#print axioms Jones.ArcPotential.splitRelation
#print axioms Jones.ArcPotential.correction
#print axioms Jones.ArcPotential.liftSquare
#print axioms Jones.ArcPotential.liftSymmetricProduct
#print axioms Jones.ArcPotential.cancelled
#print axioms Jones.ArcPotential.fermion
#print axioms Jones.ArcPotential.partialShear
