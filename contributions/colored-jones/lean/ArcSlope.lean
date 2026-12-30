import TwistRank
import Mathlib.Tactic.Ring

/-!
# Two field ranks along either ray of a marked ribbon presentation

The distant triangle is supplied on the rational side. On the binary side
we use only the adjacent upper bound, comparison and the mod-eight input.
-/
namespace Jones.ArcSlope
open TwistRank
variable {f g : ℕ → ℕ} {d i : ℕ}

theorem adjacent (h : ∀ j, g (j+1) ≤ g j + d) (n : ℕ) :
    g n ≤ g 0 + n*d := by
  induction n with
  | zero => simp
  | succ k ih =>
    rw [Nat.succ_mul]
    have t := h k
    omega

theorem bounds (h : Ray f d) (step : ∀ j, g (j+1) ≤ g j + d)
    (compare : ∀ j, f j ≤ g j) (n : ℕ) :
    n*d ≤ g n + g 0 ∧ g n ≤ g 0 + n*d := by
  have lo := (uniform h n).1
  exact ⟨lo.trans (Nat.add_le_add (compare n) (compare 0)), adjacent step n⟩

theorem exact_binary (h : Ray f (8*i)) (step : ∀ j, g (j+1) ≤ g j + 8*i)
    (compare : ∀ j, f j ≤ g j) (init : g 0 = 1)
    (ribbon : ∀ j, g j % 8 = 1) (n : ℕ) :
    g n = 1 + 8*(n*i) := by
  have b := bounds h step compare n
  rw [show n*(8*i) = 8*(n*i) by ring] at b
  have r := ribbon n
  omega

theorem detect (rank : ∀ n, g n = 1 + 8*(n*i)) {n : ℕ} (pos : n ≠ 0) :
    g n = 1 ↔ i = 0 := by
  rw [rank]
  simp [pos]

theorem even_gain (rank : ∀ n, g n = 1 + 8*(n*i)) (even : i % 2 = 0)
    (essential : i ≠ 0) (n : ℕ) :
    g n % 16 = 1 ∧ 1 + 16*n ≤ g n := by
  obtain ⟨k,hk⟩ : ∃ k, i = 2*k := ⟨i/2, by omega⟩
  rw [rank, hk, show 8*(n*(2*k)) = 16*(n*k) by ring]
  have b := Nat.le_mul_of_pos_right n (show 0 < k by omega)
  omega

#print axioms adjacent
#print axioms bounds
#print axioms exact_binary
#print axioms detect
#print axioms even_gain

end Jones.ArcSlope
