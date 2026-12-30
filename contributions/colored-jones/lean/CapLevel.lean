import LeeLevel
import Mathlib.Tactic.LinearCombination

/-! # Weights in the two-parameter cap
Use a=q/2, u of degree (2,1), v of degree (-1,-1).
-/
namespace Jones.CapLevel
open Jones.SpectralLevel
noncomputable def G (θ h a : ℝ) : ℝ := 2*a-h-θ*(h-a)
def Entry (i j : ℕ) (dh da h a H A : ℝ) : Prop :=
  H + 2 * i - j = h + dh ∧ A + i - j = a + da

variable {θ h a H A dh da : ℝ} {i j : ℕ}

theorem weight (θ : ℝ) (deg : Entry i j dh da h a H A) :
    G θ H A - G θ h a = G θ dh da + j + θ*i := by
  unfold G
  linear_combination -(1+θ)*deg.1 + (2+θ)*deg.2

theorem term (ht : 0 ≤ θ) (deg : Entry i j 0 0 h a H A) :
    G θ h a ≤ G θ H A := by
  have w := weight θ deg
  unfold G at *
  linarith [mul_nonneg ht (Nat.cast_nonneg (α := ℝ) i), Nat.cast_nonneg (α := ℝ) j]

theorem budget {r R : ℝ} (ht : 0 ≤ θ) (hi : 1 ≤ i) (hj : i = 1 → 2 ≤ j)
    (hr : r ≤ R) (h1 : R ≤ θ + 2) (h2 : R ≤ 2*θ) :
    0 ≤ (j : ℝ) - r + θ*i := by
  by_cases e : i = 1
  · have hj' : (2 : ℝ) ≤ j := by exact_mod_cast hj e
    rw [e, Nat.cast_one]
    linarith
  · have hi' : (2 : ℝ) ≤ i := by exact_mod_cast (show 2 ≤ i by omega)
    linarith [mul_le_mul_of_nonneg_left hi' ht, Nat.cast_nonneg (α := ℝ) j]

theorem cancel_pair {r R : ℝ} (ht : 0 ≤ θ) (hi : 1 ≤ i) (hj : i = 1 → 2 ≤ j)
    (hr : r ≤ R) (h1 : R ≤ θ + 2) (h2 : R ≤ 2*θ)
    (hh : H + 2*i - j + r = h) (ha : A + i - j + r = a) :
    G θ h a ≤ G θ H A := by
  have eq : G θ H A - G θ h a = (j : ℝ) - r + θ*i := by
    unfold G
    linear_combination -(1+θ)*hh + (2+θ)*ha
  linarith [budget ht hi hj hr h1 h2]

variable {F I J : Type*} [Field F] [Fintype I] {s t : ℝ}
    {d : Diff F I} {e : Diff F J} {x : I → F} {y : J → F}

theorem comparison (ht : 0 ≤ θ) (h a : I → ℝ) (H A : J → ℝ)
    (M : Matrix J I F)
    (hs : ∀ j i, M j i ≠ 0 → ∃ r l, Entry r l 0 0 (h i) (a i) (H j) (A j))
    (hx : AtLeast (fun i => G θ (h i) (a i)) s x) :
    AtLeast (fun j => G θ (H j) (A j)) s (M.mulVec x) := by
  rw [← add_zero s]
  refine LeeLevel.matrix_atLeast M ?_ hx
  intro j i ne
  obtain ⟨r,l,deg⟩ := hs j i ne
  rw [add_zero]
  exact term ht deg

theorem tensor_level (h a : I → ℝ) (H A : J → ℝ)
    (hx : Best d (fun i => G θ (h i) (a i)) s x)
    (hy : Best e (fun j => G θ (H j) (A j)) t y) (sgn : I → F) :
    Best (total d e sgn)
      (fun ij => G θ (h ij.1 + H ij.2) (a ij.1 + A ij.2)) (s+t) (tensor x y) := by
  have hh := hx.tensor_best hy sgn
  have add : ∀ h a H A, G θ (h+H) (a+A) = G θ h a + G θ H A := by
    intros
    unfold G
    ring
  simp_rw [add]
  exact hh

#print axioms weight
#print axioms term
#print axioms budget
#print axioms cancel_pair
#print axioms comparison
#print axioms tensor_level
end Jones.CapLevel
