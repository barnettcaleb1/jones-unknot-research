import DiagonalCapacity
import SwapJet
import Mathlib.Algebra.Order.BigOperators.Group.Finset

/-!
# Two estimates for binary Khovanov rank

The graded input is two lists of adjacent cancellations with the same
source rank. Row alignment, a top quartet in each indicated degree and
the topological lower bound are separate hypotheses. The last theorem
imports the earlier calculation for the two uniform lists of bars.
-/
namespace Jones.RankComparison
open Finset

/-- Coefficients of the signed quotient are B−A. Every index includes
the multiplicity, there is no positivity assumption on the difference. -/
theorem transport {ι : Type*} [Fintype ι] (A B : ι → ℤ) {f r n : ℤ}
    (ha : ∀ i, 0 ≤ A i) (hb : ∀ i, 0 ≤ B i)
    (first : f = r + 2 * ∑ i, A i) (second : f = n + 2 * ∑ i, B i) :
    r + n + 2 * ∑ i, |B i - A i| ≤ 2*f := by
  have p : (∑ i, |B i - A i|) ≤ ∑ i, (A i + B i) := by
    apply Finset.sum_le_sum
    intro i _
    have := ha i
    have := hb i
    exact abs_le.mpr (by constructor <;> omega)
  rw [Finset.sum_add_distrib] at p
  omega

/-- For any set of pairwise nonconsecutive occupied rows, used here
for a chosen set of top Maslov degrees on a single parity. -/
theorem top_cost {ι : Type*} [Fintype ι] {D : ι → ℤ} {τ : ι → ι}
    (matchings : DiagonalCapacity.Matching D τ) (S : Finset ι)
    (avoid : ∀ i ∈ S, ∀ k ∈ S, D k ≠ D i + 1)
    (m : ℕ) (four : 4*m ≤ S.card) : 8*m ≤ Fintype.card ι + 1 := by
  have e := DiagonalCapacity.capacity matchings S (by
    intro i hi ht
    by_contra ne
    rcases matchings.step i ne with eq | eq
    · exact avoid _ ht _ hi (by omega)
    · exact avoid _ hi _ ht eq)
  omega

/-- Apply the rank threshold to the binary uniform case of the
signed comparison. The lower bound comes from the written Floer
argument. The other hypotheses are the two specialization equations. -/
theorem uniform_floor {ι : Type*} [Fintype ι] (row : ι → ℤ)
    (s l G : ℤ) (hs : 0 < s) (hl : 0 < l)
    (unit : SwapJet.mass row = 1)
    (ht : 0 = 2*s*l*G)
    (hx : (2*s-1)*(2*l-1)*G = 2*SwapJet.defect row)
    (floor : 11 ≤ Fintype.card ι) :
    15 ≤ Fintype.card ι ∧ ((SwapJet.slope row)%2 = 0 → 17 ≤ Fintype.card ι) := by
  have z := SwapJet.zero_jet row s l G hs hl unit ht hx
  unfold Int.ModEq at z
  rcases Int.even_or_odd' (SwapJet.slope row) with ⟨k, hk | hk⟩
  · rw [hk, Int.negOnePow_two_mul, Units.val_one] at z
    omega
  · rw [hk, Int.negOnePow_two_mul_add_one, Units.val_neg, Units.val_one] at z
    omega

#print axioms transport
#print axioms top_cost
#print axioms uniform_floor

end Jones.RankComparison
