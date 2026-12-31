import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring

/-!
# Which six-end constraints survive coordinate conjugation?

The independent variables b', c' stand for the images of b, c under
u ↦ u⁻¹. The update of a selected pair and the change of the closing
row at u = 1 are algebraic. No action of a tangle is postulated.
-/

namespace Jones.PartialBar
variable {R : Type*} [CommRing R]

/-- The matrices in §320 have r=u^k, r'=u^(-k), and
s+s'+(1-L)s*s'=0. This works for their inverses too. -/
theorem norm_step (L r r' s s' b b' c c' : R) (hr : r*r' = 1)
    (hs : s+s'+(1-L)*s*s' = 0) :
    (b + L*r'*s*(c-r*b)) * (b' + L*r*s'*(c'-r'*b')) -
     L*(c+s*(c-r*b)) * (c'+s'*(c'-r'*b')) = b*b'-L*c*c' := by
  linear_combination
    L*s*s'*(c-r*b)*(c'-r'*b')*L*hr -
    L*(c-r*b)*(c'-r'*b')*hs

/-- If u and v are mutual inverses, the two multipliers have exactly
the required relation, in either order. -/
theorem factors (u v : R) (h : u*v = 1) :
    (v^2+v) + (u^2+u) + (1-(u+v))*(v^2+v)*(u^2+u) = 0 := by
  linear_combination -(u^2+u*v+v^2+u+v+u^2*v+u*v^2)*h

/-- The defect is the derivative of the numerator of U, up to sign.
A geometric pass fixes the defect even if it was already nonzero. -/
theorem defect_step (other b c k : ℤ) :
    other+(-3*b+4*c-4*k)-2*(-2*b+3*c-2*k) = other+b-2*c := by
  ring

theorem defect_bar (other b c : ℤ) :
    (other+(-b)-2*c) - (other+b-2*c) = -2*b := by
  ring

#print axioms norm_step
#print axioms factors
#print axioms defect_step
#print axioms defect_bar
end Jones.PartialBar
