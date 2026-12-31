import Mathlib.Algebra.BigOperators.Group.Finset.Sigma
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-!
Symmetric multiplication, the local double point test, and the splitting
over the generic field. The existence of the basis, the cut and flow
presentation, and the Jones coefficient calculation are paper inputs.
-/
namespace Jones.TreeAlgebra
open Finset

section Diagonal
variable {A : Type*} [CommRing A]

theorem reciprocal (x x' y y' h z : A)
    (a : x*y=h) (b : x'*y'=h) :
    x*x'*(z*(y-y')) = h*(z*(x'-x)) := by
  calc
    _ = x*y*z*x'-x'*y'*z*x := by ring
    _ = _ := by rw [a,b]; ring

theorem selfAdjoint {I : Type*} [Fintype I] (M : I → I → A)
    (sym : ∀ i j, M i j = M j i) (x y : I → A) :
    (∑ i, (∑ j, M i j*x j)*y i) = ∑ j, x j*(∑ i, M j i*y i) := by
  simp only [sum_mul, mul_sum]
  rw [sum_comm]
  apply sum_congr rfl
  intro j _
  apply sum_congr rfl
  intro i _
  rw [sym i j]
  ring

/-- In a geometric local factor an element annihilating the maximal ideal
with invertible derivative generates that ideal. -/
theorem localSpan (D : A → A) (k f b : A) (d0 : D 0=0)
    (prod : D (k*f)=D k*f+k*D f) (unit : b*D k=1)
    (ann : k*f=0) :
    f=k*(-b*D f) := by
  have zero := prod.symm.trans ((congrArg D ann).trans d0)
  calc
    f = b*D k*f-b*(D k*f+k*D f) := by rw [unit, zero]; ring
    _ = _ := by ring

/-- The power in the derivative of the pair sum, at a nonidentity point. -/
theorem derivativeTerm (x a b k : A) (eq : a=x*b) :
    x^2*(a+b)*(k*b^2)^2 = k^2*(a*b)^2*(a+b) := by
  rw [eq]
  ring

end Diagonal

section Splitting
variable {K : Type*} [Field K] (D : K → K) (add : ∀ x y, D (x+y)=D x+D y)
    (prod : ∀ x y, D (x*y)=D x*y+x*D y)
    (sq : ∀ x, D (D x)=0)

def twist (D : K → K) (a x : K) := D x + a*x

include prod in
theorem gauge (w a : K) (h : D w=a*w) (x : K) :
    D (w*x)=w*twist D a x := by
  unfold twist
  rw [prod, h]
  ring

include prod in
theorem commutator (a f x : K) :
    twist D a (f*x)-f*twist D a x = D f*x := by
  unfold twist
  rw [prod]
  ring

include add prod sq in
theorem split (H : K) (transverse : D H ≠ 0) (x : K) :
    ∃ u v : K, D u=0 ∧ D v=0 ∧ x=u+H*v := by
  let v := D x / D H
  have hx : D x = D H*v := by unfold v; rw [mul_div_cancel₀ _ transverse]
  have hv : D v=0 := by
    have eq := congrArg D hx
    rw [sq,prod,sq,zero_mul,zero_add] at eq
    exact (mul_eq_zero.mp eq.symm).resolve_left transverse
  let u := x-H*v
  have e : x = u+H*v := (sub_add_cancel _ _).symm
  have hu : D u=0 := by
    have eq := congrArg D e
    rw [add,prod,hv,mul_zero,add_zero] at eq
    exact add_right_cancel (eq.symm.trans (hx.trans (zero_add _).symm))
  exact ⟨u, v, hu, hv, e⟩

include prod in
theorem separate (H : K) (transverse : D H ≠ 0) (u : K)
    (hu : D u=0) (h : D (H*u)=0) : u=0 := by
  rw [prod,hu,mul_zero,add_zero] at h
  exact (mul_eq_zero.mp h).resolve_left transverse

include prod sq in
theorem slice (H : K) (transverse : D H ≠ 0) : D (H / D H)=1 := by
  have e := congrArg D (div_mul_cancel₀ H transverse)
  rw [prod, sq, mul_zero, add_zero] at e
  exact mul_right_cancel₀ transverse (e.trans (one_mul _).symm)

include prod sq in
theorem homotopy (H : K) (transverse : D H ≠ 0) (a x : K) :
    twist D a (H / D H * x) - H / D H * twist D a x = x := by
  rw [commutator D prod, slice D prod sq H transverse, one_mul]

end Splitting
end Jones.TreeAlgebra

#print axioms Jones.TreeAlgebra.reciprocal
#print axioms Jones.TreeAlgebra.selfAdjoint
#print axioms Jones.TreeAlgebra.localSpan
#print axioms Jones.TreeAlgebra.derivativeTerm
#print axioms Jones.TreeAlgebra.gauge
#print axioms Jones.TreeAlgebra.commutator
#print axioms Jones.TreeAlgebra.split
#print axioms Jones.TreeAlgebra.separate
#print axioms Jones.TreeAlgebra.slice
#print axioms Jones.TreeAlgebra.homotopy
