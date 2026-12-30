import Mathlib.Data.Nat.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Local growth of orders and the uniform Newton cutoff

An index j in the active set is a nonzero Laurent coefficient. At such
indices v is its order. The tail condition is convergence to infinity.
The descent hypothesis is the order consequence of the leftmost term of
minimum order in a recurrence. No comparison of infinite orders is needed.
-/

namespace Jones.JetGrowth

variable {active : ℕ → Prop} {v : ℕ → ℕ} {N d : ℕ}

def Last (active : ℕ → Prop) (v : ℕ → ℕ) (k : ℕ) : Prop :=
  active k ∧ ∀ j, k < j → active j → v k < v j

/-- The last index at or below the given order lies in the same tail. -/
theorem last (tail : ∀ a, ∃ b, ∀ i, b ≤ i → active i → a < v i)
    {k : ℕ} (hk : active k) :
    ∃ j, k ≤ j ∧ v j ≤ v k ∧ Last active v j := by
  classical
  obtain ⟨b, hb⟩ := tail (v k)
  let p := fun j ↦ k ≤ j ∧ active j ∧ v j ≤ v k
  let j := Nat.findGreatest p b
  have hj : p j := by
    apply Nat.findGreatest_spec (m := k)
    · by_contra! hh
      exact (lt_irrefl _ (hb k hh.le hk))
    · exact ⟨le_rfl,hk,le_rfl⟩
  refine ⟨j,hj.1,hj.2.2,hj.2.1,?_⟩
  intro i hi hact
  have hbound : v k < v i := by
    by_contra! hlow
    have hib : i ≤ b := by
      by_contra! h
      exact (not_lt.mpr hlow) (hb i h.le hact)
    have hp : p i := ⟨le_trans hj.1 hi.le,hact,hlow⟩
    exact (Nat.not_lt.mpr (Nat.le_findGreatest hib hp)) hi
  exact lt_of_le_of_lt hj.2.2 hbound

/-- Each descent pays one order for at most d indices. -/
theorem bound (tail : ∀ a, ∃ b, ∀ i, b ≤ i → active i → a < v i)
    (step : ∀ j, N ≤ j → Last active v j →
      ∃ i, active i ∧ j ≤ i + d ∧ v i < v j)
    {k : ℕ} (hk : active k) : k ≤ N + d * v k := by
  suffices ∀ a i, active i → v i ≤ a → i ≤ N + d * a from this _ k hk le_rfl
  intro a
  induction a with
  | zero =>
    intro i hi hz
    obtain ⟨j,hij,hv,hl⟩ := last tail hi
    by_cases h : N ≤ j
    · obtain ⟨l,_,_,hlt⟩ := step j h hl
      omega
    · omega
  | succ a ih =>
    intro i hi hz
    obtain ⟨j,hij,hv,hl⟩ := last tail hi
    rw [Nat.mul_succ]
    by_cases h : N ≤ j
    · obtain ⟨l,hact,hbd,hlt⟩ := step j h hl
      have := ih l hact (by omega)
      omega
    · omega

/-- The root order r and Taylor order l are different parameters. -/
theorem cutoff {B r j l : ℕ} (hr : 0 < r) (h : j ≤ B*r*(l+1)) :
    j / (B+1) / r ≤ l := by
  rw [Nat.div_div_eq_div_mul]
  apply Nat.le_of_lt_succ
  apply (Nat.div_lt_iff_lt_mul (by positivity)).2
  calc
    j ≤ B*r*(l+1) := h
    _ < B*r*(l+1) + r*(l+1) := Nat.lt_add_of_pos_right (Nat.mul_pos hr (Nat.succ_pos l))
    _ = (l+1)*((B+1)*r) := by ring

#print axioms last
#print axioms bound
#print axioms cutoff
end Jones.JetGrowth
