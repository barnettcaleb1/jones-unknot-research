import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Topology.Algebra.InfiniteSum.Real
import Mathlib.Tactic.Linarith

/-!
# A positive Gram form on odd squares

The weights and convergence of each series are inputs. The proof uses that
a nonzero polynomial cannot vanish on all the distinct odd squares.
-/

namespace Jones.SurgeryGram

def node (n : ℕ) : ℝ := (2 * (n : ℝ) + 1) ^ 2

theorem node_strictMono : StrictMono node := by
  apply strictMono_nat_of_lt_succ
  intro n
  simp only [node, Nat.cast_add, Nat.cast_one]
  nlinarith [Nat.cast_nonneg (α := ℝ) n]

variable {P : Polynomial ℝ} {w : ℕ → ℝ}

theorem eval_ne_zero (hP : P ≠ 0) : ∃ n, P.eval (node n) ≠ 0 := by
  by_contra h
  apply hP
  apply P.eq_zero_of_infinite_isRoot
  apply (Set.infinite_range_of_injective node_strictMono.injective).mono
  rintro _ ⟨n, rfl⟩
  exact not_not.mp fun hn => h ⟨n, hn⟩

/-- The full weighted sum dominates each weighted evaluation. -/
theorem point_le (hw : ∀ n, 0 ≤ w n)
    (hs : Summable fun n => w n * (P.eval (node n)) ^ 2) (i : ℕ) :
    w i * (P.eval (node i)) ^ 2 ≤ ∑' n, w n * (P.eval (node n)) ^ 2 :=
  hs.le_tsum i fun j _ => mul_nonneg (hw j) (sq_nonneg _)

theorem gram_pos (hP : P ≠ 0) (hw : ∀ n, 0 < w n)
    (hs : Summable fun n => w n * (P.eval (node n)) ^ 2) :
    0 < ∑' n, w n * (P.eval (node n)) ^ 2 := by
  obtain ⟨i, hi⟩ := eval_ne_zero hP
  exact lt_of_lt_of_le (mul_pos (hw i) (sq_pos_of_ne_zero hi))
    (point_le (fun n => (hw n).le) hs i)

/-- A geometric majorant of the subtracted weights suffices. -/
theorem weights_pos {g h : ℕ → ℝ} {c r : ℝ} (hr : 0 < r)
    (hg : ∀ n, g n = c * r ^ n) (hh : ∀ n, h n ≤ h 0 * r ^ n)
    (hzero : h 0 < 2 * c) (n : ℕ) : 0 < 2 * g n - h n := by
  rw [sub_pos, hg n, ← mul_assoc]
  exact lt_of_le_of_lt (hh n) (mul_lt_mul_of_pos_right hzero (pow_pos hr n))

#print axioms point_le
#print axioms gram_pos
#print axioms weights_pos

end Jones.SurgeryGram
