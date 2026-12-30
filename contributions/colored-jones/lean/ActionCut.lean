import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

/-!
# Rank test for the product of the two basepoint maps

Use this on a single diagonal and on one parity by restricting the
domain of the product. The geometric filtration is an input.
-/
namespace Jones.ActionCut
open Module
variable {k V : Type*} [Field k] [AddCommGroup V] [Module k V]

def Raises (P : ℤ → Submodule k V) (l : ℤ) (f : V →ₗ[k] V) :=
  ∀ j x, x ∈ P j → f x ∈ P (j+l)

theorem product {P : ℤ → Submodule k V} {f g : V →ₗ[k] V} {a b : ℤ}
    (hf : Raises P a f) (hs : Raises P b (f + g))
    (sq : ∀ x, f (f x) = 0) :
    Raises P (a+b) (f.comp g) := by
  intro j x hx
  have H := hf _ _ (hs j x hx)
  rw [LinearMap.add_apply, map_add, sq, zero_add,
    show j + b + a = j + (a + b) by omega] at H
  exact H

variable [FiniteDimensional k V]

theorem cut (T : V →ₗ[k] V) (A B : Submodule k V)
    (step : ∀ x ∈ A, T x ∈ B) :
    finrank k (LinearMap.range T) + finrank k A ≤ finrank k V + finrank k B := by
  let R := T.comp A.subtype
  have hr : LinearMap.range R ≤ B := by
    rintro _ ⟨x,rfl⟩
    exact step _ x.property
  let i : LinearMap.ker R →ₗ[k] V := A.subtype.comp (LinearMap.ker R).subtype
  have hi : Function.Injective i :=
    A.injective_subtype.comp (LinearMap.ker R).injective_subtype
  have hk : LinearMap.range i ≤ LinearMap.ker T := by
    rintro _ ⟨x,rfl⟩
    exact x.property
  have a := Submodule.finrank_mono hk
  rw [LinearMap.finrank_range_of_inj hi] at a
  have b := Submodule.finrank_mono hr
  have c := R.finrank_range_add_finrank_ker
  have d := T.finrank_range_add_finrank_ker
  omega

theorem four {P : ℤ → Submodule k V} {f g : V →ₗ[k] V}
    (hf : Raises P 1 f) (hs : Raises P 3 (f + g))
    (sq : ∀ x, f (f x) = 0) (j : ℤ) :
    finrank k (LinearMap.range (f.comp g)) + finrank k (P j) ≤
      finrank k V + finrank k (P (j+4)) :=
  cut _ _ _ (product hf hs sq j)

#print axioms product
#print axioms cut
#print axioms four
end Jones.ActionCut
