import Mathlib.Tactic.Ring

/-!
# The balanced coefficient in the two-seed argument

Congruences and support bounds of Laurent polynomials stay in the text.
Here sigma has adjacent entries l, u, v and b stands for a^(1-m).
-/
namespace Jones.Balanced
variable {R : Type*} [CommRing R]

theorem cancel (a x l u v b : R)
    (step : l + v = x*u) (wr : l*v = u^2 - 1) :
    -(a^2 - a*x + 1)*u^2 + (a*v-u)*(b-u+a*l) +
      (a^2+b*u-a*b*v) = 0 := by
  calc
    _ = a^2*(l*v - (u^2-1)) - a*u*(l+v-x*u) := by ring
    _ = 0 := by rw [wr, step]; ring

/-- Multiplying by the common denominator, the difference of two
squared Chebyshev numerators factors at the sum and difference. -/
theorem difference (x y X Y : R) (hx : x*X=1) (hy : y*Y=1) :
    (x-X)^2 - (y-Y)^2 = (x*Y-X*y)*(x*y-X*Y) := by
  calc
    _ = (x*Y-X*y)*(x*y-X*Y)
        + (1-y*Y)*(x^2+X^2) - (1-x*X)*(y^2+Y^2)
        - 2*(x*X-y*Y) := by ring
    _ = _ := by rw [hx, hy]; ring

#print axioms cancel
#print axioms difference
end Jones.Balanced
