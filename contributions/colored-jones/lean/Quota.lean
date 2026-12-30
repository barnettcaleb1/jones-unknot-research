import Escape

/-!
A finite set of lattice parameters is covered by strips. Every line with
nonzero slope for each strip meets at most the sum of their widths, where
a width counts the allowed integer values.
-/
namespace Jones.Escape
open Finset
variable {r : ℕ} {I : Type*} [Fintype I]

private theorem along (a x d : Fin r → ℤ) (b : ℤ)
    (h : linear a d ≠ 0) :
    Function.Injective (fun t : ℤ => linear a (fun j => x j + t * d j) + b) := by
  have formula (t : ℤ) :
      linear a (fun j => x j + t * d j) = linear a x + t * linear a d := by
    unfold linear
    rw [mul_sum, ← sum_add_distrib]
    exact sum_congr rfl fun _ _ => by ring
  intro t u eq
  change linear a (fun j => x j + t * d j) + b =
    linear a (fun j => x j + u * d j) + b at eq
  rw [formula, formula] at eq
  exact mul_right_cancel₀ h (add_left_cancel (add_right_cancel eq))

/-- A finite line sample lying in the specified strips has size at most
the number of strips times the maximum number of levels per strip. -/
theorem lineBound (a : I → Fin r → ℤ) (b : I → ℤ) (bad : I → Finset ℤ)
    (U : (Fin r → ℤ) → Prop) (cover : ∀ y, U y → ∃ i, linear (a i) y + b i ∈ bad i)
    {s B : ℕ} (hs : Fintype.card I ≤ s) (hB : ∀ i, (bad i).card ≤ B)
    (d : Fin r → ℤ) (hd : ∀ i, linear (a i) d ≠ 0)
    (x : Fin r → ℤ) (T : Finset ℤ)
    (hT : ∀ t ∈ T, U (fun j => x j + t * d j)) : T.card ≤ B * s := by
  classical
  let A := fun i : I => T.filter (fun t => linear (a i) (fun j => x j + t * d j) + b i ∈ bad i)
  have inclusion : T ⊆ univ.biUnion A := by
    intro t ht
    obtain ⟨i, hi⟩ := cover _ (hT t ht)
    exact mem_biUnion.mpr ⟨i, mem_univ _, mem_filter.mpr ⟨ht, hi⟩⟩
  have sizes (i : I) : (A i).card ≤ B := by
    let f := fun t : ℤ => linear (a i) (fun j => x j + t * d j) + b i
    have sub : (A i).image f ⊆ bad i := by
      intro y hy
      obtain ⟨t, ht, rfl⟩ := mem_image.mp hy
      exact (mem_filter.mp ht).2
    rw [← card_image_of_injective (A i) (along (a i) x d (b i) (hd i))]
    exact (card_le_card sub).trans (hB i)
  calc
    T.card ≤ (univ.biUnion A).card := card_le_card inclusion
    _ ≤ ∑ i, (A i).card := card_biUnion_le
    _ ≤ ∑ _i : I, B := sum_le_sum fun i _ => sizes i
    _ = B * Fintype.card I := by simp [Nat.mul_comm]
    _ ≤ B * s := Nat.mul_le_mul_left B hs

/-- One direction controls every translate. Take B = 13 for the filling test. -/
theorem quota (a : I → Fin r → ℤ) (ha : ∀ i, ∃ j, a i j ≠ 0)
    (b : I → ℤ) (bad : I → Finset ℤ) (U : (Fin r → ℤ) → Prop)
    (cover : ∀ y, U y → ∃ i, linear (a i) y + b i ∈ bad i)
    {s B : ℕ} (hs : Fintype.card I ≤ s) (hB : ∀ i, (bad i).card ≤ B) :
    ∃ d : Fin r → ℤ, (∀ i, linear (a i) d ≠ 0) ∧
      ∀ x : Fin r → ℤ, ∀ T : Finset ℤ,
        (∀ t ∈ T, U (fun j => x j + t * d j)) → T.card ≤ B * s := by
  obtain ⟨d, hd⟩ := direction a ha
  exact ⟨d, hd, lineBound a b bad U cover hs hB d hd⟩

#print axioms lineBound
#print axioms quota
end Jones.Escape
