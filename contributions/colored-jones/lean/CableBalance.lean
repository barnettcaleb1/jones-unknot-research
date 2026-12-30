import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-! Absolute coefficient mass in one exchange sector.
The finite index sets are cable and split degrees. Each entry
is a signed joint dimension. No construction of a knot is assumed. -/
namespace Jones.CableBalance
open Finset

variable {I J : Type*} (s : Finset I) (t : Finset J)
variable (m : I → J → ℤ) (A : I → ℤ)

def spread : ℤ :=
  ∑ j ∈ t, ((∑ i ∈ s, |m i j|) - |∑ i ∈ s, m i j|)

theorem spread_nonneg : 0 ≤ spread s t m := by
  apply Finset.sum_nonneg
  exact fun j _ => sub_nonneg.mpr (abs_sum_le_sum_abs _ _)

theorem rowBound :
    (∑ i ∈ s, |∑ j ∈ t, m i j|) ≤
      (∑ j ∈ t, |∑ i ∈ s, m i j|) + spread s t m := by
  calc
    _ ≤ ∑ i ∈ s, ∑ j ∈ t, |m i j| :=
      Finset.sum_le_sum fun _ _ => abs_sum_le_sum_abs _ _
    _ = _ := by
      rw [Finset.sum_comm]
      unfold spread
      rw [Finset.sum_sub_distrib]
      ring

theorem budget (C : I → ℤ) (e o : ℤ)
    (identity : ∀ i ∈ s, C i = (∑ j ∈ t, m i j) + A i)
    (arrows : (∑ i ∈ s, |A i|) ≤ 2 * (e + o)) :
    (∑ i ∈ s, |C i|) ≤ (∑ j ∈ t, |∑ i ∈ s, m i j|) +
      spread s t m + 2 * (e + o) := by
  apply le_trans _ (add_le_add (rowBound s t m) arrows)
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_le_sum
  intro i hi
  rw [identity i hi]
  exact abs_add_le _ _

/-- Equality of three power sums fixes the polynomial of a padded triple. -/
theorem cubic (a b c x y z u : ℤ)
    (l : a+b+c = x+y+z)
    (q : a^2+b^2+c^2 = x^2+y^2+z^2)
    (r : a^3+b^3+c^3 = x^3+y^3+z^3) :
    (u-a)*(u-b)*(u-c) = (u-x)*(u-y)*(u-z) := by
  apply mul_left_cancel₀ (show (6:ℤ) ≠ 0 by decide)
  linear_combination
    (-6*u^2 + 3*u*((a+b+c)+(x+y+z)) -
       ((a+b+c)^2 + (a+b+c)*(x+y+z) + (x+y+z)^2) +
       3*(a^2+b^2+c^2))*l +
    (-3*u+3*(x+y+z))*q - 2*r

#print axioms spread_nonneg
#print axioms rowBound
#print axioms budget
#print axioms cubic
end Jones.CableBalance
