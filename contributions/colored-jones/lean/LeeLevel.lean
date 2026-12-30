import SpectralLevel
import Mathlib.Data.Matrix.Mul
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-!
# Level estimates for the mixed survivor

Use the symmetric parameter r of degree (2m,m) for m equal groups of strands,
and z of degree (0,-1). The geometric hypotheses supply the indicated
homogeneous entries before specialization. Only the existence of a contributing
monomial at each nonzero entry of the resulting matrix is required here.
-/

namespace Jones.LeeLevel

open Jones.SpectralLevel

noncomputable def level (m : ℕ) (θ h a : ℝ) : ℝ :=
  2 * a - (1 + θ / m) * h

/-- The output generator has the map degree minus the coefficient degree. -/
def Term (m c j : ℕ) (dh da h a H A : ℝ) : Prop :=
  H + 2 * m * j = h + dh ∧ A + m * j - c = a + da

variable {m c j : ℕ} {θ g h a H A : ℝ}

theorem map_shift (hm : 0 < m) (θ : ℝ) (d : Term m c j 0 (-g) h a H A) :
    level m θ H A - level m θ h a = -2 * g + 2 * c + 2 * θ * j := by
  have hm' : (m : ℝ) ≠ 0 := by exact_mod_cast hm.ne'
  have hh : H = h - 2 * m * j := by linarith [d.1]
  have ha : A = a - g - m * j + c := by linarith [d.2]
  unfold level
  rw [hh, ha]
  field_simp
  ring

theorem connection_shift (hm : 0 < m) (θ : ℝ)
    (d : Term m c j (-2 * m) (-(m : ℝ) - 1) h a H A) :
    level m θ H A - level m θ h a = 2 * c - 2 + 2 * θ * (j + 1) := by
  have hm' : (m : ℝ) ≠ 0 := by exact_mod_cast hm.ne'
  have hh : H = h - 2 * m - 2 * m * j := by linarith [d.1]
  have ha : A = a - m - 1 - m * j + c := by linarith [d.2]
  unfold level
  rw [hh, ha]
  field_simp
  ring

theorem map_bound (hm : 0 < m) (hθ : 0 ≤ θ) (d : Term m c j 0 (-g) h a H A) :
    level m θ h a + -2 * g ≤ level m θ H A := by
  have cj : 0 ≤ (c : ℝ) + θ * j := add_nonneg (Nat.cast_nonneg _)
    (mul_nonneg hθ (Nat.cast_nonneg _))
  linarith [map_shift hm θ d]

theorem connection_bound (hm : 0 < m) (hθ : 1 ≤ θ)
    (d : Term m c j (-2 * m) (-(m : ℝ) - 1) h a H A) :
    level m θ h a ≤ level m θ H A := by
  have cj : 0 ≤ (c : ℝ) + θ * j := add_nonneg (Nat.cast_nonneg _)
    (mul_nonneg (by linarith) (Nat.cast_nonneg _))
  linarith [connection_shift hm θ d]

variable {F I J : Type*} [Field F] [Fintype I] {w : I → ℝ} {v : J → ℝ}
  {x : I → F} {s δ : ℝ}

/-- Transfer an entrywise filtration bound to an arbitrary vector. -/
theorem matrix_atLeast (M : Matrix J I F)
    (bound : ∀ y i, M y i ≠ 0 → w i + δ ≤ v y) (hx : AtLeast w s x) :
    AtLeast v (s + δ) (M.mulVec x) := by
  intro y hy
  change ∑ i, M y i * x i = 0
  apply Finset.sum_eq_zero
  intro i _
  by_cases hi : M y i = 0
  · rw [hi, zero_mul]
  · rw [hx i (by linarith [bound y i hi]), mul_zero]

theorem map_atLeast (hm : 0 < m) (hθ : 0 ≤ θ)
    (h a : I → ℝ) (H A : J → ℝ) (M : Matrix J I F)
    (deg : ∀ y i, M y i ≠ 0 → ∃ c j, Term m c j 0 (-g) (h i) (a i) (H y) (A y))
    (hx : AtLeast (fun i => level m θ (h i) (a i)) s x) :
    AtLeast (fun y => level m θ (H y) (A y)) (s - 2 * g) (M.mulVec x) := by
  rw [sub_eq_add_neg, ← neg_mul]
  refine matrix_atLeast M ?_ hx
  intro y i hi
  obtain ⟨_, _, d⟩ := deg y i hi
  exact map_bound hm hθ d

theorem connection_atLeast (hm : 0 < m) (hθ : 1 ≤ θ)
    (h a : I → ℝ) (M : Matrix I I F)
    (deg : ∀ y i, M y i ≠ 0 →
      ∃ c j, Term m c j (-2 * m) (-(m : ℝ) - 1) (h i) (a i) (h y) (a y))
    (hx : AtLeast (fun i => level m θ (h i) (a i)) s x) :
    AtLeast (fun i => level m θ (h i) (a i)) s (M.mulVec x) := by
  rw [← add_zero s]
  refine matrix_atLeast M ?_ hx
  intro y i hi
  obtain ⟨_, _, d⟩ := deg y i hi
  rw [add_zero]
  exact connection_bound hm hθ d

/-- A finite scalar combination of ordered products of connection matrices
preserves the level. The empty word supplies the identity term. -/
theorem ordered_atLeast {L K : Type*} (hm : 0 < m) (hθ : 1 ≤ θ)
    (h a : I → ℝ) (M : L → Matrix I I F)
    (deg : ∀ l y i, M l y i ≠ 0 →
      ∃ c j, Term m c j (-2 * m) (-(m : ℝ) - 1) (h i) (a i) (h y) (a y))
    (hx : AtLeast (fun i => level m θ (h i) (a i)) s x)
    (terms : Finset K) (coeff : K → F) (word : K → List L) :
    AtLeast (fun i => level m θ (h i) (a i)) s
      (∑ k ∈ terms, coeff k • (word k).foldr (fun l y => (M l).mulVec y) x) := by
  have product (ls : List L) :
      AtLeast (fun i => level m θ (h i) (a i)) s
        (ls.foldr (fun l y => (M l).mulVec y) x) := by
    induction ls with
    | nil => exact hx
    | cons l ls ih => exact connection_atLeast hm hθ h a (M l) (deg l) ih
  intro i hi
  rw [Finset.sum_apply]
  apply Finset.sum_eq_zero
  intro k _
  rw [Pi.smul_apply, product (word k) i hi, smul_zero]

#print axioms map_shift
#print axioms connection_shift
#print axioms map_bound
#print axioms connection_bound
#print axioms matrix_atLeast
#print axioms map_atLeast
#print axioms connection_atLeast
#print axioms ordered_atLeast
end Jones.LeeLevel
