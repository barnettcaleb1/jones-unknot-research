import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Finite weighted variance with a distinguished unit value

These ordered-field statements formalize only the finite probability
calculation. No knot, surgery, or infinite-measure assertion is assumed.
-/
namespace Jones.WhiteheadVariance

open Finset

variable {ι R : Type*} [DecidableEq ι]
  [Field R] [LinearOrder R] [IsStrictOrderedRing R]

def mean (S : Finset ι) (p x : ι → R) : R :=
  ∑ i ∈ S, p i * x i

def variance (S : Finset ι) (p x : ι → R) : R :=
  (∑ i ∈ S, p i * x i ^ 2) - (mean S p x) ^ 2

def unitDeviation (S : Finset ι) (p x : ι → R) : R :=
  ∑ i ∈ S, p i * (x i - 1) ^ 2

omit [DecidableEq ι] [LinearOrder R] [IsStrictOrderedRing R] in
theorem weighted_square_expansion (S : Finset ι) (p x : ι → R) (a : R) :
    (∑ i ∈ S, p i * (x i - a) ^ 2) =
      (∑ i ∈ S, p i * x i ^ 2) -
        2 * a * mean S p x + a ^ 2 * (∑ i ∈ S, p i) := by
  calc
    _ = ∑ i ∈ S,
        (p i * x i ^ 2 - (2 * a) * (p i * x i) + a ^ 2 * p i) := by
      apply sum_congr rfl
      intro i _
      ring
    _ = _ := by
      rw [sum_add_distrib, sum_sub_distrib, ← mul_sum, ← mul_sum]
      rfl

omit [DecidableEq ι] [LinearOrder R] [IsStrictOrderedRing R] in
/-- The usual variance is the weighted sum of centered squares. -/
theorem variance_eq_centered (S : Finset ι) (p x : ι → R)
    (htotal : ∑ i ∈ S, p i = 1) :
    variance S p x = ∑ i ∈ S, p i * (x i - mean S p x) ^ 2 := by
  rw [weighted_square_expansion, htotal]
  unfold variance
  ring

omit [DecidableEq ι] [LinearOrder R] [IsStrictOrderedRing R] in
/-- The squared distance from one splits into variance and squared bias. -/
theorem unitDeviation_eq_variance_add_bias (S : Finset ι) (p x : ι → R)
    (htotal : ∑ i ∈ S, p i = 1) :
    unitDeviation S p x = variance S p x + (mean S p x - 1) ^ 2 := by
  unfold unitDeviation
  rw [weighted_square_expansion, htotal]
  unfold variance
  ring

omit [DecidableEq ι] in
theorem weighted_cauchy (S : Finset ι) (p x : ι → R)
    (hp : ∀ i ∈ S, 0 ≤ p i) :
    (mean S p x) ^ 2 ≤ (∑ i ∈ S, p i) * ∑ i ∈ S, p i * x i ^ 2 := by
  exact sum_sq_le_sum_mul_sum_of_sq_le_mul S hp
    (fun i hi => mul_nonneg (hp i hi) (sq_nonneg (x i)))
    (fun i _ => le_of_eq (by ring))

/-- Sharp comparison when a distinguished atom has value one.
Only nonnegativity of all weights is required for the inequalities. -/
theorem sharp_bounds (S : Finset ι) (p x : ι → R) (j : ι)
    (hj : j ∈ S) (hp : ∀ i ∈ S, 0 ≤ p i)
    (htotal : ∑ i ∈ S, p i = 1) (hxj : x j = 1) :
    p j * unitDeviation S p x ≤ variance S p x ∧
      variance S p x ≤ unitDeviation S p x := by
  have hsplit := unitDeviation_eq_variance_add_bias S p x htotal
  have hmass : (∑ i ∈ S.erase j, p i) = 1 - p j := by
    have h := add_sum_erase S p hj
    rw [htotal] at h
    linarith
  have hmean : mean (S.erase j) p (fun i => x i - 1) = mean S p x - 1 := by
    have herase := add_sum_erase S (fun i => p i * (x i - 1)) hj
    have hfull : (∑ i ∈ S, p i * (x i - 1)) = mean S p x - 1 := by
      simp_rw [mul_sub, mul_one]
      rw [sum_sub_distrib, htotal]
      rfl
    simpa [mean, hxj, hfull] using herase
  have hsquare : (∑ i ∈ S.erase j, p i * (x i - 1) ^ 2) =
      unitDeviation S p x := by
    have h := add_sum_erase S (fun i => p i * (x i - 1) ^ 2) hj
    simpa [unitDeviation, hxj] using h
  have hcs := weighted_cauchy (S.erase j) p (fun i => x i - 1)
    (fun i hi => hp i (mem_of_mem_erase hi))
  rw [hmass, hmean, hsquare] at hcs
  constructor
  · nlinarith
  · nlinarith [sq_nonneg (mean S p x - 1)]

omit [DecidableEq ι] in
theorem unitDeviation_eq_zero_iff (S : Finset ι) (p x : ι → R)
    (hp : ∀ i ∈ S, 0 < p i) :
    unitDeviation S p x = 0 ↔ ∀ i ∈ S, x i = 1 := by
  constructor
  · intro hzero
    have hterms : ∀ i ∈ S, 0 ≤ p i * (x i - 1) ^ 2 :=
      fun i hi => mul_nonneg (hp i hi).le (sq_nonneg _)
    have hz := (sum_eq_zero_iff_of_nonneg hterms).mp hzero
    intro i hi
    have hs : (x i - 1) ^ 2 = 0 :=
      (mul_eq_zero.mp (hz i hi)).resolve_left (ne_of_gt (hp i hi))
    have hsub : x i - 1 = 0 := sq_eq_zero_iff.mp hs
    linarith
  · intro hx
    unfold unitDeviation
    apply sum_eq_zero
    intro i hi
    simp [hx i hi]

/-- Positive masses and one unit-valued atom make vanishing rigid. -/
theorem variance_eq_zero_iff (S : Finset ι) (p x : ι → R) (j : ι)
    (hj : j ∈ S) (hp : ∀ i ∈ S, 0 < p i)
    (htotal : ∑ i ∈ S, p i = 1) (hxj : x j = 1) :
    variance S p x = 0 ↔ ∀ i ∈ S, x i = 1 := by
  have hb := sharp_bounds S p x j hj (fun i hi => (hp i hi).le) htotal hxj
  constructor
  · intro hv
    have hnonneg : 0 ≤ unitDeviation S p x :=
      sum_nonneg fun i hi => mul_nonneg (hp i hi).le (sq_nonneg _)
    have hz : unitDeviation S p x = 0 := by
      nlinarith [hp j hj]
    exact (unitDeviation_eq_zero_iff S p x hp).mp hz
  · intro hx
    rw [variance_eq_centered S p x htotal]
    have hm : mean S p x = 1 := by
      unfold mean
      calc
        (∑ i ∈ S, p i * x i) = ∑ i ∈ S, p i := by
          apply sum_congr rfl
          intro i hi
          rw [hx i hi, mul_one]
        _ = 1 := htotal
    apply sum_eq_zero
    intro i hi
    simp [hx i hi, hm]

omit [LinearOrder R] [IsStrictOrderedRing R] in
/-- Two-point distributions attain the coefficient at the distinguished atom. -/
theorem two_point_lower_attained (a b : R) :
    (a * (1 : R) ^ 2 + (1 - a) * b ^ 2) -
        (a * 1 + (1 - a) * b) ^ 2 =
      a * (a * (1 - 1) ^ 2 + (1 - a) * (b - 1) ^ 2) := by
  ring

#print axioms weighted_square_expansion
#print axioms variance_eq_centered
#print axioms unitDeviation_eq_variance_add_bias
#print axioms weighted_cauchy
#print axioms sharp_bounds
#print axioms unitDeviation_eq_zero_iff
#print axioms variance_eq_zero_iff
#print axioms two_point_lower_attained

end Jones.WhiteheadVariance
