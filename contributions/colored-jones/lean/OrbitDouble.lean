import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.LinearCombination
import Mathlib.Algebra.BigOperators.Group.Finset.Sigma

/-!
# The two quantum parities of the doubled tangle

A word on two letters of the same alphabet is fixed or in a free pair.
The fixed words see the sign of the graded transposition. The comparison
with the cap is conditional on the page and bar counts supplied by the
geometric argument. All counts here use multiplicity.
-/
namespace Jones.OrbitDouble

variable {α : Type*} [LinearOrder α]

/-- Fixed words and twice the contribution of free orbits. -/
theorem count (S : Finset α) (w : α → ℤ) :
    (∑ i ∈ S, w i) ^ 2 =
      ∑ i ∈ S, (w i ^ 2) +
      2 * ∑ i ∈ S, ∑ j ∈ S, if i < j then w i * w j else 0 := by
  have h (i j : α) :
      w i * w j =
        (if i = j then w i ^ 2 else 0) +
        (if i < j then w i * w j else 0) +
        (if j < i then w j * w i else 0) := by
    rcases lt_trichotomy i j with lt|eq|gt
    · simp [lt, lt.ne, lt.not_gt]
    · subst j
      simp [pow_two]
    · simp [gt, gt.ne', gt.not_gt, mul_comm]
  rw [pow_two, Finset.sum_mul]
  conv_lhs => arg 2; ext i; rw [Finset.mul_sum]
  conv_lhs => arg 2; ext i; arg 2; ext j; rw [h i j]
  simp only [Finset.sum_add_distrib]
  rw [Finset.sum_comm (f := fun i j => if j < i then w j * w i else 0)]
  have hd : (∑ i ∈ S, ∑ j ∈ S, if i = j then w i ^ 2 else 0) =
      ∑ i ∈ S, w i ^ 2 := by
    apply Finset.sum_congr rfl
    intro i hi
    simp [hi]
  rw [hd, two_mul, add_assoc]

/-- After accounting for free orbits the two diagonal signs are
the only difference between the two limit ranks. -/
theorem ranks (d p n f : ℤ) (euler : p - n = 1) (size : d = p + n)
    (free : d^2 = d + 2*f) :
    2*(f+p) = d^2+1 ∧ 2*(f+n) = d^2-1 := by
  constructor
  · linear_combination -free - size + euler
  · linear_combination -free - size - euler

/-- Compare one parity, keeping track of the one free class
in even parity and every departing arrow in this parity. -/
theorem compare (d h z e bars extra : ℤ)
    (cap : h = 2*bars + e) (pages : h = z + 2*extra)
    (orbit : 2*z = d^2-1+2*e) :
    4*bars = d^2-1+4*extra := by
  linear_combination -2*cap + 2*pages + orbit

theorem both (d p n f s t a b : ℤ)
    (euler : p - n = 1) (size : d = p + n)
    (free : d^2 = d + 2*f)
    (even : 2*s + 1 = f + p + 2*a)
    (odd : 2*t = f + n + 2*b) :
    4*s = d^2-1+4*a ∧ 4*t = d^2-1+4*b := by
  obtain ⟨hp,hn⟩ := ranks d p n f euler size free
  exact ⟨compare d _ _ 1 s a rfl even (by linear_combination hp),
    compare d _ _ 0 t b rfl (by simpa using odd) (by simpa using hn)⟩

#print axioms count
#print axioms ranks
#print axioms compare
#print axioms both
end Jones.OrbitDouble
