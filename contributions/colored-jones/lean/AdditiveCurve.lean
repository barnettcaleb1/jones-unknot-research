import Mathlib.Algebra.BigOperators.Group.Finset.Piecewise
import Mathlib.Tactic.Ring

/-! Pole orders, simple principal parts and the grading of the additive fiber. -/
namespace Jones.AdditiveCurve
open Finset

theorem poleOrder (d : ℕ) (h : 2 ≤ d) :
    ∃ a b : ℕ, b ≤ 1 ∧ 2*a+3*b=d := by
  by_cases even : d % 2 = 0
  · exact ⟨d/2,0,by omega,by omega⟩
  · exact ⟨(d-3)/2,1,by omega,by omega⟩

theorem poleUnique (a b c d : ℕ) (h : b ≤ 1) (k : d ≤ 1)
    (e : 2*a+3*b=2*c+3*d) : a=c ∧ b=d := by omega

variable {ι G : Type} [Fintype ι] [DecidableEq ι] [AddCommGroup G]

def secant (r i : ι) (a : G) (j : ι) : G :=
  (if j=i then a else 0) - (if j=r then a else 0)

theorem secantTotal (r i : ι) (a : G) :
    ∑ j, secant r i a j = 0 := by
  simp [secant, sum_sub_distrib, sum_ite_eq']

theorem splitResidues (r : ι) (p : ι → G) (j : ι) :
    (∑ i, secant r i (p i) j) + (if j=r then ∑ i, p i else 0) = p j := by
  by_cases hj : j = r
  · simp [secant, sum_sub_distrib, hj, sum_ite_eq]
  · simp [secant, hj, sum_ite_eq]

theorem secantKernel (r : ι) (p : ι → G) :
    (∑ i, p i) = 0 ↔ ∀ j, (∑ i, secant r i (p i) j) = p j := by
  constructor
  · intro h j
    simpa [h] using splitResidues r p j
  · intro h
    have e := splitResidues r p r
    rw [h, ite_eq_left rfl] at e
    exact add_left_cancel (e.trans (add_zero _).symm)

def weight (A C i t : ℤ) : ℤ := A - (i+C-t)

theorem weightOf (A C i a : ℤ) : weight A C i (C+i-a) = A-a := by
  unfold weight
  omega

theorem differential (A C i t j : ℤ)
    (h : weight A C i t = weight A C (i+j) (t+1)) : j = 1 := by
  unfold weight at h
  omega

theorem separate (A C i k t : ℤ)
    (h : weight A C i t = weight A C k t) : i = k := by
  unfold weight at h
  omega

theorem eulerParity (C i a : ℤ) : (C+i-a)%2=(C+i+a)%2 := by omega

end Jones.AdditiveCurve

#print axioms Jones.AdditiveCurve.poleOrder
#print axioms Jones.AdditiveCurve.poleUnique
#print axioms Jones.AdditiveCurve.secantTotal
#print axioms Jones.AdditiveCurve.splitResidues
#print axioms Jones.AdditiveCurve.secantKernel
#print axioms Jones.AdditiveCurve.weightOf
#print axioms Jones.AdditiveCurve.differential
#print axioms Jones.AdditiveCurve.separate
#print axioms Jones.AdditiveCurve.eulerParity
