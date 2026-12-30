import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Int.Order.Lemmas
import Mathlib.Tactic.Ring

/-!
# Signed height sum at the Bar-Natan specialization

The geometric comparison, signed local length and decomposition into slots
are inputs. The calculation keeps arbitrary multiplicities and allows
deletion of any subset of second slots at height zero.
-/
namespace Jones.HeightMoment
open Finset

def weight (h : ℤ) : ℤ := if h % 2 = 0 then h / 2 else -(h / 2)

def signed (h l : ℤ) : ℤ := if h % 2 = 0 then l else -l

def even (h : ℤ) : ℤ := if h % 2 = 0 then 1 else 0

def odd (h : ℤ) : ℤ := if h % 2 = 0 then 0 else 1

def pair (f : ℤ → ℤ) (h l : ℤ) (erase : Bool) : ℤ :=
  f h + if erase then 0 else f (h - 2*l - 1)

theorem pair_weight (h l : ℤ) (erase : Bool)
    (ok : erase = true → h - 2*l - 1 = 0) :
    pair weight h l erase = signed h l + even h := by
  cases erase with
  | false =>
    simp only [pair, Bool.false_eq_true, ↓reduceIte, weight, signed, even]
    split_ifs <;> omega
  | true =>
    have h₀ := ok rfl
    simp only [pair, ↓reduceIte, weight, signed, even]
    split_ifs <;> omega

theorem pair_bounds (h l : ℤ) (erase : Bool)
    (ok : erase = true → h - 2*l - 1 = 0) :
    even h ≤ pair even h l erase ∧ pair odd h l erase = 1 := by
  cases erase with
  | false =>
    simp only [pair, Bool.false_eq_true, ↓reduceIte, even, odd]
    split_ifs <;> omega
  | true =>
    have h₀ := ok rfl
    simp only [pair, ↓reduceIte, even, odd]
    split_ifs <;> omega

theorem singleton_weight (i : ℕ) :
    weight (-2 * ((i : ℤ)+1)) = -((i : ℤ)+1) := by
  unfold weight
  split <;> omega

/-- The contribution from the ideal quotient, including the terminal
correction when the last recorded quotient has positive length. -/
theorem telescope (j : ℕ → ℤ) (n : ℕ) :
    (∑ i ∈ range n, (j i - j (i+1)) * weight (-2 * ((i : ℤ)+1))) =
      n * j n - ∑ i ∈ range n, j i := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [sum_range_succ, ih, singleton_weight, sum_range_succ, Nat.cast_succ]
    ring

variable {ι : Type*} [Fintype ι]

/-- Each index represents one graded Y-string. The finite profile b
records the lengths of the Bar-Natan torsion rows in the given window. -/
structure Slots (ι : Type*) [Fintype ι] where
  top : ι → ℤ
  len : ι → ℤ
  pos : ∀ i, 0 < len i
  erase : ι → Bool
  ok : ∀ i, erase i = true → top i - 2 * len i - 1 = 0
  n : ℕ
  j : ℕ → ℤ
  last : j n = 0
  decrease : ∀ i < n, j (i+1) ≤ j i
  window : Finset ℤ
  b : ℤ → ℤ
  count : ∀ f : ℤ → ℤ, (∑ h ∈ window, b h * f h) =
    (∑ i, pair f (top i) (len i) (erase i)) +
    ∑ i ∈ range n, (j i - j (i+1)) * f (-2 * ((i : ℤ)+1))

variable (S : Slots ι)

def rows (f : ℤ → ℤ) : ℤ := ∑ h ∈ S.window, S.b h * f h

def width : ℤ := ∑ i, even (S.top i)

def charge : ℤ :=
  (∑ i, signed (S.top i) (S.len i)) - ∑ i ∈ range S.n, S.j i

theorem gap (i : ι) :
    let second := S.top i - 2 * S.len i - 1
    3 ≤ S.top i - second ∧ (S.top i - second) % 2 = 1 ∧
      (S.erase i = true → 3 ≤ S.top i ∧ S.top i % 2 = 1) := by
  have := S.pos i
  dsimp only
  constructor
  · omega
  constructor
  · omega
  intro e
  have := S.ok i e
  omega

theorem moment (a₂ : ℤ) (localLength : charge S = -a₂) :
    width S = a₂ + rows S weight := by
  unfold rows
  rw [S.count, telescope, S.last, mul_zero]
  have pairs := sum_congr (s₁ := (univ : Finset ι)) rfl fun i _ =>
    pair_weight (S.top i) (S.len i) (S.erase i) (S.ok i)
  rw [pairs, sum_add_distrib]
  unfold charge at localLength
  unfold width
  omega

theorem odd_total : rows S odd = Fintype.card ι := by
  unfold rows
  rw [S.count]
  have pairs := sum_congr (s₁ := (univ : Finset ι)) rfl fun i _ =>
    (pair_bounds (S.top i) (S.len i) (S.erase i) (S.ok i)).2
  have single (i : ℕ) : odd (-2 * ((i : ℤ)+1)) = 0 := by
    unfold odd
    split <;> omega
  rw [pairs]
  simp only [single]
  simp

theorem bounds : 0 ≤ width S ∧ width S ≤ min (rows S even) (rows S odd) := by
  unfold width
  constructor
  · apply sum_nonneg
    intro i _
    unfold even
    split <;> omega
  apply le_min
  · unfold rows
    rw [S.count]
    refine le_add_of_le_of_nonneg ?_ ?_
    · exact sum_le_sum fun i _ =>
        (pair_bounds (S.top i) (S.len i) (S.erase i) (S.ok i)).1
    · apply sum_nonneg
      intro i hi
      refine mul_nonneg (sub_nonneg.mpr (S.decrease i (mem_range.mp hi))) ?_
      unfold even
      split <;> omega
  · rw [odd_total]
    have h := sum_le_sum (s := (univ : Finset ι)) (f := fun i => even (S.top i))
      (g := fun _ => (1 : ℤ)) (by intro i _; unfold even; split <;> omega)
    simpa using h

theorem local_inequality (a₂ : ℤ) (localLength : charge S = -a₂) :
    0 ≤ a₂ + rows S weight ∧
      a₂ + rows S weight ≤ min (rows S even) (rows S odd) := by
  rw [← moment S a₂ localLength]
  exact bounds S

/-- A nonzero odd total and nonpositive Conway coefficient force a
strictly positive local width. -/
theorem strict (a₂ : ℤ) (localLength : charge S = -a₂)
    (nonpos : a₂ ≤ 0) (present : 0 < rows S odd) :
    0 < a₂ + rows S weight := by
  rw [← moment S a₂ localLength]
  by_contra! zero
  have noEven (i : ι) : even (S.top i) = 0 := by
    have h : ∀ j ∈ (univ : Finset ι), 0 ≤ even (S.top j) := by
      intro j _
      unfold even
      split <;> omega
    have bound : even (S.top i) ≤ width S := single_le_sum h (mem_univ i)
    exact le_antisymm (bound.trans zero) (h i (mem_univ i))
  have neg := sum_le_sum (s := (univ : Finset ι))
    (f := fun i => signed (S.top i) (S.len i)) (g := fun _ => (-1 : ℤ)) (by
      intro i _
      have h := noEven i
      have := S.pos i
      unfold even at h
      unfold signed
      split_ifs at h ⊢ <;> omega)
  simp only [sum_const, card_univ, nsmul_eq_mul, mul_neg, mul_one] at neg
  have nn : (∑ i ∈ range S.n,
      (S.j i - S.j (i+1)) * weight (-2 * ((i : ℤ)+1))) ≤ 0 := by
    apply sum_nonpos
    intro i hi
    rw [singleton_weight]
    exact mul_nonpos_of_nonneg_of_nonpos
      (sub_nonneg.mpr (S.decrease i (mem_range.mp hi))) (by omega)
  rw [telescope, S.last, mul_zero] at nn
  rw [odd_total] at present
  unfold charge at localLength
  omega

#print axioms pair_weight
#print axioms pair_bounds
#print axioms singleton_weight
#print axioms telescope
#print axioms gap
#print axioms moment
#print axioms odd_total
#print axioms bounds
#print axioms local_inequality
#print axioms strict
end Jones.HeightMoment
