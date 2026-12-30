import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Int.Order.Lemmas
import Mathlib.Tactic.Ring

/-!
# Prefix dominance for the tensor rule on bar counts

Index i represents the threshold i+1. Every assertion uses a finite cutoff n,
so eventual vanishing is unnecessary. The identification of these functions
with counts of geometric bars and the two tensor rules are inputs.
-/
namespace Jones.PrefixTensor
open Finset

abbrev Sequence := ℕ → ℤ

def deficit (f g : Sequence) (n : ℕ) : ℤ :=
  ∑ i ∈ range n, (g i - f i)

structure Tail (f : Sequence) : Prop where
  nonneg : ∀ i, 0 ≤ f i
  step : ∀ i, f (i+1) ≤ f i

structure Comparison (f g : Sequence) : Prop where
  left : Tail f
  right : Tail g
  pref : ∀ n, 0 ≤ deficit f g n

variable {f g u v w : Sequence}

theorem Tail.add (hf : Tail f) (hu : Tail u) : Tail (f + u) where
  nonneg i := add_nonneg (hf.nonneg i) (hu.nonneg i)
  step i := add_le_add (hf.step i) (hu.step i)

theorem Tail.mul (hf : Tail f) (hu : Tail u) : Tail (f * u) where
  nonneg i := mul_nonneg (hf.nonneg i) (hu.nonneg i)
  step i := mul_le_mul (hf.step i) (hu.step i) (hu.nonneg (i+1)) (hf.nonneg i)

theorem deficit_add (f g u v : Sequence) (n : ℕ) :
    deficit (f + u) (g + v) n = deficit f g n + deficit u v n := by
  unfold deficit
  rw [← sum_add_distrib]
  apply sum_congr rfl
  intro i _
  simp only [Pi.add_apply]
  ring

theorem Comparison.add (a : Comparison f g) (b : Comparison u v) :
    Comparison (f + u) (g + v) where
  left := a.left.add b.left
  right := a.right.add b.right
  pref n := by
    rw [deficit_add]
    exact add_nonneg (a.pref n) (b.pref n)

theorem summation_by_parts (f g w : Sequence) (n : ℕ) :
    (∑ i ∈ range n, (g i - f i) * w i) =
      (∑ i ∈ range n, deficit f g (i+1) * (w i - w (i+1))) +
        deficit f g n * w n := by
  induction n with
  | zero => simp [deficit]
  | succ n ih =>
    have step : deficit f g (n+1) = deficit f g n + (g n - f n) :=
      sum_range_succ _ n
    rw [sum_range_succ, ih, sum_range_succ, step]
    ring

/-- For i < n the last drop to zero is taken at i = n-1. -/
def clippedDrop (w : Sequence) (n i : ℕ) : ℤ :=
  w i - if i+1 < n then w (i+1) else 0

def weighted (f g w : Sequence) (n : ℕ) : ℤ :=
  ∑ i ∈ range n, deficit f g (i+1) * clippedDrop w n i

theorem weighted_eq (f g w : Sequence) (n : ℕ) :
    weighted f g w n = ∑ i ∈ range n, (g i - f i) * w i := by
  have h := summation_by_parts f g (fun i => if i < n then w i else 0) n
  simp only [lt_self_iff_false, ↓reduceIte, mul_zero, add_zero] at h
  unfold weighted
  refine Eq.trans ?_ (Eq.trans h.symm ?_)
  · apply sum_congr rfl
    intro i hi
    simp only [clippedDrop, mem_range.mp hi, ↓reduceIte]
  · apply sum_congr rfl
    intro i hi
    simp only [mem_range.mp hi, ↓reduceIte]

theorem Tail.drop_nonneg (hw : Tail w) (n i : ℕ) : 0 ≤ clippedDrop w n i := by
  unfold clippedDrop
  apply sub_nonneg.mpr
  split
  · exact hw.step i
  · exact hw.nonneg i

theorem weighted_nonneg (a : Comparison f g) (hw : Tail w) (n : ℕ) :
    0 ≤ weighted f g w n :=
  sum_nonneg fun i _ => mul_nonneg (a.pref (i+1)) (hw.drop_nonneg n i)

def Gain (f g w : Sequence) (n : ℕ) : Prop :=
  ∃ i < n, 0 < deficit f g (i+1) ∧ 0 < clippedDrop w n i

theorem weighted_pos (a : Comparison f g) (hw : Tail w) (n : ℕ) :
    0 < weighted f g w n ↔ Gain f g w n := by
  unfold weighted Gain
  rw [sum_pos_iff_of_nonneg (fun i _ => mul_nonneg (a.pref (i+1)) (hw.drop_nonneg n i))]
  constructor
  · rintro ⟨i, hi, h⟩
    refine ⟨i, mem_range.mp hi, ?_⟩
    exact (mul_pos_iff.mp h).resolve_right fun hneg => (not_lt_of_ge (a.pref _)) hneg.1
  · rintro ⟨i, hi, ha, hb⟩
    exact ⟨i, mem_range.mpr hi, mul_pos ha hb⟩

theorem product_deficit (f g u v : Sequence) (n : ℕ) :
    deficit (f * u) (g * v) n = weighted f g v n + weighted u v f n := by
  rw [weighted_eq, weighted_eq, ← sum_add_distrib]
  apply sum_congr rfl
  intro i _
  simp only [Pi.mul_apply]
  ring

theorem Comparison.mul (a : Comparison f g) (b : Comparison u v) :
    Comparison (f * u) (g * v) where
  left := a.left.mul b.left
  right := a.right.mul b.right
  pref n := by
    rw [product_deficit]
    exact add_nonneg (weighted_nonneg a b.right n) (weighted_nonneg b a.left n)

theorem product_strict (a : Comparison f g) (b : Comparison u v) (n : ℕ) :
    0 < deficit (f * u) (g * v) n ↔ Gain f g v n ∨ Gain u v f n := by
  rw [product_deficit, ← weighted_pos a b.right, ← weighted_pos b a.left]
  have h₁ := weighted_nonneg a b.right n
  have h₂ := weighted_nonneg b a.left n
  omega

/-- The two parities each receive the full product of total counts. -/
abbrev Profile := Bool → Sequence

def total (F : Profile) : Sequence := F false + F true

def tensor (F U : Profile) (p : Bool) : Sequence :=
  (F p + U p) + total F * total U

variable {F G U V : Profile}

theorem tensor_comparison (a : ∀ p, Comparison (F p) (G p))
    (b : ∀ p, Comparison (U p) (V p)) (p : Bool) :
    Comparison (tensor F U p) (tensor G V p) :=
  ((a p).add (b p)).add (((a false).add (a true)).mul ((b false).add (b true)))

theorem tensor_strict (a : ∀ p, Comparison (F p) (G p))
    (b : ∀ p, Comparison (U p) (V p)) (p : Bool) (n : ℕ) :
    0 < deficit (tensor F U p) (tensor G V p) n ↔
      0 < deficit (F p) (G p) n ∨ 0 < deficit (U p) (V p) n ∨
      Gain (total F) (total G) (total V) n ∨
      Gain (total U) (total V) (total F) n := by
  have A : Comparison (total F) (total G) := (a false).add (a true)
  have B : Comparison (total U) (total V) := (b false).add (b true)
  unfold tensor
  rw [deficit_add, deficit_add, ← product_strict A B]
  have h₁ := (a p).pref n
  have h₂ := (b p).pref n
  have h₃ := (A.mul B).pref n
  omega

theorem square_gain (a : Comparison f g) (n : ℕ) :
    (∑ i ∈ range n, (g i - f i)^2) ≤ deficit (f * f) (g * g) n := by
  have eq : deficit (f * f) (g * g) n =
      (∑ i ∈ range n, (g i - f i)^2) + 2 * weighted f g f n := by
    rw [weighted_eq, mul_sum, ← sum_add_distrib]
    apply sum_congr rfl
    intro i _
    simp only [Pi.mul_apply]
    ring
  rw [eq]
  have := weighted_nonneg a a.left n
  omega

theorem square_strict (a : Comparison f g) {n i : ℕ} (hi : i < n) (hne : f i ≠ g i) :
    0 < deficit (f * f) (g * g) n := by
  apply lt_of_lt_of_le _ (square_gain a n)
  exact sum_pos' (fun _ _ => sq_nonneg _)
    ⟨i, mem_range.mpr hi, sq_pos_of_ne_zero (sub_ne_zero.mpr hne.symm)⟩

#print axioms summation_by_parts
#print axioms weighted_eq
#print axioms weighted_pos
#print axioms product_deficit
#print axioms Comparison.mul
#print axioms product_strict
#print axioms tensor_comparison
#print axioms tensor_strict
#print axioms square_gain
#print axioms square_strict
end Jones.PrefixTensor
