import Mathlib.Algebra.Group.Fin.Basic
import Mathlib.Data.Fin.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.LinearCombination

/-!
# Aperiodic two-run words and the Koszul correction on repeated words
-/
namespace Jones.OrbitPeriod

variable {m : ℕ} [NeZero m]

/-- There is only one transition out of the first run. -/
theorem exit_unique (k i : Fin m) (hk : 0 < k.val) (prev : (i-1).val < k.val)
    (post : ¬ i.val < k.val) : i = k := by
  have hi : i ≠ 0 := by
    rintro rfl
    exact post hk
  rw [Fin.val_sub_one_of_ne_zero hi] at prev
  exact Fin.ext (by omega)

/-- A nonempty proper initial run of a circular word has trivial stabilizer. -/
theorem primitive (k r : Fin m) (hk : 0 < k.val)
    (period : ∀ i : Fin m, (i+r).val < k.val ↔ i.val < k.val) : r = 0 := by
  have hprev : (k-1).val < k.val := by
    have hn : k ≠ 0 := by
      rintro rfl
      exact Nat.lt_irrefl 0 hk
    rw [Fin.val_sub_one_of_ne_zero hn]
    omega
  have hstep := (period (k-1)).mpr hprev
  rw [sub_add_eq_add_sub] at hstep
  have eq := exit_unique k (k+r) hk hstep (by rw [period]; exact lt_irrefl _)
  exact add_left_cancel (eq.trans (add_zero k).symm)

def shift (L : ℤ) : ℤ := if L % 2 = 0 then L / 2 else 0

/-- For a word of s repeats of a block of total degree D, a rotation by
one block contributes the sign (-1)^((s-1)D). This is the phase of
shift(sD) modulo s, expressed using twice the exponents. -/
theorem sign_shift (s D : ℤ) :
    2*s ∣ 2 * shift (s*D) - s*((s-1)*D) := by
  unfold shift
  split
  next he =>
    have h : 2 * (s*D / 2) = s*D := by omega
    rw [h]
    refine ⟨D - s*D / 2, ?_⟩
    linear_combination s * h
  next ho =>
    have hs : s % 2 ≠ 0 := fun e => ho (by rw [Int.mul_emod, e]; simp)
    have h : s - 1 = 2 * (s / 2) := by omega
    rw [h]
    exact ⟨-(s / 2)*D, by ring⟩

end Jones.OrbitPeriod

#print axioms Jones.OrbitPeriod.exit_unique
#print axioms Jones.OrbitPeriod.primitive
#print axioms Jones.OrbitPeriod.sign_shift
