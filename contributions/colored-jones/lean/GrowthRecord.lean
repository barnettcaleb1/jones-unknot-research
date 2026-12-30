import Mathlib.Data.Finset.Max
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith

/-!
# Bounded gaps between successive record values

The application supplies the local growth inequality and unboundedness.
Growth is needed only at positive records above the threshold.
-/

namespace Jones.GrowthRecord

open Finset

variable {b : ℕ → ℝ} {k₀ d : ℕ}

/-- A strict record exceeds every earlier value. -/
def Record (b : ℕ → ℝ) (k : ℕ) : Prop := ∀ i < k, b i < b k

lemma prefix_max (b : ℕ → ℝ) (m : ℕ) :
    ∃ k ≤ m, ∀ i ≤ m, b i ≤ b k := by
  obtain ⟨k, hk, hmax⟩ := exists_max_image (range (m+1)) b
    ⟨m, mem_range.mpr (Nat.lt_succ_self m)⟩
  exact ⟨k, Nat.le_of_lt_succ (mem_range.mp hk),
    fun i hi => hmax i (mem_range.mpr (Nat.lt_succ_of_le hi))⟩

/-- The first value above the old maximum is itself a strict record. -/
theorem frequent_records (unb : ¬ BddAbove (Set.range b))
    (grow : ∀ k ≥ k₀, 1 ≤ b k → Record b k → ∃ j ≤ k+d, b k < b j) :
    ∃ m₀, ∀ m ≥ m₀, ∃ j, m < j ∧ j ≤ m+d ∧ 1 < b j ∧ Record b j := by
  classical
  obtain ⟨a, _, ha⟩ := prefix_max b k₀
  obtain ⟨_, ⟨m₀, rfl⟩, h₀⟩ := not_bddAbove_iff.mp unb (max 1 (b a))
  refine ⟨m₀, fun m hm => ?_⟩
  obtain ⟨k, hk, hmax⟩ := prefix_max b m
  have htop := h₀.trans_le (hmax m₀ hm)
  have h1 := (le_max_left _ _).trans_lt htop
  have ha' := (le_max_right _ _).trans_lt htop
  have hex : ∃ i, b k ≤ b i := ⟨k, le_rfl⟩
  let i := Nat.find hex
  have hi : i ≤ k := Nat.find_min' hex le_rfl
  have hki : b k ≤ b i := Nat.find_spec hex
  have hir : Record b i := fun j hj =>
    (lt_of_not_ge (Nat.find_min hex hj)).trans_le hki
  have hil : k₀ ≤ i := by
    by_contra! h
    exact (ha'.trans_le hki).not_ge (ha i h.le)
  obtain ⟨l, hl, hbig⟩ := grow i hil (h1.le.trans hki) hir
  have above : ∃ j, b k < b j := ⟨l, hki.trans_lt hbig⟩
  let j := Nat.find above
  have hj : b k < b j := Nat.find_spec above
  have hjl : j ≤ l := Nat.find_min' above (hki.trans_lt hbig)
  have hmj : m < j := lt_of_not_ge fun h => hj.not_ge (hmax j h)
  exact ⟨j, hmj, by omega, h1.trans hj,
    fun r hr => (le_of_not_gt (Nat.find_min above hr)).trans_lt hj⟩

/-- A large term bounded by half of some nearby value gives the required
growth. Only the upper bound on the neighbor index is needed. -/
theorem bounded_gaps (unb : ¬ BddAbove (Set.range b))
    (half : ∀ k ≥ k₀, 1 ≤ b k → ∃ j ≤ k+d, b k ≤ 1/2 * b j) :
    ∃ m₀, ∀ m ≥ m₀, ∃ j, m ≤ j ∧ j ≤ m+d ∧ 1 ≤ b j := by
  obtain ⟨m₀, h⟩ := frequent_records (k₀ := k₀) (d := d) unb (by
    intro k hk hk1 _
    obtain ⟨j, hj, hjb⟩ := half k hk hk1
    exact ⟨j, hj, by linarith only [hk1, hjb]⟩)
  refine ⟨m₀, fun m hm => ?_⟩
  obtain ⟨j, hj, hjd, hj1, _⟩ := h m hm
  exact ⟨j, hj.le, hjd, hj1.le⟩

end Jones.GrowthRecord

#print axioms Jones.GrowthRecord.frequent_records
#print axioms Jones.GrowthRecord.bounded_gaps
