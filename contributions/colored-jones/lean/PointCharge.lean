import HeightMoment
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Two local signed lengths from the Hilbert function

We double the Hilbert polynomials to work over the integers.
The inputs include the Euler specializations, the eventual length
decomposition and the contribution of the knot Floer point.
-/
namespace Jones.PointCharge
open Finset

def tower (m : ℤ) : ℤ := (m+1)*(m+2)

theorem slots {ι : Type*} (s : Finset ι) (w a : ι → ℤ) (m z : ℤ)
    (rank : ∑ i ∈ s, w i = 1)
    (d₁ : ∑ i ∈ s, w i * a i = 0)
    (d₂ : ∑ i ∈ s, w i * a i ^ 2 = -6*z) :
    ∑ i ∈ s, w i * tower (m+a i) = tower m - 6*z := by
  have one (i : ι) : w i * tower (m+a i) =
      tower m * w i + (2*m+3) * (w i*a i) + w i*a i^2 := by
    unfold tower
    ring
  simp_rw [one]
  rw [sum_add_distrib, sum_add_distrib, ← mul_sum, ← mul_sum, rank, d₁, d₂]
  ring

theorem charges (m d p q z : ℤ) (atP : p = -z)
    (at_m : tower m - 6*z = tower (m+d) + 2*(p+2*q))
    (at_next : tower (m+1) - 6*z = tower (m+1+d) + 2*(p+2*q)) :
    d = 0 ∧ q = -z := by
  unfold tower at *
  have hz : d = 0 := by linarith only [at_m, at_next]
  subst d
  exact ⟨rfl, by linarith⟩

/-- The denominator-cleared signed moment gives a congruence without
knowing the two lower supports. The integer C is the signed kernel rank. -/
theorem residue (p q n z m c : ℤ) (total : p+q = 2*n)
    (first : m = -p*q*z - n*c) :
    n ∣ m - q^2*z := by
  refine ⟨-2*q*z-c, ?_⟩
  rw [first, show p = 2*n-q by linarith]
  ring

theorem diagonal (T v M z e o : ℤ) (length : T+v = 2*(e+o))
    (moment : 2*M+v*(v+1) = -2*z-2*(e-o)) :
    4*e = T-v^2-2*M-2*z := by
  linarith

open Jones.HeightMoment

/-- Combining the Hilbert calculation with the height identity and the
diagonal Floer moment. The separated minor bound e ≤ width is an input. -/
theorem between {ι : Type*} [Fintype ι] (S : Slots ι)
    (m d p z T v M e o : ℤ) (atP : p = -z)
    (at_m : tower m - 6*z = tower (m+d) + 2*(p+2*charge S))
    (at_next : tower (m+1) - 6*z = tower (m+1+d) + 2*(p+2*charge S))
    (len : T+v = 2*(e+o)) (wt : 2*M+v*(v+1) = -2*z-2*(e-o))
    (sep : e ≤ width S) :
    T-v^2-2*M-2*z ≤ 4*(z + rows S weight) ∧
    z + rows S weight ≤ min (rows S even) (rows S odd) := by
  have q := (charges m d p _ z atP at_m at_next).2
  rw [← moment S z q, ← diagonal T v M z e o len wt]
  exact ⟨by linarith, (bounds S).2⟩

#print axioms between
#print axioms slots
#print axioms charges
#print axioms residue
#print axioms diagonal
end Jones.PointCharge
