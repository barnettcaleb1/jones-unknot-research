import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Int.Order.Lemmas

/-!
# Variation of Alexander profiles on a finite window

The algebraic step producing intervals from a presentation minor is on paper.
Here arbitrary interval endpoints and multiplicities are allowed. The
window need not contain the support for the upper bounds. Only the lower
bound at a peak requires the two endpoint values to vanish.
-/
namespace Jones.TileVariation
open Finset

/-- Full variation on the edges from z to z+n, without dividing by two. -/
def variation (f : ℤ → ℤ) (z : ℤ) (n : ℕ) : ℤ :=
  ∑ i ∈ range n, |f (z + i + 1) - f (z + i)|

theorem telescope (f : ℤ → ℤ) (z : ℤ) (n : ℕ) :
    (∑ i ∈ range n, (f (z + i + 1) - f (z + i))) = f (z + n) - f z := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [sum_range_succ, ih, Nat.cast_succ, ← add_assoc]
    omega

theorem across (f : ℤ → ℤ) (z : ℤ) (n : ℕ) :
    |f (z + n) - f z| ≤ variation f z n := by
  rw [← telescope]
  exact abs_sum_le_sum_abs _ _

theorem peak (f : ℤ → ℤ) (z : ℤ) (m n : ℕ)
    (left : f z = 0) (right : f (z + ↑(m+n)) = 0) :
    2 * |f (z + m)| ≤ variation f z (m+n) := by
  have l := across f z m
  have r := across f (z+m) n
  rw [left, sub_zero] at l
  rw [Nat.cast_add, ← add_assoc] at right
  rw [right, zero_sub, abs_neg] at r
  have split : variation f z (m+n) = variation f z m + variation f (z+m) n := by
    unfold variation
    rw [sum_range_add]
    simp only [Nat.cast_add, add_assoc]
  rw [split]
  omega

/-- Integer combinations allow cancellation both within and between profiles. -/
theorem combine {ι : Type*} (S : Finset ι) (c : ι → ℤ) (F : ι → ℤ → ℤ)
    (z : ℤ) (n : ℕ) :
    variation (fun s => ∑ i ∈ S, c i * F i s) z n ≤
      ∑ i ∈ S, |c i| * variation (F i) z n := by
  unfold variation
  simp only [mul_sum]
  rw [sum_comm (s := S)]
  apply sum_le_sum
  intro j _
  rw [← sum_sub_distrib]
  simp only [← mul_sub, ← abs_mul]
  exact abs_sum_le_sum_abs _ _

/-- A half-open interval with integer endpoints. -/
def segment (a b s : ℤ) : ℤ := if a ≤ s ∧ s < b then 1 else 0

private def step (a s : ℤ) : ℤ := if a ≤ s then 1 else 0

private theorem step_bound (a z : ℤ) (n : ℕ) :
    variation (step a) z n ≤ 1 := by
  calc
    _ = ∑ i ∈ range n, (step a (z+i+1) - step a (z+i)) := by
      apply sum_congr rfl
      intro i _
      apply abs_of_nonneg
      unfold step
      split_ifs <;> omega
    _ ≤ 1 := by
      rw [telescope]
      unfold step
      split_ifs <;> omega

theorem segment_bound (a b z : ℤ) (n : ℕ) :
    variation (segment a b) z n ≤ 2 := by
  have bound : variation (segment a b) z n ≤ variation (step a) z n +
      variation (step b) z n := by
    unfold variation
    rw [← sum_add_distrib]
    apply sum_le_sum
    intro i _
    unfold segment step
    split_ifs <;> simp <;> omega
  have := step_bound a z n
  have := step_bound b z n
  omega

/-- Intervals are indexed independently, even if their endpoints coincide. -/
def Tiled (f : ℤ → ℤ) (w : ℕ) : Prop :=
  ∃ (k : ℕ) (a b : Fin k → ℤ), k ≤ w ∧
    ∀ s, f s = ∑ i, segment (a i) (b i) s

theorem Tiled.bound {f : ℤ → ℤ} {w : ℕ} (tile : Tiled f w) (z : ℤ) (n : ℕ) :
    variation f z n ≤ 2 * w := by
  obtain ⟨k, a, b, hk, eq⟩ := tile
  have h := combine (univ : Finset (Fin k)) (fun _ => 1)
    (fun i => segment (a i) (b i)) z n
  simp only [one_mul, abs_one, ← eq] at h
  have bnd := sum_le_sum (s := (univ : Finset (Fin k))) fun i _ =>
    segment_bound (a i) (b i) z n
  simp only [sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul] at bnd
  exact h.trans (by omega)

/-- An integer combination costs at most the sum of the widths with
absolute weights, including on a window cutting some of the intervals. -/
theorem tiled_combination {ι : Type*} (S : Finset ι) (c : ι → ℤ)
    (F : ι → ℤ → ℤ) (w : ι → ℕ) (tiles : ∀ i ∈ S, Tiled (F i) (w i))
    (z : ℤ) (n : ℕ) :
    variation (fun s => ∑ i ∈ S, c i * F i s) z n ≤
      2 * ∑ i ∈ S, |c i| * w i := by
  refine (combine S c F z n).trans ?_
  rw [mul_sum]
  apply sum_le_sum
  intro i hi
  rw [mul_left_comm]
  exact mul_le_mul_of_nonneg_left ((tiles i hi).bound z n) (abs_nonneg _)

theorem Tiled.point {f : ℤ → ℤ} {w : ℕ} (tile : Tiled f w) (s : ℤ) :
    f s ≤ w := by
  obtain ⟨k, a, b, hk, eq⟩ := tile
  rw [eq]
  have h := sum_le_sum (s := (univ : Finset (Fin k))) (f := fun i => segment (a i) (b i) s)
    (g := fun _ => (1 : ℤ)) (by intro i _; unfold segment; split <;> omega)
  simp only [sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul, mul_one] at h
  omega

/-- The three profiles are the even part and the two odd parts, expressed
using the two ideal quotients J and J', the common image P, and the
signed Alexander contribution t. This step assumes the profile formulas,
the string decompositions, and the total length identity. -/
theorem mirror_cost (J J' P t : ℤ → ℤ) (e o o' : ℕ) (T : ℤ)
    (even : Tiled (fun s => J s + J' s + P s - t s) e)
    (odd : Tiled (fun s => J' s + P s) o)
    (dual : Tiled (fun s => J s + P s) o')
    (cost : T = 2 * (e : ℤ) + o + o') (z : ℤ) (n : ℕ) :
    2 * variation (fun s => J s + J' s + P s - t s) z n +
      variation (fun s => J' s + P s) z n +
      variation (fun s => J s + P s) z n ≤ 2 * T := by
  have h := even.bound z n
  have k := odd.bound z n
  have l := dual.bound z n
  omega

/-- Pointwise consequence. At Alexander polynomial one the correction t
vanishes, so the two ideal profiles each occur three times and the image
profile occurs four times. -/
theorem mirror_point (J J' P t : ℤ → ℤ) (e o o' : ℕ) (T : ℤ)
    (even : Tiled (fun s => J s + J' s + P s - t s) e)
    (odd : Tiled (fun s => J' s + P s) o)
    (dual : Tiled (fun s => J s + P s) o')
    (cost : T = 2 * (e : ℤ) + o + o') (s : ℤ) :
    3 * (J s + J' s) + 4 * P s - 2 * t s ≤ T := by
  have h := even.point s
  have k := odd.point s
  have l := dual.point s
  omega

private theorem diff_bound (f g h : ℤ → ℤ) (eq : ∀ s, f s - g s = h s)
    (z : ℤ) (n : ℕ) :
    variation h z n ≤ variation f z n + variation g z n := by
  unfold variation
  rw [← sum_add_distrib]
  apply sum_le_sum
  intro i _
  rw [← eq, ← eq, sub_sub_sub_comm]
  exact abs_sub _ _

/-- Eliminate the common image. Only the two ideal profiles and the
Alexander correction need to be known to evaluate this bound. -/
theorem mirror_eliminate (J J' P t : ℤ → ℤ) (e o o' : ℕ) (T : ℤ)
    (even : Tiled (fun s => J s + J' s + P s - t s) e)
    (odd : Tiled (fun s => J' s + P s) o)
    (dual : Tiled (fun s => J s + P s) o')
    (cost : T = 2 * (e : ℤ) + o + o') (z : ℤ) (n : ℕ) :
    variation (fun s => J s - t s) z n + variation (fun s => J' s - t s) z n ≤
      2 * T := by
  have a := diff_bound (fun s => J s + J' s + P s - t s) (fun s => J' s + P s)
    (fun s => J s - t s) (by intro s; omega) z n
  have b := diff_bound (fun s => J s + J' s + P s - t s) (fun s => J s + P s)
    (fun s => J' s - t s) (by intro s; omega) z n
  have := mirror_cost J J' P t e o o' T even odd dual cost z n
  omega

#print axioms telescope
#print axioms across
#print axioms peak
#print axioms combine
#print axioms segment_bound
#print axioms Tiled.bound
#print axioms tiled_combination
#print axioms Tiled.point
#print axioms mirror_cost
#print axioms mirror_point
#print axioms mirror_eliminate
end Jones.TileVariation
