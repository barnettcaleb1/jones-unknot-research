import Mathlib.Algebra.Group.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Tactic.Ring

/-!
# Six half twists and the two actions of a cabled commutator

The labels are involutions. The signed row calculation only requires
additive translations by increments measured on unchanged rows.
-/

namespace Jones.PlatTransport

variable {G : Type*} [Group G]

def cross (p : G × G) : G × G :=
  (p.1 * p.2 * p.1⁻¹, p.1)

theorem cross_product (a b : G) : (cross (a,b)).1 * (cross (a,b)).2 = a * b := by
  simp [cross, mul_assoc]

theorem cross_iterate (a b : G) (ha : a * a = 1) (hb : b * b = 1) (n : ℕ) :
    cross^[n] (a, b) = ((a*b)^n * a, (a*b)^n * b) := by
  induction n generalizing a b with
  | zero => simp
  | succ n ih =>
    have hi : a⁻¹ = a := inv_eq_of_mul_eq_one_right ha
    have h : (cross (a,b)).1 * (cross (a,b)).1 = 1 := by
      simp [cross, mul_assoc]
      rw [← mul_assoc b b, hb, one_mul, mul_inv_cancel]
    rw [Function.iterate_succ_apply]
    have hnext := ih (cross (a,b)).1 (cross (a,b)).2 h ha
    rw [cross_product] at hnext
    refine hnext.trans ?_
    rw [pow_succ]
    simp [cross, hi, mul_assoc, hb]

theorem six (a b : G) (ha : a * a = 1) (hb : b * b = 1) (hp : (a*b)^6 = 1) :
    cross^[6] (a, b) = (a, b) := by
  rw [cross_iterate a b ha hb, hp, one_mul, one_mul]

theorem commute {X R : Type*} [AddCommGroup X] (measure : X → R)
    (f g : R → X)
    (hf : ∀ x, measure (x + f (measure x)) = measure x)
    (hg : ∀ x, measure (x + g (measure x)) = measure x) :
    Function.Commute (fun x => x + f (measure x)) (fun x => x + g (measure x)) := by
  intro x
  dsimp
  rw [hf, hg, add_right_comm]

/-- Conjugating both punctures by the same zero-weight word translates the
two Fox rows without changing the row of their balanced product. -/
theorem balanced {R : Type*} [CommRing R] (t s : R) (ht : t*s = 1) (x y u : R) :
    x + (1-t)*u + t*(y + (1-s)*u) = x + t*y := by
  calc
    _ = x + t*y + (1-t*s)*u := by ring
    _ = _ := by rw [ht]; ring

private def flip (i j x : Fin 5) := if x = i then j else if x = j then i else x
private def cycle (i j k : Fin 5) (x : Fin 5) :=
  if x = i then j else if x = j then k else if x = k then i else x
private def transport (x : Fin 5) :=
  cycle 0 3 1 (cycle 0 2 1 (cycle 0 1 3 (cycle 0 1 2 x)))

/-- Use labels 0,...,4 for points 1,...,5. -/
theorem middle_label : (∀ x, transport (flip 0 4 x) = flip 1 4 (transport x)) ∧
    flip 0 4 0 ≠ flip 1 4 0 := by decide

theorem off_diagonal {α : Type*} (S T : Finset α) (hs : S.card = T.card)
    (hn : S ≠ T) : ∃ x ∈ S, x ∉ T := by
  by_contra h
  apply hn
  apply Finset.eq_of_subset_of_card_le _ hs.ge
  intro x hx
  by_contra ht
  exact h ⟨x, hx, ht⟩

#print axioms cross_iterate
#print axioms six
#print axioms cross_product
#print axioms commute
#print axioms balanced
#print axioms middle_label
#print axioms off_diagonal

end Jones.PlatTransport
