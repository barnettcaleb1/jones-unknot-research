import Mathlib.Algebra.BigOperators.Ring.Finset
import HiddenFloor

/-!
# Three lengths separated by the parity of the receiving generator

The order on pairs, and the two slope and one Euler identities, come
from the written comparison. All bounds below use *total* lengths.
-/
namespace Jones.BarCost

structure Pair where
  even : ℤ
  odd : ℤ

def cost (p : Pair) := p.even + p.odd
def bias (p : Pair) := p.even - p.odd
def covers (p q : Pair) := q.even ≤ p.even ∧ q.odd ≤ p.odd

theorem gap {p q : Pair} (h : covers p q) :
    cost q + |bias p - bias q| ≤ cost p := by
  rw [← le_sub_iff_add_le', abs_le]
  unfold covers at h
  unfold bias cost
  omega

theorem chain {B A T : Pair} {s τ v : ℤ}
    (ba : covers B A) (at' : covers A T)
    (bs : bias B = s) (aa : bias A = τ) (tv : bias T = -v) :
    cost T + |τ + v| + |s - τ| ≤ cost B := by
  have g := gap ba
  have h := gap at'
  rw [bs, aa] at g
  rw [aa, tv, show τ - -v = τ + v by omega] at h
  omega

theorem jones_floor (L : HiddenFloor.Lengths) {B A T : Pair} {s τ v : ℤ}
    (ba : covers B A) (at' : covers A T)
    (bs : bias B = s) (aa : bias A = τ) (tv : bias T = -v)
    (even : T.even = (L.e:ℤ) + L.p)
    (odd : T.odd = (L.e:ℤ) + L.o) :
    max 6 (max (8 - |v|) (4 + |v|)) + |τ + v| + |s - τ| ≤ cost B := by
  have h := chain ba at' bs aa tv
  unfold bias at tv
  have h' := HiddenFloor.bounds L (cost T) v (by unfold cost; omega) (by omega)
  omega

/-- A Bar-Natan bar of length n may not be replaced by a claim about
a particular Floer bar. Instead minimize a prefix plus a tail price. -/
theorem truncated {ι : Type*} [Fintype ι] (a b : ι → ℤ) (l : ℤ)
    (h : ∃ S : Finset ι, (∀ i ∈ S, b i ≤ l) ∧ (∀ i ∉ S, l ≤ b i) ∧
       ∃ R : Finset ι, R.card = S.card ∧ (∑ i ∈ R, a i) ≤ ∑ i ∈ S, b i) :
    ∑ i, min l (a i) ≤ ∑ i, min l (b i) := by
  classical
  obtain ⟨S, hs, ht, R, he, hp⟩ := h
  rw [← Finset.sum_add_sum_compl R, ← Finset.sum_add_sum_compl S]
  apply add_le_add
  · calc
      _ ≤ ∑ i ∈ R, a i := Finset.sum_le_sum fun i _ => min_le_right _ _
      _ ≤ ∑ i ∈ S, b i := hp
      _ = _ := Finset.sum_congr rfl fun i hi => (min_eq_right (hs i hi)).symm
  · calc
      _ ≤ ∑ _i ∈ Rᶜ, l := Finset.sum_le_sum fun _ _ => min_le_left _ _
      _ = ∑ _i ∈ Sᶜ, l := by simp only [Finset.sum_const, Finset.card_compl, he]
      _ = _ := Finset.sum_congr rfl fun i hi =>
        (min_eq_left (ht i (Finset.mem_compl.mp hi))).symm

open Finset SlopeBudget

def edgeLoss (h : ℕ → ℤ) (m : ℕ) : ℤ :=
  ∑ j ∈ range m, ((m:ℤ)-j)*|bend h j|

theorem slopeSum (h : ℕ → ℤ) (m : ℕ) :
    ∑ j ∈ range m, bend h j = h 1 - h 0 + h m - h (m+1) := by
  induction m with
  | zero => simp
  | succ m ih =>
    rw [sum_range_succ, ih, bend, show m.succ + 1 = m + 2 from rfl]
    change h 1 - h 0 + h m - h (m + 1) + (2*h (m+1) - h m - h (m+2)) = h 1 - h 0 + h (m+1) - h (m+2)
    omega

theorem to_axis (h : ℕ → ℤ) (m : ℕ) (zh : h 0 = 0) :
    ∑ j ∈ range m, ((m:ℤ)-j)*bend h j = ((m:ℤ)+1)*h 1 - h (m+1) := by
  have eq : ∀ j : ℕ, (m:ℤ)-j = (m+1:ℤ)-(j+1:ℤ) := by intro j; omega
  simp_rw [eq, sub_mul]
  rw [sum_sub_distrib, ← mul_sum, slopeSum]
  change _ - partialSum h m = _
  rw [telescope, zh]
  ring

/-- Samples are scaled by m+1. The cost is the total of the changes of
slope weighted by distance from the midpoint on the left half. -/
theorem jump_gap (h g : ℕ → ℤ) (m : ℕ) (zh : h 0 = 0) (zg : g 0 = 0)
    (ch : ∀ j < m, 0 ≤ bend h j) (cg : ∀ j < m, 0 ≤ bend g j) :
    h (m+1) + g (m+1) + edgeLoss (fun i => h i - g i) m ≤
      ((m:ℤ)+1)*(h 1 + g 1) := by
  have a : edgeLoss (fun i => h i - g i) m ≤
      ∑ j ∈ range m, ((m:ℤ)-j)*(bend h j + bend g j) := by
    apply sum_le_sum
    intro j hj
    have hj' := mem_range.mp hj
    apply mul_le_mul_of_nonneg_left _ (by omega)
    have p := ch j hj'
    have q := cg j hj'
    simp only [bend] at p q ⊢
    exact abs_le.mpr (by constructor <;> omega)
  simp_rw [mul_add] at a
  rw [sum_add_distrib, to_axis h m zh, to_axis g m zg] at a
  rw [mul_add]
  omega

#print axioms slopeSum
#print axioms to_axis
#print axioms jump_gap
#print axioms gap
#print axioms chain
#print axioms jones_floor
#print axioms truncated
end Jones.BarCost
