import Quota

/-!
On a line with parameter spacing 13, the values of an affine form are
congruent modulo 13. Thus a forbidden interval of diameter at most 12
can supply at most one attained value.
-/
namespace Jones.Escape
open Finset
variable {r : ℕ} {I : Type*} [Fintype I]

private theorem step (a x d : Fin r → ℤ) (b t : ℤ) :
    linear a (fun j => x j + (13*t) * d j) + b =
    (linear a x + b) + 13 * (t * linear a d) := by
  have h : linear a (fun j => x j + (13*t) * d j) =
      linear a x + (13*t) * linear a d := by
    unfold linear
    rw [mul_sum, ← sum_add_distrib]
    exact sum_congr rfl fun _ _ => by ring
  rw [h]
  ring

/-- Provided every non-universal family admits the stated cover, more than
s successful tests on a line transverse to the strips imply universal success.
An empty index type is permitted. -/
theorem spaced (a : I → Fin r → ℤ) (b : I → ℤ) (bad : I → Finset ℤ)
    (U : (Fin r → ℤ) → Prop) {s : ℕ} (hs : Fintype.card I ≤ s)
    (cover : ¬ (∀ y, U y) → ∀ y, U y → ∃ i, linear (a i) y + b i ∈ bad i)
    (diam : ∀ i, ∀ u ∈ bad i, ∀ v ∈ bad i, |u - v| ≤ (12 : ℤ))
    (d : Fin r → ℤ) (hd : ∀ i, linear (a i) d ≠ 0)
    (x : Fin r → ℤ) (T : Finset ℤ) (hsize : s < T.card)
    (hT : ∀ t ∈ T, U (fun j => x j + (13*t) * d j)) : ∀ y, U y := by
  classical
  by_contra h
  let A := fun i => (bad i).filter (fun v => ∃ z : ℤ, v = (linear (a i) x + b i) + 13 * z)
  have small (i : I) : (A i).card ≤ 1 := by
    apply card_le_one.mpr
    intro u hu v hv
    obtain ⟨hu', m, hm⟩ := mem_filter.mp hu
    obtain ⟨hv', n, hn⟩ := mem_filter.mp hv
    have gap := abs_le.mp (diam i u hu' v hv')
    omega
  let D := fun j => 13 * d j
  have hD (i : I) : linear (a i) D ≠ 0 := by
    have eq : linear (a i) D = 13 * linear (a i) d := by
      unfold linear
      rw [mul_sum]
      exact sum_congr rfl fun _ _ => by dsimp [D]; ring
    rw [eq]
    exact mul_ne_zero (by decide) (hd i)
  let W := fun y => U y ∧ ∃ t : ℤ, y = fun j => x j + (13*t) * d j
  have restricted : ∀ y, W y → ∃ i, linear (a i) y + b i ∈ A i := by
    rintro y ⟨hy, t, rfl⟩
    obtain ⟨i, hi⟩ := cover h _ hy
    exact ⟨i, mem_filter.mpr ⟨hi, t * linear (a i) d, step (a i) x d (b i) t⟩⟩
  have tests : ∀ t ∈ T, W (fun j => x j + t * D j) := by
    intro t ht
    have eq : (fun j => x j + t * D j) = (fun j => x j + (13*t) * d j) := by
      funext j
      dsimp [D]
      ring
    rw [eq]
    exact ⟨hT t ht, t, rfl⟩
  have bound := lineBound a b A W restricted hs small D hD x T tests
  omega

#print axioms spaced
end Jones.Escape
