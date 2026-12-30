import Mathlib.Data.Int.Order.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Int.Interval
import Mathlib.Data.Fintype.Card

/-!
# Counting quantum cuts with the lower sums of the Smith exponents

Each matched edge is indexed once by ι. Its source and target are
separate injections into the exterior lists, so repeated quantum degrees
count with multiplicity. A cut at z charges an edge exactly when
y ≤ z < x + L. All cuts below may be restricted to any finite subset.

The lower sums hypothesis is the input from homogeneous minors, with
unit Smith factors included as exponents zero. The matching and the
polynomial comparison that produce those inputs remain on paper.
-/
namespace Jones.QuantumCuts
open Finset

variable {ι α β : Type*} [Fintype ι] [Fintype α] [Fintype β]

/-- Exterior slots at or below the specified quantum index. -/
def below (a : α → ℤ) (z : ℤ) : ℤ :=
  ((univ.filter fun i => a i ≤ z).card : ℤ)

/-- Exterior slots strictly above the specified quantum index. -/
def above (a : α → ℤ) (z : ℤ) : ℤ :=
  ((univ.filter fun i => z < a i).card : ℤ)

theorem below_le (a : α → ℤ) (s : ι ↪ α) (z : ℤ) :
    below (a ∘ s) z ≤ below a z := by
  unfold below
  apply Int.ofNat_le.mpr
  refine card_le_card_of_injOn s ?_ (s.injective.injOn)
  intro i hi
  exact mem_filter.mpr ⟨mem_univ _, (mem_filter.mp hi).2⟩

theorem above_le (a : α → ℤ) (s : ι ↪ α) (z : ℤ) :
    above (a ∘ s) z ≤ above a z := by
  unfold above
  apply Int.ofNat_le.mpr
  refine card_le_card_of_injOn s ?_ (s.injective.injOn)
  intro i hi
  exact mem_filter.mpr ⟨mem_univ _, (mem_filter.mp hi).2⟩

def charge (x y L z : ℤ) : ℤ :=
  if y ≤ z ∧ z < x + L then 1 else 0

def need (p : α → ℤ) (o : β → ℤ) (r L z : ℤ) : ℤ :=
  max (r - below p (z-L) - above o z) 0

theorem cut (p : α → ℤ) (o : β → ℤ) (s : ι ↪ α) (t : ι ↪ β) (L z : ℤ) :
    need p o (Fintype.card ι) L z ≤ ∑ i, charge (p (s i)) (o (t i)) L z := by
  have pt (i : ι) :
      (1 : ℤ) ≤ (if (p ∘ s) i ≤ z-L then 1 else 0) +
        (if z < (o ∘ t) i then 1 else 0) + charge (p (s i)) (o (t i)) L z := by
    simp only [Function.comp_apply, charge]
    split_ifs <;> omega
  have h := sum_le_sum (s := univ) fun i _ => pt i
  rw [sum_add_distrib, sum_add_distrib, ← sum_filter, ← sum_filter] at h
  simp only [sum_const, card_univ, nsmul_eq_mul, mul_one] at h
  have a := below_le p s (z-L)
  have b := above_le o t z
  unfold need below above at *
  apply max_le
  · omega
  · exact sum_nonneg fun i _ => by unfold charge; split <;> omega

/-- An edge can be charged at most once for each integer in its interval. -/
theorem edge (Z : Finset ℤ) (x y L : ℤ) :
    ∑ z ∈ Z, charge x y L z ≤ max (L - (y - x)) 0 := by
  unfold charge
  rw [← sum_filter]
  have h : (Z.filter fun z => y ≤ z ∧ z < x + L) ⊆ Ico y (x+L) :=
    fun _ hz => mem_Ico.mpr (mem_filter.mp hz).2
  have k := card_le_card h
  rw [Int.card_Ico] at k
  simp only [sum_const, nsmul_eq_mul, mul_one]
  omega

theorem gaps (p : α → ℤ) (o : β → ℤ) (s : ι ↪ α) (t : ι ↪ β)
    (L : ℤ) (Z : Finset ℤ) :
    ∑ z ∈ Z, need p o (Fintype.card ι) L z ≤
      ∑ i, max (L - (o (t i) - p (s i))) 0 := by
  have h := sum_le_sum (s := Z) fun z _ => cut p o s t L z
  rw [sum_comm] at h
  exact h.trans (sum_le_sum fun i _ => edge Z (p (s i)) (o (t i)) L)

/-- Index-free lower prefix bounds. For each k, the k smallest gaps
sum to at least the sum of the k smallest shifted exponents.
The witnesses B can always be the indices of those k exponents. -/
def LowerSums (g e : ι → ℤ) : Prop :=
  ∀ A : Finset ι, ∃ B : Finset ι, A.card = B.card ∧
    (∑ i ∈ B, (e i + 2)) ≤ ∑ i ∈ A, g i

theorem prefix_bound (g e : ι → ℤ) (lower : LowerSums g e) (l : ℤ) :
    ∑ i, max (l + 2 - g i) 0 ≤ (Fintype.card ι : ℤ) * l - ∑ i, min l (e i) := by
  let A := univ.filter fun i => g i < l + 2
  obtain ⟨B, hcard, h⟩ := lower A
  calc
    _ = ∑ i ∈ A, (l + 2 - g i) := by
      unfold A
      rw [sum_filter]
      exact sum_congr rfl fun i _ => by split <;> omega
    _ ≤ ∑ i ∈ B, (l + 2 - (e i + 2)) := by
      rw [sum_sub_distrib, sum_sub_distrib, sum_const, sum_const, hcard]
      exact sub_le_sub_left h _
    _ ≤ ∑ i ∈ B, (l - min l (e i)) := sum_le_sum fun i _ => by omega
    _ ≤ ∑ i, (l - min l (e i)) :=
      sum_le_sum_of_subset_of_nonneg (subset_univ B) fun _ _ _ => by omega
    _ = _ := by simp [sum_sub_distrib]

theorem quantum_cuts (p : α → ℤ) (o : β → ℤ) (s : ι ↪ α) (t : ι ↪ β)
    (e : ι → ℤ) (lower : LowerSums (fun i => o (t i) - p (s i)) e)
    (l : ℤ) (Z : Finset ℤ) :
    ∑ z ∈ Z, need p o (Fintype.card ι) (l+2) z ≤
      (Fintype.card ι : ℤ) * l - ∑ i, min l (e i) :=
  (gaps p o s t (l+2) Z).trans (prefix_bound _ e lower l)

theorem partition (a : α → ℤ) (z : ℤ) :
    below a z + above a z = (Fintype.card α : ℤ) := by
  have h := sum_filter_add_sum_filter_not (univ : Finset α)
    (fun i => a i ≤ z) (fun _ => (1 : ℤ))
  simp only [not_le, sum_const, nsmul_eq_mul, mul_one, card_univ] at h
  exact h

/-- When the Jones polynomial is one, each initial segment of the
even histogram has the odd count plus the contribution of the origin.
An error m allows m replacements of even slots. -/
def HistogramBound (p : α → ℤ) (o : β → ℤ) (m : ℤ) : Prop :=
  ∀ z : ℤ, |below p z - below o z - (if 0 ≤ z then 1 else 0)| ≤ m

/-- Direction from even to odd. Only the odd histogram is used on the left. -/
theorem to_odd (p : α → ℤ) (o : β → ℤ) (s : ι ↪ α) (t : ι ↪ β)
    (e : ι → ℤ) (lower : LowerSums (fun i => o (t i) - p (s i)) e)
    (m : ℤ) (hist : HistogramBound p o m) (l : ℤ) (Z : Finset ℤ) :
    ∑ z ∈ Z, max ((Fintype.card ι : ℤ) - Fintype.card β +
      (below o z - below o (z-(l+2))) - (if 0 ≤ z-(l+2) then 1 else 0) - m) 0 ≤
      (Fintype.card ι : ℤ) * l - ∑ i, min l (e i) := by
  refine le_trans ?_ (quantum_cuts p o s t e lower l Z)
  apply sum_le_sum
  intro z _
  have a := (le_abs_self _).trans (hist (z-(l+2)))
  have b := partition o z
  unfold need
  omega

/-- Direction from odd to even. The even histogram has one extra slot. -/
theorem to_even (p : α → ℤ) (o : β → ℤ) (s : ι ↪ β) (t : ι ↪ α)
    (e : ι → ℤ) (lower : LowerSums (fun i => p (t i) - o (s i)) e)
    (size : Fintype.card α = Fintype.card β + 1)
    (m : ℤ) (hist : HistogramBound p o m) (l : ℤ) (Z : Finset ℤ) :
    ∑ z ∈ Z, max ((Fintype.card ι : ℤ) - Fintype.card β +
      (below o z - below o (z-(l+2))) - (if z < 0 then 1 else 0) - m) 0 ≤
      (Fintype.card ι : ℤ) * l - ∑ i, min l (e i) := by
  refine le_trans ?_ (quantum_cuts o p s t e lower l Z)
  apply sum_le_sum
  intro z _
  have a := (neg_le_abs _).trans (hist z)
  have b := partition p z
  unfold need
  split_ifs at * <;> omega

#print axioms below_le
#print axioms above_le
#print axioms cut
#print axioms edge
#print axioms gaps
#print axioms prefix_bound
#print axioms quantum_cuts
#print axioms partition
#print axioms to_odd
#print axioms to_even
end Jones.QuantumCuts
