import Mathlib.LinearAlgebra.Basis.VectorSpace
import Mathlib.LinearAlgebra.Quotient.Basic

/-!
The linear part of face specialization. The two complementary spaces
represent cuts and flows, and restriction forgets all frozen coordinates.
Vector-valued weights allow the universal quotient in the last theorem.
-/
namespace Jones.FaceWeights

variable {k E T Y : Type*} [Field k]
  [AddCommGroup E] [Module k E] [AddCommGroup T] [Module k T]
  [AddCommGroup Y] [Module k Y]

/-- The two conditions on the endpoints exclude a pure vector even if
one allows both pure cuts and pure flows at once. -/
theorem separate {C L U V P Q : Submodule k E}
    (h : Disjoint C L) (u : U ≤ C) (v : V ≤ L)
    (p : P ≤ C) (q : Q ≤ L)
    (hp : Disjoint U P) (hq : Disjoint V Q) :
    Disjoint (U ⊔ V) (P ⊔ Q) := by
  apply Submodule.disjoint_def.mpr
  intro x hx hy
  obtain ⟨a, ha, b, hb, hab⟩ := Submodule.mem_sup.mp hx
  obtain ⟨c, hc, d, hd, hcd⟩ := Submodule.mem_sup.mp hy
  have e : a - c = d - b := sub_eq_sub_iff_add_eq_add.mpr (by
    rw [hab, add_comm d c, hcd])
  have z := Submodule.disjoint_def.mp h (a-c) (C.sub_mem (u ha) (p hc))
    (by rw [e]; exact L.sub_mem (q hd) (v hb))
  have ac := sub_eq_zero.mp z
  have db := sub_eq_zero.mp (e.symm.trans z)
  have a0 := Submodule.disjoint_def.mp hp a ha (ac.symm ▸ hc)
  have b0 := Submodule.disjoint_def.mp hq b hb (db ▸ hd)
  rw [← hab, a0, b0, add_zero]

/-- A functional on a face comes from weights on its active sites
exactly when it kills the kernel of restriction on that face. -/
theorem remove (U : Submodule k E) (r : E →ₗ[k] T) (z : E →ₗ[k] Y) :
    U ⊓ r.ker ≤ z.ker ↔ ∃ b : T →ₗ[k] Y, ∀ x ∈ U, z x = b (r x) := by
  constructor
  · intro h
    let a := r.domRestrict U
    let f := z.domRestrict U
    have hf : a.ker ≤ f.ker := by
      intro x hx
      exact h (show x.val ∈ U ⊓ r.ker from ⟨x.property, hx⟩)
    let j := a.ker.liftQ a le_rfl
    obtain ⟨g, hg⟩ := j.exists_leftInverse_of_injective
      (a.ker.ker_liftQ_eq_bot a le_rfl le_rfl)
    refine ⟨(a.ker.liftQ f hf).comp g, ?_⟩
    intro x hx
    let y : U := ⟨x,hx⟩
    have eq : g (r x) = a.ker.mkQ y := by
      have t := LinearMap.congr_fun hg (a.ker.mkQ y)
      simpa [j, a, y] using t
    rw [LinearMap.comp_apply, eq]
    simp [f, y]
  · rintro ⟨b, hb⟩ x ⟨hx,hr⟩
    rw [LinearMap.mem_ker, hb x hx, LinearMap.mem_ker.mp hr, map_zero]

theorem detects (P S : Submodule k E) :
    Disjoint S P ↔ ∀ x ∈ P, x ≠ 0 → S.mkQ x ≠ 0 := by
  rw [Submodule.disjoint_def]
  constructor
  · intro h x hx hn h0
    exact hn (h x ((Submodule.Quotient.mk_eq_zero S).mp h0) hx)
  · intro h x hx hp
    by_contra hn
    exact h x hp hn ((Submodule.Quotient.mk_eq_zero S).mpr hx)

/-- One vector weight works on all chosen faces. The active corrections
are allowed to differ on different faces. -/
theorem simultaneously {ι : Type*} (U : ι → Submodule k E) (r : ι → E →ₗ[k] T)
    (P Q S : Submodule k E)
    (sp : Disjoint S P) (sq : Disjoint S Q)
    (big : ∀ i, U i ⊓ (r i).ker ≤ S) :
    (∀ x ∈ P, x ≠ 0 → S.mkQ x ≠ 0) ∧
    (∀ x ∈ Q, x ≠ 0 → S.mkQ x ≠ 0) ∧
    ∀ i, ∃ b : T →ₗ[k] (E ⧸ S), ∀ x ∈ U i, S.mkQ x = b (r i x) := by
  refine ⟨(detects P S).mp sp, (detects Q S).mp sq, ?_⟩
  intro i
  apply (remove (U i) (r i) S.mkQ).mp
  rw [Submodule.ker_mkQ]
  exact big i

/-- Under the strong avoidance condition the disjointness test is necessary. -/
theorem necessary {ι : Type*} (U : ι → Submodule k E) (r : ι → E →ₗ[k] T)
    (P : Submodule k E) (z : E →ₗ[k] Y)
    (good : ∀ x ∈ P, x ≠ 0 → z x ≠ 0)
    (face : ∀ i, ∃ b : T →ₗ[k] Y, ∀ x ∈ U i, z x = b (r i x)) :
    Disjoint (⨆ i, U i ⊓ (r i).ker) P := by
  have h : (⨆ i, U i ⊓ (r i).ker) ≤ z.ker :=
    iSup_le fun i => (remove (U i) (r i) z).mpr (face i)
  apply Submodule.disjoint_def.mpr
  intro x hx hp
  by_contra hn
  exact good x hp hn (LinearMap.mem_ker.mp (h hx))

end Jones.FaceWeights

#print axioms Jones.FaceWeights.separate
#print axioms Jones.FaceWeights.remove
#print axioms Jones.FaceWeights.detects
#print axioms Jones.FaceWeights.simultaneously
#print axioms Jones.FaceWeights.necessary
