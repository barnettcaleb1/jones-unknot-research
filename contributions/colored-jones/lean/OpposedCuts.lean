import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Fintype.Card

/-!
# An interval constraint from arrows in opposite directions

Each family of arrows is represented by embeddings of its index set
into source and target. Apply to a nonzero minor of the quadratic
coefficient (gain four) and a plane matching (gain one).
-/
namespace Jones.OpposedCuts

open Finset

variable {I J A B : Type*} [Fintype I] [Fintype J] [Fintype A] [Fintype B]

def tail (a : A → ℤ) (z : ℤ) :=
  (univ.filter (fun i => z ≤ a i)).card

def band (a : A → ℤ) (z g : ℤ) :=
  (univ.filter (fun i => z ≤ a i ∧ a i < z+g)).card

theorem cut (a : A → ℤ) (b : B → ℤ) (s : I ↪ A) (t : I ↪ B)
    (g z : ℤ) (step : ∀ i, a (s i) + g ≤ b (t i)) :
    Fintype.card I + tail a z ≤ Fintype.card A + tail b (z+g) := by
  have h₁ : (univ.filter (fun i => z ≤ a (s i))).card ≤ tail b (z+g) := by
    refine card_le_card_of_injOn t ?_ t.injective.injOn
    intro i hi
    have hi' := (mem_filter.mp hi).2
    exact mem_filter.mpr ⟨mem_univ _, by have h := step i; omega⟩
  have h₂ : (univ.filter (fun i => ¬ z ≤ a (s i))).card ≤
      (univ.filter (fun i => ¬ z ≤ a i)).card := by
    refine card_le_card_of_injOn s ?_ s.injective.injOn
    intro i hi
    exact mem_filter.mpr ⟨mem_univ _, (mem_filter.mp hi).2⟩
  have x := card_filter_add_card_filter_not (s := univ) (fun i => z ≤ a (s i))
  have y := card_filter_add_card_filter_not (s := univ) (fun i => z ≤ a i)
  rw [card_univ] at x y
  unfold tail at *
  omega

theorem strip (a : A → ℤ) (g z : ℤ) (hg : 0 ≤ g) :
    band a z g + tail a (z+g) = tail a z := by
  have h := card_filter_add_card_filter_not (s := univ.filter (fun i => z ≤ a i))
    (fun i => a i < z+g)
  rw [filter_filter, filter_filter] at h
  have e : (fun i => z ≤ a i ∧ ¬ a i < z+g) = (fun i => z+g ≤ a i) := by
    funext i
    exact propext (by omega)
  simp only [e] at h
  exact h

theorem opposed (a : A → ℤ) (b : B → ℤ)
    (s : I ↪ A) (t : I ↪ B) (u : J ↪ B) (v : J ↪ A)
    (g h z : ℤ) (gh : 0 ≤ g+h)
    (up : ∀ i, a (s i) + g ≤ b (t i))
    (down : ∀ j, b (u j) + h ≤ a (v j)) :
    Fintype.card I + Fintype.card J + band a z (g+h) ≤
      Fintype.card A + Fintype.card B := by
  have x := cut a b s t g z up
  have y := cut b a u v h (z+g) down
  have k := strip a (g+h) z gh
  rw [add_assoc] at y
  omega

#print axioms cut
#print axioms strip
#print axioms opposed

end Jones.OpposedCuts
