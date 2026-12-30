import Mathlib.Data.ZMod.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

/-!
# Arithmetic of the prime Galois average

The input rows are integer coefficient sums in each residue class. The
Turaev–Viro formula, Fourier orthogonality, and the Jones derivative
identities supplying the three moment equations remain on paper.
-/
namespace Jones.Galois
open Finset

variable {κ : Type*} [Fintype κ] [DecidableEq κ]

def pair (a b x : κ) : ℤ :=
  (if x = a then 1 else 0) - (if x = b then 1 else 0)

private theorem row_shape (r : κ → ℤ) (h : ∑ x, r x = 0) (nz : ∃ x, r x ≠ 0) :
    2 ≤ ∑ x, r x ^ 2 ∧ ((∑ x, r x ^ 2) = 2 → ∃ a b, r = pair a b) := by
  obtain ⟨a, ha⟩ := nz
  have ex : ∃ b, b ≠ a ∧ r b ≠ 0 := by
    by_contra! hn
    apply ha
    exact (sum_eq_single a (fun b _ hb => hn b hb) (by simp)).symm.trans h
  obtain ⟨b, hba, hb⟩ := ex
  have split (g : κ → ℤ) :
      ∑ x, g x = g a + (g b + ∑ x ∈ (univ.erase a).erase b, g x) := by
    rw [add_sum_erase _ _ (show b ∈ univ.erase a by simp [hba]),
        add_sum_erase _ _ (mem_univ a)]
  have hA := sq_pos_of_ne_zero ha
  have hB := sq_pos_of_ne_zero hb
  have lo : 0 ≤ ∑ x ∈ (univ.erase a).erase b, r x ^ 2 :=
    sum_nonneg fun _ _ => sq_nonneg _
  rw [split (fun x => r x ^ 2)]
  refine ⟨by omega, ?_⟩
  intro he
  have zero : ∑ x ∈ (univ.erase a).erase b, r x ^ 2 = 0 := by omega
  have van : ∀ x ∈ (univ.erase a).erase b, r x = 0 := by
    intro x hx
    exact sq_eq_zero_iff.mp ((sum_eq_zero_iff_of_nonneg (fun _ _ => sq_nonneg _)).mp zero x hx)
  rw [split r, sum_eq_zero van] at h
  have shape (x : κ) (hx : x ≠ a) (hy : x ≠ b) : r x = 0 := van x (by simp [hx, hy])
  rcases sq_eq_one_iff.mp (show r a ^ 2 = 1 by omega) with pos | neg
  · refine ⟨a, b, ?_⟩
    funext x
    by_cases hx : x = a
    · simp [hx, pair, pos, Ne.symm hba]
    by_cases hy : x = b
    · simp [hy, pair, show r b = -1 by omega, hba]
    simp [pair, hx, hy, shape x hx hy]
  · refine ⟨b, a, ?_⟩
    funext x
    by_cases hx : x = a
    · simp [hx, pair, neg, Ne.symm hba]
    by_cases hy : x = b
    · simp [hy, pair, show r b = 1 by omega, hba]
    simp [pair, hx, hy, shape x hx hy]

variable {k : Type*} [Field k] [Fintype k] [DecidableEq k]

private theorem pair_moment (a b : k) (f : k → k) :
    ∑ x, (pair a b x : k) * f x = f a - f b := by
  simp [pair, sub_mul, ite_mul, sum_sub_distrib]

/-- Minimum row cost and its rigidity over any finite field of odd characteristic. -/
theorem row_rigidity (n : k) (r : k → ℤ) (hn : 2 * n ≠ 0)
    (h : ∑ x, r x = 0) (u : ∑ x, (r x : k) * x = 2 * n)
    (v : ∑ x, (r x : k) * x ^ 2 = 0) :
    2 ≤ ∑ x, r x ^ 2 ∧ ((∑ x, r x ^ 2) = 2 → r = pair n (-n)) := by
  have nz : ∃ x, r x ≠ 0 := by
    by_contra! hz
    exact hn (u.symm.trans (by simp [hz]))
  obtain ⟨lo, shape⟩ := row_shape r h nz
  refine ⟨lo, fun he => ?_⟩
  obtain ⟨a,b,rfl⟩ := shape he
  have hu := (pair_moment a b (fun x => x)).symm.trans u
  have hv := (pair_moment a b (fun x => x ^ 2)).symm.trans v
  have hsum : a + b = 0 := by
    apply (mul_eq_zero.mp (show (a - b) * (a + b) = 0 by rwa [mul_comm, ← sq_sub_sq])).resolve_left
    rwa [hu]
  have two : (2 : k) ≠ 0 := left_ne_zero_of_mul hn
  have ha : a = n := by
    apply mul_left_cancel₀ two
    calc
      2 * a = a - b + (a + b) := by ring
      _ = 2 * n := by rw [hu, hsum, add_zero]
  have hb : b = -n := by rw [ha, add_eq_zero_iff_neg_eq] at hsum; exact hsum.symm
  rw [ha, hb]

private theorem pair_cost (a b : κ) (h : a ≠ b) : ∑ x, pair a b x ^ 2 = 2 := by
  rw [← add_sum_erase _ _ (mem_univ a),
      ← add_sum_erase _ _ (show b ∈ univ.erase a by simp [Ne.symm h])]
  have h0 : ∑ x ∈ (univ.erase a).erase b, pair a b x ^ 2 = 0 := by
    refine sum_eq_zero fun x hx => ?_
    simp only [mem_erase] at hx
    simp [pair, hx.1, hx.2.1]
  rw [h0]
  simp [pair, h, Ne.symm h]

/-- After Parseval the sum of the row costs attains its lower bound
exactly on the vacuum rows. Colors need only be nonzero in odd characteristic. -/
theorem total_rigidity (S : Finset k) (r : k → k → ℤ) (hn : ∀ n ∈ S, 2 * n ≠ 0)
    (h : ∀ n ∈ S, ∑ x, r n x = 0)
    (u : ∀ n ∈ S, ∑ x, (r n x : k) * x = 2 * n)
    (v : ∀ n ∈ S, ∑ x, (r n x : k) * x ^ 2 = 0) :
    (∑ n ∈ S, ∑ x, r n x ^ 2) = 2 * (S.card : ℤ) ↔ ∀ n ∈ S, r n = pair n (-n) := by
  have bd (n : k) (mem : n ∈ S) := row_rigidity n (r n) (hn n mem) (h n mem) (u n mem) (v n mem)
  have lo (n : k) (mem : n ∈ S) := (bd n mem).1
  have aux : (∑ _ ∈ S, (2 : ℤ)) = 2 * (S.card : ℤ) := by simp [mul_comm]
  rw [← aux, eq_comm, sum_eq_sum_iff_of_le lo]
  constructor
  · exact fun eq n mem => (bd n mem).2 (eq n mem).symm
  · intro eq n mem
    have hne : n ≠ -n := by
      intro he
      exact hn n mem (by rw [two_mul, ← sub_neg_eq_add, ← he, sub_self])
    rw [eq n mem, pair_cost _ _ hne]

/-- Arithmetic contradiction for the candidate squared norm three.
The polynomial comparison supplies breadth, derivative and determinant. -/
theorem norm_three_gap {a b c d : ℤ} (ha : 3 ≤ a)
    (breadth : |c| = a + b - 1) (deriv : |c| = a * b)
    (value : b = 1 → d = -1 + 2 * a ∨ d = -1 - 2 * a) (det : |d| = 1) : False := by
  have eq : (a - 1) * (b - 1) = 0 := by nlinarith
  have hb' : b = 1 := by rcases mul_eq_zero.mp eq with h | h <;> omega
  rcases value hb' with h | h <;> rw [abs_eq_max_neg] at det <;> omega

#print axioms row_rigidity
#print axioms total_rigidity
#print axioms norm_three_gap
end Jones.Galois
