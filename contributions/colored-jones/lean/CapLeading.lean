import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

/-!
A comparison of two truncated differentials which agree to order zero.
The leading map on each increasing filtration quotient is strict in the
split coordinates. Its rank is bounded by the ranks of the two differentials
on shorter truncations. No assumption on the filtration of the intertwiner.
-/
namespace Jones.CapLeading
open Module LinearMap
variable {k V W : Type*} [Field k] [AddCommGroup V] [Module k V]
  [AddCommGroup W] [Module k W] [FiniteDimensional k W]

/-- Compare successive increments of image dimension. -/
theorem step (X D : V →ₗ[k] W) (S T : Submodule k V) (L : Submodule k W)
    (st : S ≤ T) (lo : S.map D ≤ L) (strict : T.map X ⊓ L = S.map X)
    (agree : ∀ x ∈ T, X x - D x ∈ L)
    (ih : finrank k (S.map X) ≤ finrank k (S.map D)) :
    finrank k (T.map X) ≤ finrank k (T.map D) := by
  have a : T.map X ⊔ L ≤ T.map D ⊔ L := by
    refine sup_le ?_ le_sup_right
    rintro _ ⟨x,hx,rfl⟩
    exact Submodule.mem_sup.mpr
      ⟨D x,⟨x,hx,rfl⟩, X x - D x,agree x hx, add_sub_cancel _ _⟩
  have b : S.map D ≤ T.map D ⊓ L := le_inf (Submodule.map_mono st) lo
  have h₁ := Submodule.finrank_mono a
  have h₂ := Submodule.finrank_mono b
  have h₃ := Submodule.finrank_sup_add_finrank_inf_eq (T.map X) L
  have h₄ := Submodule.finrank_sup_add_finrank_inf_eq (T.map D) L
  rw [strict] at h₃
  omega

theorem lower (X D : V →ₗ[k] W) (F : ℕ → Submodule k V) (G : ℕ → Submodule k W)
    (m : ℕ) (first : F 0 = ⊥) (last : F m = ⊤)
    (inc : ∀ i, F i ≤ F (i+1)) (filt : ∀ i, (F i).map D ≤ G i)
    (strict : ∀ i, (F (i+1)).map X ⊓ G i = (F i).map X)
    (agree : ∀ i x, x ∈ F (i+1) → X x - D x ∈ G i) :
    finrank k X.range ≤ finrank k D.range := by
  have h : ∀ i, finrank k ((F i).map X) ≤ finrank k ((F i).map D) := by
    intro i
    induction i with
    | zero => rw [first, Submodule.map_bot, Submodule.map_bot]
    | succ i ih => exact step X D _ _ _ (inc i) (filt i) (strict i) (agree i) ih
  specialize h m
  rw [last, Submodule.map_top, Submodule.map_top] at h
  exact h

variable {P Q R S : Type*}
  [AddCommGroup P] [Module k P] [AddCommGroup Q] [Module k Q]
  [AddCommGroup R] [Module k R] [AddCommGroup S] [Module k S]
  [FiniteDimensional k Q] [FiniteDimensional k S]

omit [FiniteDimensional k W] in
/-- A near-identity chain map gives a difference of factorizations.
A and B play the roles of the two shorter differential blocks. -/
theorem upper (C E : V →ₗ[k] W) (f : V →ₗ[k] V) (g : W →ₗ[k] W)
    (A : P →ₗ[k] Q) (B : R →ₗ[k] S)
    (a : V →ₗ[k] P) (b : Q →ₗ[k] W) (r : V →ₗ[k] R) (s : S →ₗ[k] W)
    (chain : ∀ x, g (C x) = E (f x))
    (left : ∀ x, g (C x) - C x = b (A (a x)))
    (right : ∀ x, E (f x) - E x = s (B (r x))) :
    finrank k (C - E).range ≤ finrank k A.range + finrank k B.range := by
  have sub : (C - E).range ≤ A.range.map b ⊔ B.range.map s := by
    rintro _ ⟨x,rfl⟩
    refine Submodule.mem_sup.mpr ⟨-b (A (a x)), ?_, s (B (r x)), ?_, ?_⟩
    · exact Submodule.neg_mem _ ⟨_, ⟨a x,rfl⟩,rfl⟩
    · exact ⟨_, ⟨r x,rfl⟩,rfl⟩
    · rw [← left, ← right, chain, neg_sub, sub_add_sub_cancel, LinearMap.sub_apply]
  have h₁ := Submodule.finrank_mono sub
  have h₂ := Submodule.finrank_sup_add_finrank_inf_eq (A.range.map b) (B.range.map s)
  have h₃ := Submodule.finrank_map_le b A.range
  have h₄ := Submodule.finrank_map_le s B.range
  omega


/-- Combined estimate in one total degree and any truncation length.
On the split side one factorization shifts the input row by two. -/
theorem comparison (X C E : V →ₗ[k] W) (F : ℕ → Submodule k V) (G : ℕ → Submodule k W)
    (m : ℕ) (first : F 0 = ⊥) (last : F m = ⊤)
    (inc : ∀ i, F i ≤ F (i+1)) (filt : ∀ i, (F i).map (C-E) ≤ G i)
    (strict : ∀ i, (F (i+1)).map X ⊓ G i = (F i).map X)
    (agree : ∀ i x, x ∈ F (i+1) → X x - (C-E) x ∈ G i)
    (f : V →ₗ[k] V) (g : W →ₗ[k] W)
    (A : P →ₗ[k] Q) (B : R →ₗ[k] S)
    (a : V →ₗ[k] P) (b : Q →ₗ[k] W) (r : V →ₗ[k] R) (s : S →ₗ[k] W)
    (chain : ∀ x, g (C x) = E (f x))
    (left : ∀ x, g (C x) - C x = b (A (a x)))
    (right : ∀ x, E (f x) - E x = s (B (r x))) :
    finrank k X.range ≤ finrank k A.range + finrank k B.range :=
  (lower X (C-E) F G m first last inc filt strict agree).trans
    (upper C E f g A B a b r s chain left right)

#print axioms comparison
#print axioms step
#print axioms lower
#print axioms upper
end Jones.CapLeading
