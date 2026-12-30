import Mathlib.Data.Finset.Max
import Mathlib.Data.Set.Card
import Mathlib.Tactic.Linarith

/-!
# Distinct stages at which affine valuations can cancel

The slopes can be any finite set of natural numbers, including zero.
The application supplies the intercepts and the implication from
a vanishing observation to a tie for the minimum.
-/

namespace Jones.StageVal

variable {D S : Finset ℕ} {a : ℕ → ℤ}

/-- The line of slope k attains the minimum at stage s. -/
def Minimizes (D : Finset ℕ) (a : ℕ → ℤ) (s k : ℕ) : Prop :=
  k ∈ D ∧ ∀ j ∈ D, a k + k * (s : ℤ) ≤ a j + j * (s : ℤ)

/-- At least two distinct lines attain the minimum. -/
def Tie (D : Finset ℕ) (a : ℕ → ℤ) (s : ℕ) : Prop :=
  ∃ i, Minimizes D a s i ∧ ∃ j, Minimizes D a s j ∧ i < j

/-- Every earlier minimizer has slope at least every later one. -/
theorem slope_order {s t i j : ℕ} (hst : s < t)
    (hi : Minimizes D a s i) (hj : Minimizes D a t j) : j ≤ i := by
  by_contra! bad
  have h : 0 < ((j : ℤ) - i) * ((t : ℤ) - s) :=
    mul_pos (by omega) (by omega)
  linarith only [hi.2 j hj.1, hj.2 i hi.1, h]

/-- Across all natural stages there are at most D.card - 1 ties.
Choose a minimizer with a larger partner at each tie. These choices
strictly decrease and never use the largest slope. -/
theorem tie_bound (D : Finset ℕ) (a : ℕ → ℤ) :
    {s | Tie D a s}.Finite ∧ {s | Tie D a s}.ncard ≤ D.card - 1 := by
  by_cases hD : D.Nonempty
  · let T : Set ℕ := {s | Tie D a s}
    let pick (s : T) : ℕ := Classical.choose (show Tie D a s.val from s.property)
    have hp (s : T) : Minimizes D a s.val (pick s) ∧
        ∃ j, Minimizes D a s.val j ∧ pick s < j :=
      Classical.choose_spec (show Tie D a s.val from s.property)
    have hd : StrictAnti pick := by
      intro s t hst
      obtain ⟨j, hj, hlt⟩ := (hp t).2
      exact hlt.trans_le (slope_order hst (hp s).1 hj)
    let E := D.erase (D.max' hD)
    have mem (s : T) : pick s ∈ E := by
      obtain ⟨j, hj, hlt⟩ := (hp s).2
      exact Finset.mem_erase.mpr ⟨(hlt.trans_le (D.le_max' j hj.1)).ne, (hp s).1.1⟩
    let e : T ↪ (E : Set ℕ) :=
      ⟨fun s => ⟨pick s, mem s⟩, fun _ _ h => hd.injective (congrArg Subtype.val h)⟩
    apply Set.encard_le_coe_iff_finite_ncard_le.mp
    simpa only [Set.encard_coe_eq_coe_finsetCard, E,
      Finset.card_erase_of_mem (D.max'_mem hD)] using e.encard_le
  · rw [Finset.not_nonempty_iff_eq_empty.mp hD]
    simp [Tie, Minimizes]

/-- A zero at each of at least D.card distinct observed stages forces the
support to be empty, provided every zero for nonempty support needs a tie. -/
theorem finite_test {R : Type*} [Zero R] (obs : ℕ → R)
    (need : D.Nonempty → ∀ s ∈ S, obs s = 0 → Tie D a s)
    (enough : D.card ≤ S.card) (zeros : ∀ s ∈ S, obs s = 0) : D = ∅ := by
  by_contra bad
  have hD := Finset.nonempty_iff_ne_empty.mpr bad
  have sub : (S : Set ℕ) ⊆ {s | Tie D a s} := fun s hs => need hD s hs (zeros s hs)
  obtain ⟨fin, bound⟩ := tie_bound D a
  have h := (Set.ncard_le_ncard sub fin).trans bound
  rw [Set.ncard_coe_finset] at h
  have := Finset.card_pos.mpr hD
  omega

/-- When the support is known to be nonempty, some observation in any
such test is nonzero. The stages need not be consecutive. -/
theorem exists_nonzero {R : Type*} [Zero R] (obs : ℕ → R) (hD : D.Nonempty)
    (need : ∀ s ∈ S, obs s = 0 → Tie D a s)
    (enough : D.card ≤ S.card) : ∃ s ∈ S, obs s ≠ 0 := by
  by_contra! zeros
  exact hD.ne_empty (finite_test obs (fun _ => need) enough zeros)

#print axioms slope_order
#print axioms tie_bound
#print axioms finite_test
#print axioms exists_nonzero

end Jones.StageVal
