import Mathlib.Algebra.Group.Hom.Basic
import Mathlib.Data.Set.Image
import Mathlib.Logic.Function.Iterate

/-!
# One-dimensional coinvariants and interchange of the variables

On an elementary binary group, a quotient of dimension at most one
has at most one nonzero coset. Nilpotence of U is required only on
individual vectors. No choice of a homogeneous generator is needed.
-/
namespace Jones.MirrorLine
open Function

variable {A : Type*} [AddCommGroup A]

def Small (W : A →+ A) : Prop :=
  ∀ x y, x ∈ Set.range W ∨ y ∈ Set.range W ∨ x-y ∈ Set.range W

lemma preserve (W U : A →+ A) (c : ∀ a, U (W a) = W (U a))
    (x : A) (hx : x ∈ Set.range W) : U x ∈ Set.range W := by
  obtain ⟨y, rfl⟩ := hx
  exact ⟨U y, (c y).symm⟩

lemma into (W U : A →+ A) (c : ∀ a, U (W a) = W (U a)) (tiny : Small W)
    (nil : ∀ x, ∃ n : ℕ, U^[n] x = 0) (x : A) : U x ∈ Set.range W := by
  by_contra hx
  have ne : x ∉ Set.range W := fun h => hx (preserve W U c x h)
  obtain ⟨y, hy⟩ := (tiny (U x) x).resolve_left hx |>.resolve_left ne
  have loop (n : ℕ) : U^[n] x - x ∈ Set.range W := by
    induction n with
    | zero => exact ⟨0, by simp⟩
    | succ n ih =>
      obtain ⟨z, hz⟩ := preserve W U c _ ih
      refine ⟨z+y, ?_⟩
      rw [map_add, hz, hy, map_sub, sub_add_sub_cancel, iterate_succ_apply']
  obtain ⟨n, hn⟩ := nil x
  obtain ⟨z, hz⟩ := loop n
  apply ne
  exact ⟨-z, by rw [map_neg, hz, hn, zero_sub, neg_neg]⟩

lemma swap_mod (W S : A →+ A) (tiny : Small W) (c : ∀ a, S (W a) = W (S a))
    (onto : Surjective S) (x : A) : S x - x ∈ Set.range W := by
  by_cases e : x ∈ Set.range W
  · obtain ⟨y, rfl⟩ := e
    exact ⟨S y-y, by rw [map_sub, ← c y]⟩
  rcases tiny (S x) x with h | h | h
  · obtain ⟨y, hy⟩ := onto x
    have ey : y ∉ Set.range W := by
      intro g
      apply e
      rw [← hy]
      exact preserve W S c y g
    obtain ⟨z, hz⟩ := ((tiny x y).resolve_left e).resolve_left ey
    obtain ⟨t, ht⟩ := h
    apply False.elim
    apply e
    exact ⟨t-S z, by rw [map_sub, ht, ← c z, hz, map_sub, hy, sub_sub_cancel]⟩
  · exact (e h).elim
  · exact h

theorem collapse (W U V S : A →+ A)
    (binary : ∀ x : A, x+x = 0) (sum : ∀ x, W x = U x + V x)
    (cu : ∀ a, U (W a) = W (U a)) (cv : ∀ a, V (W a) = W (V a)) (cs : ∀ a, S (W a) = W (S a))
    (swap : ∀ x, S (U x) = V (S x)) (onto : Surjective S)
    (unil : ∀ x, ∃ n : ℕ, U^[n] x = 0)
    (wnil : ∃ n : ℕ, ∀ x, W^[n] x = 0) (tiny : Small W) :
    ∀ x, W x = 0 := by
  have lift (x : A) : ∃ y, W x = W (W y) := by
    obtain ⟨a, ha⟩ := into W U cu tiny unil x
    obtain ⟨b, hb⟩ := swap_mod W S tiny cs onto a
    obtain ⟨z, hz⟩ := swap_mod W S tiny cs onto x
    obtain ⟨p,hp⟩ := into W U cu tiny unil z
    have ht : W (z-p) = V z := by rw [map_sub, hp, sum, add_sub_cancel_left]
    have eq (y : A) : -y = y := neg_eq_of_add_eq_zero_left (binary y)
    refine ⟨b-(z-p), ?_⟩
    rw [map_sub, map_sub W, hb, ht, map_sub, ← cs a, ha, swap, ← cv z, hz,
        map_sub, sub_sub_sub_cancel_left, sub_eq_add_neg, eq, sum, add_comm]
  obtain ⟨n,hn⟩ := wnil
  have kill (m : ℕ) (h : ∀ y, W^[m] y = 0) : ∀ x, W x = 0 := by
    induction m with
    | zero => exact fun x => h (W x)
    | succ m ih =>
      cases m with
      | zero => exact h
      | succ m =>
        apply ih
        intro x
        obtain ⟨y, hy⟩ := lift x
        rw [iterate_succ_apply, hy]
        exact h y
  exact kill n hn

#print axioms into
#print axioms swap_mod
#print axioms collapse
end Jones.MirrorLine
