import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

/-!
# Filtered restrictions in an odd exchange row

D is the exchange minus the identity and T is an incoming image.
A regular row has kernel equal to image. The hypotheses about the
row and the filtration are inputs here.
-/

namespace Jones.SwapOdd
open Module LinearMap
variable {k E : Type*} [Field k] [AddCommGroup E] [Module k E]
    [FiniteDimensional k E]

/-- Restricting a map to a subspace loses at most the codimension. -/
theorem cost {W : Type*} [AddCommGroup W] [Module k W]
    (f : E →ₗ[k] W) (K : Submodule k E) :
    finrank k (range f) + finrank k K ≤
      finrank k (range (f.domRestrict K)) + finrank k E := by
  have sub : (ker (f.domRestrict K)).map K.subtype ≤ ker f := by
    rintro _ ⟨y, hy, rfl⟩
    exact hy
  have bound := Submodule.finrank_mono sub
  rw [Submodule.finrank_map_subtype_eq] at bound
  have := f.finrank_range_add_finrank_ker
  have h := (f.domRestrict K).finrank_range_add_finrank_ker
  omega

variable (D : Module.End k E) (T : Submodule k E)

/-- L is the filtration just below a chosen grade, M the filtration
at that grade. The result bounds the entire tail of T above L. -/
theorem cutoff (L M : Submodule k E) (reg : D.ker = range D)
    (drop : M.map D ≤ L) :
    finrank k (range (L.mkQ.domRestrict T)) ≤
      finrank k (range (D.domRestrict T)) + finrank k (E ⧸ M) := by
  let K := ker (D.domRestrict T)
  have sub : range ((L.mkQ.domRestrict T).domRestrict K) ≤ range (L.mkQ.comp D) := by
    rintro _ ⟨y, rfl⟩
    have hy : (y.val : E) ∈ D.ker := y.property
    rw [reg] at hy
    obtain ⟨x, hx⟩ := hy
    exact ⟨x, congrArg L.mkQ hx⟩
  have sub' : M ≤ ker (L.mkQ.comp D) := by
    intro x hx
    change L.mkQ (D x) = 0
    rw [Submodule.mkQ_apply, Submodule.Quotient.mk_eq_zero]
    exact drop ⟨x, hx, rfl⟩
  have h₁ := Submodule.finrank_mono sub
  have h₂ := Submodule.finrank_mono sub'
  have h₃ := (L.mkQ.comp D).finrank_range_add_finrank_ker
  have h₄ := M.finrank_quotient_add_finrank
  have h₅ := (D.domRestrict T).finrank_range_add_finrank_ker
  have h₆ := cost (L.mkQ.domRestrict T) K
  dsimp only [K] at h₁ h₆
  omega

theorem top (L : Submodule k E) (reg : D.ker = range D)
    (drop : range D ≤ L) :
    finrank k (range (L.mkQ.domRestrict T)) ≤ finrank k (range (D.domRestrict T)) := by
  have sub : ker (D.domRestrict T) ≤ ker (L.mkQ.domRestrict T) := by
    intro x hx
    have h : (x : E) ∈ D.ker := hx
    rw [reg] at h
    change L.mkQ x = 0
    rw [Submodule.mkQ_apply, Submodule.Quotient.mk_eq_zero]
    exact drop h
  have h₁ := Submodule.finrank_mono sub
  have h₂ := (D.domRestrict T).finrank_range_add_finrank_ker
  have h₃ := (L.mkQ.domRestrict T).finrank_range_add_finrank_ker
  omega

/-- For a stable image each exchange pair consumes two slots. -/
theorem twice_rank (reg : D.ker = range D) (stable : T.map D ≤ T) :
    2 * finrank k (range (D.domRestrict T)) ≤ finrank k T := by
  have sub : range (D.domRestrict T) ≤
      (ker (D.domRestrict T)).map T.subtype := by
    intro y hy
    have ht : y ∈ T := stable (by rwa [range_domRestrict] at hy)
    have hk : y ∈ D.ker := by
      rw [reg]
      obtain ⟨x, rfl⟩ := hy
      exact ⟨x.val, rfl⟩
    exact ⟨⟨y, ht⟩, hk, rfl⟩
  have h := Submodule.finrank_mono sub
  rw [Submodule.finrank_map_subtype_eq] at h
  have h' := (D.domRestrict T).finrank_range_add_finrank_ker
  omega

theorem singleton (L : Submodule k E) (reg : D.ker = range D)
    (drop : range D ≤ L) (stable : T.map D ≤ T) (one : finrank k T = 1) :
    T ≤ L := by
  have h := twice_rank D T reg stable
  have ht := top D T L reg drop
  have z : finrank k (range (L.mkQ.domRestrict T)) = 0 := by omega
  rw [Submodule.finrank_eq_zero, range_eq_bot] at z
  intro x hx
  rw [← Submodule.Quotient.mk_eq_zero, ← Submodule.mkQ_apply]
  exact DFunLike.congr_fun z ⟨x, hx⟩

#print axioms cost
#print axioms cutoff
#print axioms top
#print axioms twice_rank
#print axioms singleton

end Jones.SwapOdd
