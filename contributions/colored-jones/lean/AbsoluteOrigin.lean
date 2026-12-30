import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Ring

/-!
# The absolute origin from two signed counts

The two splittings need only use the same multiset of slots. They can use
different pairings, and their surviving slots can differ. The application
supplies both splittings, upper bounds from a common generic differential,
the Jones derivative identity, and the signed torsion length identity.
All target counts include pairs of length zero.
-/
namespace Jones.AbsoluteOrigin

variable {ι κ η : Type*} {even : ι → Bool}

/-- An even survivor and pairs of opposite parities.
The Boolean in a pair is false at its source and true at its target. -/
structure Pairing (even : ι → Bool) (κ : Type*) where
  slot : Option (κ × Bool) ≃ ι
  survivor : even (slot none) = true
  opposite : ∀ j, even (slot (some (j, false))) = !even (slot (some (j, true)))

def sign (p : Bool) : ℤ := if p then 1 else -1

namespace Pairing

def src (P : Pairing even κ) (j : κ) := P.slot (some (j, false))
def tgt (P : Pairing even κ) (j : κ) := P.slot (some (j, true))

variable [Fintype κ]

/-- Count pairs by target parity, with true denoting even. -/
def rank (P : Pairing even κ) (p : Bool) : ℤ :=
  ∑ j, if even (P.tgt j) = p then 1 else 0

theorem rank_sum (P : Pairing even κ) :
    P.rank true + P.rank false = Fintype.card κ := by
  unfold rank
  rw [← Finset.sum_add_distrib]
  have h : ∀ j, (if even (P.tgt j) = true then (1 : ℤ) else 0) +
      (if even (P.tgt j) = false then 1 else 0) = 1 := by
    intro j
    cases even (P.tgt j) <;> rfl
  simp only [h, Finset.sum_const, Finset.card_univ, nsmul_eq_mul, mul_one]

theorem rank_diff (P : Pairing even κ) :
    ∑ j, sign (even (P.tgt j)) = P.rank true - P.rank false := by
  unfold rank
  rw [← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro j _
  cases even (P.tgt j) <;> rfl

variable [Fintype ι]

theorem size (P : Pairing even κ) :
    2 * (P.rank true + P.rank false) + 1 = Fintype.card ι := by
  rw [P.rank_sum, ← Fintype.card_congr P.slot, Fintype.card_option, Fintype.card_prod]
  simp [mul_comm]

/-- The signed moment of a grading depends only on the survivor and
the jumps, weighted by target sign. -/
theorem moment (P : Pairing even κ) (d : ι → ℤ) (jump : κ → ℤ)
    (step : ∀ j, d (P.tgt j) = d (P.src j) + jump j) :
    ∑ i, sign (even i) * d i =
      d (P.slot none) + ∑ j, sign (even (P.tgt j)) * jump j := by
  rw [← P.slot.sum_comp (fun i => sign (even i) * d i),
    Fintype.sum_option, Fintype.sum_prod_type, P.survivor]
  simp only [show sign true = 1 by rfl, one_mul]
  congr 1
  apply Finset.sum_congr rfl
  intro j _
  rw [Fintype.sum_bool]
  change sign (even (P.tgt j)) * d (P.tgt j) + sign (even (P.src j)) * d (P.src j) = _
  have opp : sign (even (P.src j)) = -sign (even (P.tgt j)) := by
    unfold src tgt
    rw [P.opposite]
    cases even (P.slot (some (j, true))) <;> rfl
  rw [opp, step]
  ring

/-- Any common parity rank bounds subject to the square-zero dimension
bound are attained by both splittings. -/
theorem common_ranks [Fintype η] (P : Pairing even κ) (Q : Pairing even η)
    (R : Bool → ℤ) (pBound : ∀ p, P.rank p ≤ R p) (qBound : ∀ p, Q.rank p ≤ R p)
    (cap : 2 * (R true + R false) ≤ Fintype.card ι) :
    P.rank = R ∧ Q.rank = R := by
  have pe := pBound true
  have po := pBound false
  have qe := qBound true
  have qo := qBound false
  have ps := P.size
  have qs := Q.size
  constructor <;> funext p <;> cases p <;> omega

end Pairing

/-- The grading discrepancy equals the signed quantum moment.
Here the diagonal grade is a − h and the surviving diagonal is v + c. -/
theorem discrepancy [Fintype ι] [Fintype κ] [Fintype η]
    (B : Pairing even κ) (D : Pairing even η) (R : Bool → ℤ)
    (bBound : ∀ p, B.rank p ≤ R p) (dBound : ∀ p, D.rank p ≤ R p)
    (cap : 2 * (R true + R false) ≤ Fintype.card ι)
    (a h : ι → ℤ) (ℓ : η → ℤ) (v c : ℤ)
    (height : ∀ j, h (B.tgt j) = h (B.src j) + 1)
    (bFree : h (B.slot none) = 0)
    (diagonal : ∀ j, a (D.tgt j) - h (D.tgt j) =
      a (D.src j) - h (D.src j) + (ℓ j - 1))
    (dFree : a (D.slot none) - h (D.slot none) = v + c)
    (lengths : ∑ j, sign (even (D.tgt j)) * ℓ j = -v) :
    c = ∑ i, sign (even i) * a i := by
  obtain ⟨bRank, dRank⟩ := B.common_ranks D R bBound dBound cap
  have bh := B.moment h (fun _ => 1) height
  have dh := D.moment (fun i => a i - h i) (fun j => ℓ j - 1) diagonal
  simp only [bFree, mul_one, B.rank_diff, bRank] at bh
  simp only [mul_sub, mul_one, Finset.sum_sub_distrib, dFree, lengths,
    D.rank_diff, dRank] at dh
  omega

theorem origin [Fintype ι] [Fintype κ] [Fintype η]
    (B : Pairing even κ) (D : Pairing even η) (R : Bool → ℤ)
    (bBound : ∀ p, B.rank p ≤ R p) (dBound : ∀ p, D.rank p ≤ R p)
    (cap : 2 * (R true + R false) ≤ Fintype.card ι)
    (a h : ι → ℤ) (ℓ : η → ℤ) (v c : ℤ)
    (height : ∀ j, h (B.tgt j) = h (B.src j) + 1)
    (bFree : h (B.slot none) = 0)
    (diagonal : ∀ j, a (D.tgt j) - h (D.tgt j) =
      a (D.src j) - h (D.src j) + (ℓ j - 1))
    (dFree : a (D.slot none) - h (D.slot none) = v + c)
    (lengths : ∑ j, sign (even (D.tgt j)) * ℓ j = -v)
    (derivative : ∑ i, sign (even i) * a i = 0) : c = 0 :=
  (discrepancy B D R bBound dBound cap a h ℓ v c height bFree diagonal dFree lengths).trans
    derivative

#print axioms Pairing.rank_sum
#print axioms Pairing.rank_diff
#print axioms Pairing.size
#print axioms Pairing.moment
#print axioms Pairing.common_ranks
#print axioms discrepancy
#print axioms origin

end Jones.AbsoluteOrigin
