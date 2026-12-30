import Mathlib.GroupTheory.PGroup
import Mathlib.Data.ZMod.Basic
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.CharP.Two
import Mathlib.LinearAlgebra.Basis.VectorSpace
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.Tactic.NormNum

/-!
# An odd vector generates a transitive permutation module of a 2-group

The action on vectors is pullback by the inverse permutation.  The proof uses
the fixed-point congruence for finite actions of p-groups.  Finiteness of the
group itself is unnecessary: only the permutation module must be finite.
-/

namespace Jones.OddOrbit

open scoped BigOperators

abbrev F₂ := ZMod 2

variable {G ι : Type*} [Group G] [Fintype ι] [MulAction G ι]

/-- The permutation action on coordinate vectors. -/
def translate (g : G) (v : ι → F₂) : ι → F₂ := fun i => v (g⁻¹ • i)

omit [Fintype ι] in
@[simp] theorem translate_one (v : ι → F₂) : translate (1 : G) v = v := by
  funext i
  simp [translate]

omit [Fintype ι] in
@[simp] theorem translate_mul (g h : G) (v : ι → F₂) :
    translate (g * h) v = translate g (translate h v) := by
  funext i
  simp [translate, mul_smul]

/-- The coordinate pairing over the field with two elements. -/
def pairing (y v : ι → F₂) : F₂ := ∑ i, y i * v i

theorem pairing_translate (g h : G) (y v : ι → F₂) :
    pairing (translate g y) (translate h v) = pairing y (translate (g⁻¹ * h) v) := by
  classical
  apply Fintype.sum_equiv (MulAction.toPerm g⁻¹)
  intro i
  simp [translate, mul_smul]

/-- Restrict the permutation action to an invariant subspace. -/
@[instance_reducible] def submoduleAction (W : Submodule F₂ (ι → F₂))
    (hW : ∀ (g : G) y, y ∈ W → translate g y ∈ W) : MulAction G W where
  smul g y := ⟨translate g y, hW g y y.property⟩
  one_smul y := Subtype.ext (translate_one (G := G) (y : ι → F₂))
  mul_smul g h y := Subtype.ext (translate_mul g h (y : ι → F₂))

/-- A nonzero invariant subspace contains a nonzero constant vector. -/
theorem exists_nonzero_constant [Nonempty ι] [MulAction.IsPretransitive G ι]
    (hG : IsPGroup 2 G) (W : Submodule F₂ (ι → F₂))
    (hW : ∀ (g : G) y, y ∈ W → translate g y ∈ W) (hne : W ≠ ⊥) :
    ∃ a : F₂, a ≠ 0 ∧ (fun _ : ι => a) ∈ W := by
  classical
  let : MulAction G W := submoduleAction W hW
  obtain ⟨y, hy, hy0⟩ := W.ne_bot_iff.mp hne
  let yW : W := ⟨y, hy⟩
  have hyW : yW ≠ 0 := by
    intro h
    exact hy0 (congrArg Subtype.val h)
  have htwo : (2 : ℕ) • yW = 0 := by
    apply Subtype.ext
    funext i
    change (2 : ℕ) • y i = 0
    exact CharTwo.two_nsmul (y i)
  have hdvd : 2 ∣ Nat.card W := by
    have ho : addOrderOf yW = 2 := addOrderOf_eq_prime htwo hyW
    simpa only [ho] using addOrderOf_dvd_natCard yW
  have hzero : (0 : W) ∈ MulAction.fixedPoints G W := by
    rw [MulAction.mem_fixedPoints]
    intro g
    apply Subtype.ext
    rfl
  obtain ⟨b, hb, hb0⟩ :=
    hG.exists_fixed_point_of_prime_dvd_card_of_fixed_point W hdvd hzero
  have hfix (g : G) : translate g (b : ι → F₂) = b := by
    exact congrArg Subtype.val (MulAction.mem_fixedPoints.mp hb g)
  let i₀ : ι := Classical.choice inferInstance
  let bv : ι → F₂ := b
  have hconstant (i : ι) : bv i = bv i₀ := by
    obtain ⟨g, hg⟩ := MulAction.exists_smul_eq G i i₀
    have h := congrFun (hfix g) (g • i)
    change bv (g⁻¹ • (g • i)) = bv (g • i) at h
    rw [inv_smul_smul, hg] at h
    exact h
  have heq : (b : ι → F₂) = fun _ => bv i₀ := funext hconstant
  refine ⟨bv i₀, ?_, heq ▸ b.property⟩
  intro h
  apply hb0
  apply Subtype.ext
  funext i
  simpa [h] using (hconstant i).symm

/-- The vectors annihilating every translate of `v`. -/
def orbitOrthogonal (v : ι → F₂) : Submodule F₂ (ι → F₂) where
  carrier := {y | ∀ g : G, pairing y (translate g v) = 0}
  zero_mem' := by simp [pairing]
  add_mem' := by
    intro y z hy hz g
    simp only [pairing, Pi.add_apply, add_mul, Finset.sum_add_distrib] at *
    rw [hy g, hz g, zero_add]
  smul_mem' := by
    intro a y hy g
    simp only [pairing, Pi.smul_apply, smul_eq_mul, mul_assoc, ← Finset.mul_sum] at *
    rw [hy g, mul_zero]

theorem orbitOrthogonal_invariant (v : ι → F₂) (g : G) (y : ι → F₂)
    (hy : y ∈ orbitOrthogonal (G := G) v) :
    translate g y ∈ orbitOrthogonal (G := G) v := by
  intro h
  rw [pairing_translate]
  exact hy (g⁻¹ * h)

/-- An odd coordinate sum makes the annihilator of the orbit zero. -/
theorem orbitOrthogonal_eq_bot [Nonempty ι] [MulAction.IsPretransitive G ι]
    (hG : IsPGroup 2 G) (v : ι → F₂) (hodd : ∑ i, v i = 1) :
    orbitOrthogonal (G := G) v = ⊥ := by
  by_contra hne
  obtain ⟨a, ha, haW⟩ := exists_nonzero_constant hG (orbitOrthogonal (G := G) v)
    (orbitOrthogonal_invariant v) hne
  have h := haW (1 : G)
  simp only [translate_one, pairing, ← Finset.mul_sum, hodd, mul_one] at h
  exact ha h

/-- Equivalently, no nonzero coordinate functional kills every translate. -/
theorem annihilator_eq_zero [Nonempty ι] [MulAction.IsPretransitive G ι]
    (hG : IsPGroup 2 G) (v : ι → F₂) (hodd : ∑ i, v i = 1)
    (y : ι → F₂) (hy : ∀ g : G, pairing y (translate g v) = 0) : y = 0 := by
  have hmem : y ∈ orbitOrthogonal (G := G) v := hy
  rw [orbitOrthogonal_eq_bot hG v hodd, Submodule.mem_bot] at hmem
  exact hmem

/-- Every linear functional on coordinate vectors has the coordinate pairing form. -/
theorem dual_eq_pairing [DecidableEq ι] (φ : Module.Dual F₂ (ι → F₂)) (x : ι → F₂) :
    φ x = pairing (fun i => φ (Pi.single i 1)) x := by
  classical
  calc
    φ x = φ (∑ i, Pi.single i (x i)) := congrArg φ (Finset.univ_sum_single x).symm
    _ = ∑ i, φ (Pi.single i (x i)) := by rw [map_sum]
    _ = pairing (fun i => φ (Pi.single i 1)) x := by
      apply Finset.sum_congr rfl
      intro i _
      have hs : Pi.single i (x i) = x i • (Pi.single i (1 : F₂)) := by
        funext j
        by_cases hji : j = i <;> simp [hji]
      rw [hs, map_smul]
      exact mul_comm _ _

/-- The translates of a vector with coordinate sum one span the whole permutation module. -/
theorem span_translates_eq_top [Nonempty ι] [MulAction.IsPretransitive G ι]
    (hG : IsPGroup 2 G) (v : ι → F₂) (hodd : ∑ i, v i = 1) :
    Submodule.span F₂ (Set.range fun g : G => translate g v) = ⊤ := by
  classical
  apply Submodule.dualAnnihilator_eq_bot_iff.mp
  rw [Submodule.eq_bot_iff]
  intro φ hφ
  let y : ι → F₂ := fun i => φ (Pi.single i 1)
  have hy (g : G) : pairing y (translate g v) = 0 := by
    rw [← dual_eq_pairing]
    exact (Submodule.mem_dualAnnihilator φ).mp hφ _
      (Submodule.subset_span ⟨g, rfl⟩)
  have hy0 := annihilator_eq_zero hG v hodd y hy
  apply LinearMap.ext
  intro x
  rw [dual_eq_pairing]
  change pairing y x = 0
  rw [hy0]
  simp [pairing]

end Jones.OddOrbit

#print axioms Jones.OddOrbit.exists_nonzero_constant
#print axioms Jones.OddOrbit.orbitOrthogonal_eq_bot
#print axioms Jones.OddOrbit.annihilator_eq_zero
#print axioms Jones.OddOrbit.span_translates_eq_top
