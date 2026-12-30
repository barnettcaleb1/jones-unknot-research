import Mathlib.Algebra.CharZero.Infinite
import Mathlib.Algebra.Module.Submodule.Union
import Mathlib.Algebra.Module.LinearMap.Rat
import Mathlib.LinearAlgebra.AffineSpace.AffineSubspace.Defs
import Mathlib.Tactic.Ring

/-!
A sum of H affinely spanning sets over the rationals escapes any H proper
affine hyperplanes. The sets need not be finite. Mixed differences lower the
degree, and differences in a single direction detect the leading term.
-/
namespace Jones.Hyperplane
open Finset
variable {V ι : Type*} [AddCommGroup V]

private def step (f : V → ℚ) (u w : V) : V → ℚ := fun x => f (x + u) - f (x + w)

/-- Degree at most n in the sense of vanishing iterated differences. -/
private def Deg : ℕ → (V → ℚ) → Prop
  | 0, f => ∀ x y, f x = f y
  | n + 1, f => ∀ u w, Deg n (step f u w)

private def diff (v : V) : ℕ → (V → ℚ) → V → ℚ
  | 0, f => f
  | n + 1, f => step (diff v n f) v 0

private lemma deg_step {n : ℕ} {f : V → ℚ} (hf : Deg (n + 1) f) (u w : V) :
    Deg n (step f u w) := by
  rw [Deg] at hf
  exact hf u w

private lemma deg_add {n : ℕ} {f g : V → ℚ} (hf : Deg n f) (hg : Deg n g) :
    Deg n (fun x => f x + g x) := by
  induction n generalizing f g with
  | zero =>
    rw [Deg] at *
    intro x y
    rw [hf x y, hg x y]
  | succ n ih =>
    rw [Deg]
    intro u w
    convert ih (deg_step hf u w) (deg_step hg u w) using 1
    funext x
    simp only [step]
    ring

private lemma deg_shift {n : ℕ} {f : V → ℚ} (hf : Deg n f) (c : ℚ) (u : V) :
    Deg n (fun x => c * f (x + u)) := by
  induction n generalizing f with
  | zero =>
    rw [Deg] at *
    intro x y
    rw [hf (x + u) (y + u)]
  | succ n ih =>
    rw [Deg]
    intro a b
    convert ih (deg_step hf a b) using 1
    funext x
    simp only [step, add_right_comm x a u, add_right_comm x b u]
    ring

private lemma diff_step (v : V) (n : ℕ) (f : V → ℚ) (u w : V) :
    diff v n (step f u w) = step (diff v n f) u w := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [diff, ih, diff]
    funext x
    simp only [step, add_zero, add_right_comm x v u, add_right_comm x v w]
    ring

private lemma diff_const (v : V) {n : ℕ} {f : V → ℚ} (hf : Deg n f) (x y : V) :
    diff v n f x = diff v n f y := by
  induction n generalizing f with
  | zero =>
    rw [Deg] at hf
    exact hf x y
  | succ n ih =>
    rw [diff, ← diff_step]
    exact ih (deg_step hf v 0)

variable [Module ℚ V]

private lemma deg_mul {n : ℕ} {f : V → ℚ} (hf : Deg n f) (a : V →ₗ[ℚ] ℚ) (b : ℚ) :
    Deg (n + 1) (fun x => (a x + b) * f x) := by
  induction n generalizing f b with
  | zero =>
    rw [Deg] at hf
    rw [Deg]
    intro u w
    rw [Deg]
    intro x y
    simp only [step, map_add, hf (x + u) 0, hf (x + w) 0, hf (y + u) 0, hf (y + w) 0]
    ring
  | succ n ih =>
    rw [Deg]
    intro u w
    convert deg_add (ih (deg_step hf u w) (a w + b)) (deg_shift hf (a u - a w) u) using 1
    funext x
    simp only [step, map_add]
    ring

/-- Constant first differences make g affine over the rationals. Equal values
on the spanning set then force its linear part to vanish. -/
private lemma affine_const {S : Set V} {g : V → ℚ} (hs : affineSpan ℚ S = ⊤)
    (ha : ∀ u w x y, step g u w x = step g u w y)
    (hz : ∀ u ∈ S, ∀ w ∈ S, g u = g w) (v : V) : g v = g 0 := by
  let L : V →+ ℚ := {
    toFun := fun x => g x - g 0
    map_zero' := sub_self _
    map_add' := by
      intro x y
      have ht := ha y 0 x 0
      simp only [step, zero_add, add_zero] at ht
      change g (x + y) - g 0 = (g x - g 0) + (g y - g 0)
      rw [← ht]
      ring }
  have hk : vectorSpan ℚ S ≤ L.toRatLinearMap.ker := by
    rw [vectorSpan_def, Submodule.span_le]
    intro z h
    obtain ⟨u, hu, w, hw, rfl⟩ := Set.mem_vsub.mp h
    change L (u - w) = 0
    rw [map_sub]
    change (g u - g 0) - (g w - g 0) = 0
    rw [hz u hu w hw, sub_self]
  rw [AffineSubspace.vectorSpan_eq_top_of_affineSpan_eq_top ℚ V V hs] at hk
  exact sub_eq_zero.mp (show L v = 0 from hk (Submodule.mem_top))

/-- Vanishing on all sums kills the highest directional difference. Remove
one set by differencing at two of its points, then extend by affine span. -/
private lemma sample_zero (S : ι → Set V) (v : V) (T : Finset ι) (f : V → ℚ)
    (hs : ∀ i ∈ T, affineSpan ℚ (S i) = ⊤) (hf : Deg T.card f)
    (hz : ∀ x : ι → V, (∀ i ∈ T, x i ∈ S i) → f (∑ i ∈ T, x i) = 0) :
    diff v T.card f 0 = 0 := by
  classical
  induction T using Finset.induction_on generalizing f with
  | empty =>
    simpa [diff] using hz (fun _ => 0) (by simp)
  | @insert i T hi ih =>
    rw [card_insert_of_notMem hi] at hf ⊢
    have h₀ (u : V) (hu : u ∈ S i) (x : ι → V) (hx : ∀ j ∈ T, x j ∈ S j) :
        f ((∑ j ∈ T, x j) + u) = 0 := by
      have h := hz (Function.update x i u) (by
        intro j hj
        rcases mem_insert.mp hj with rfl | hj
        · rwa [Function.update_self]
        · rw [Function.update_of_ne (ne_of_mem_of_not_mem hj hi)]
          exact hx j hj)
      rw [sum_insert hi, Function.update_self, add_comm] at h
      have eq : ∑ j ∈ T, Function.update x i u j = ∑ j ∈ T, x j := by
        apply sum_congr rfl
        exact fun _ hj => Function.update_of_ne (ne_of_mem_of_not_mem hj hi) _ _
      rwa [eq] at h
    rw [diff]
    simp only [step, zero_add]
    apply sub_eq_zero.mpr
    refine affine_const (hs i (mem_insert_self i T)) ?_ ?_ v
    · intro u w x y
      rw [← diff_step]
      exact diff_const v (deg_step hf u w) x y
    · intro u hu w hw
      have eq := ih (step f u w) (fun j hj => hs j (mem_insert_of_mem hj))
        (deg_step hf u w) (by
          intro x hx
          simp only [step, h₀ u hu x hx, h₀ w hw x hx, sub_self])
      rw [diff_step] at eq
      apply sub_eq_zero.mp
      simpa [step] using eq

/-- Discrete product rule when the first factor is affine. -/
private lemma diff_mul (a : V →ₗ[ℚ] ℚ) (b : ℚ) (f : V → ℚ) (v : V) (n : ℕ) (x : V) :
    diff v (n + 1) (fun y => (a y + b) * f y) x =
      (a x + b) * diff v (n + 1) f x + ((n : ℚ) + 1) * a v * diff v n f (x + v) := by
  induction n generalizing x with
  | zero =>
    simp only [diff, step, map_add, add_zero, Nat.cast_zero]
    ring
  | succ n ih =>
    rw [diff]
    simp only [step, add_zero, ih, map_add, Nat.cast_succ]
    simp only [diff, step, add_zero]
    ring

/-- The highest difference of a product is nonzero when every linear part
is nonzero on the common direction. Each factor contributes the current
number of factors times its value on that direction. -/
private lemma product (a : ι → V →ₗ[ℚ] ℚ) (b : ι → ℚ) (T : Finset ι)
    (v : V) (hv : ∀ i ∈ T, a i v ≠ 0) :
    Deg T.card (fun x => ∏ i ∈ T, (a i x + b i)) ∧
    diff v T.card (fun x => ∏ i ∈ T, (a i x + b i)) 0 ≠ 0 := by
  classical
  induction T using Finset.induction_on with
  | empty =>
    simp only [prod_empty, card_empty, diff, Deg, ne_eq, one_ne_zero, not_false_eq_true,
      and_true]
    exact fun _ _ => True.intro
  | @insert i T hi ih =>
    obtain ⟨hd, hn⟩ := ih (fun j hj => hv j (mem_insert_of_mem hj))
    simp only [prod_insert hi, card_insert_of_notMem hi]
    refine ⟨deg_mul hd (a i) (b i), ?_⟩
    rw [diff_mul, diff, step, zero_add, zero_add, diff_const v hd v 0, sub_self,
      mul_zero, zero_add]
    have hc : (T.card : ℚ) + 1 ≠ 0 := by
      rw [← Nat.cast_succ]
      exact Nat.cast_ne_zero.mpr (Nat.succ_ne_zero _)
    exact mul_ne_zero (mul_ne_zero hc (hv i (mem_insert_self i T))) hn

/-- Choose one point of each set that affinely spans the space. Their sum
can avoid a prescribed family of proper affine hyperplanes with the same
number of indices. The sets and the forms need no relation to each other. -/
theorem avoid (S : ι → Set V) (a : ι → V →ₗ[ℚ] ℚ) (b : ι → ℚ) (T : Finset ι)
    (hs : ∀ i ∈ T, affineSpan ℚ (S i) = ⊤) (ha : ∀ i ∈ T, a i ≠ 0) :
    ∃ x : ι → V, (∀ i ∈ T, x i ∈ S i) ∧ ∀ i ∈ T, a i (∑ j ∈ T, x j) + b i ≠ 0 := by
  classical
  obtain ⟨v, hv⟩ := Module.Dual.exists_forall_ne_zero_of_forall_exists
    (fun i : ↥T => a i.val) (by
      intro i
      by_contra! h
      exact ha i.val i.property (LinearMap.ext h))
  obtain ⟨hd, hn⟩ := product a b T v (fun i hi => hv ⟨i, hi⟩)
  by_contra! h
  apply hn
  refine sample_zero S v T _ hs hd ?_
  intro x hx
  obtain ⟨i, hi, he⟩ := h x hx
  exact prod_eq_zero hi he

#print axioms avoid
end Jones.Hyperplane
