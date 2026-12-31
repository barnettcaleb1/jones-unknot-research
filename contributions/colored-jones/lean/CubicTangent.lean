import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring

/-!
# Clearing the integral tangent in dimension four
Here p and q are the rows dual to x and y. The geometric realization
and the skew-adjointness of the correction remain on paper.
-/
namespace Jones.CubicTangent
variable {R ι : Type*} [CommRing R] [Fintype ι] [DecidableEq ι]

def entry (x y p q : ι → R) (a : R) (i j : ι) :=
  6 * (y i * p j - x i * q j) - 2 * a * (x i * p j + if i = j then 1 else 0)

theorem action (x y p q : ι → R) (a : R)
    (xx : ∑ j, p j * x j = 2)
    (yx : ∑ j, q j * x j = -a) (i : ι) :
    ∑ j, entry x y p q a i j * x j = 12 * y i := by
  have ex (j : ι) : entry x y p q a i j * x j =
      (6*y i - 2*a*x i)*(p j*x j) - 6*x i*(q j*x j)
        - (if i=j then 2*a*x j else 0) := by
    unfold entry
    split <;> ring
  simp_rw [ex]
  rw [Finset.sum_sub_distrib, Finset.sum_sub_distrib,
    ← Finset.mul_sum, ← Finset.mul_sum, xx, yx]
  simp
  ring

theorem traceless (x y p q : ι → R) (a : R)
    (dim : Fintype.card ι = 4)
    (xx : ∑ j, p j * x j = 2)
    (xy : ∑ j, p j * y j = a)
    (yx : ∑ j, q j * x j = -a) :
    ∑ i, entry x y p q a i i = 0 := by
  have ex (i : ι) : entry x y p q a i i =
      6 * (p i*y i - q i*x i) - 2*a*(p i*x i + 1) := by
    simp only [entry, ite_true]
    ring
  simp_rw [ex]
  rw [Finset.sum_sub_distrib, ← Finset.mul_sum, ← Finset.mul_sum,
    Finset.sum_sub_distrib, Finset.sum_add_distrib, xx, xy, yx]
  simp [dim]
  ring

theorem residual (a b u : R) (tr : 2*a+b = 0) :
    a+b*u = -a*(2*u-1) := by
  calc
    _ = -a*(2*u-1)+(2*a+b)*u := by ring
    _ = _ := by rw [tr, zero_mul, add_zero]

#print axioms action
#print axioms traceless
#print axioms residual
end Jones.CubicTangent
