import Mathlib.LinearAlgebra.TensorProduct.Basic
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.Tactic.Module

/-!
The period comparison from signed flattenings. The analytic and topological
formulas are inputs. V models the complex numbers as a rational vector space,
e the unit, p,q the half indices, r the Rogers term divided by 2π².
-/
namespace Jones.Period
open TensorProduct Finset
noncomputable section
variable {V : Type*} [AddCommGroup V] [Module ℚ V]

def alt : V →ₗ[ℚ] V →ₗ[ℚ] V ⊗[ℚ] V :=
  TensorProduct.mk ℚ V V - (TensorProduct.mk ℚ V V).flip

lemma flatTerm (x y e r : V) (p q b : ℚ) :
    alt x y + alt e r =
    alt (x + p • e) (y - q • e) + alt e (r - (q • x + p • y) + b • e) := by
  simp only [alt, LinearMap.sub_apply, LinearMap.flip_apply, mk_apply,
    add_tmul, sub_tmul, tmul_add, tmul_sub, ← smul_tmul', tmul_smul]
  module

lemma kernel {e u : V} (he : e ≠ 0) (h : alt e u = 0) :
    ∃ a : ℚ, u = a • e := by
  obtain ⟨f,hf⟩ := Module.Projective.exists_dual_eq_one ℚ he
  let g : V ⊗[ℚ] V →ₗ[ℚ] V :=
    TensorProduct.lift (f.smulRight (LinearMap.id : V →ₗ[ℚ] V))
  have H := congrArg g h
  change g (e ⊗ₜ[ℚ] u - u ⊗ₜ[ℚ] e) = g 0 at H
  simp only [g, map_sub, lift.tmul, LinearMap.smulRight_apply,
    LinearMap.smul_apply, LinearMap.id_apply, hf, one_smul, map_zero, sub_eq_zero] at H
  exact ⟨f u,H⟩


theorem compare {ι : Type*} (s : Finset ι) (x y r : ι → V)
    (w p q b : ι → ℚ) {e R C : V} (he : e ≠ 0)
    (hflat : ∑ i ∈ s, w i • alt (x i + p i • e) (y i - q i • e) = 0)
    (hreg : alt e ((-2 : ℚ) • R) =
       ∑ i ∈ s, w i • (alt (x i) (y i) + alt e (r i)))
    (hcs : alt e ((-2 : ℚ) • C) =
       alt e (∑ i ∈ s, w i • (r i - (q i • x i + p i • y i) + b i • e))) :
    ∃ a : ℚ, R - C = a • e := by
  have h : alt e ((-2 : ℚ) • R - (-2 : ℚ) • C) = 0 := by
    rw [map_sub, hreg, hcs, map_sum]
    simp_rw [map_smul, fun i => flatTerm (x i) (y i) e (r i) (p i) (q i) (b i),
      smul_add]
    rw [Finset.sum_add_distrib, hflat, zero_add, sub_self]
  obtain ⟨a,ha⟩ := kernel he h
  refine ⟨(-1/2 : ℚ)*a, ?_⟩
  rw [mul_smul, ← ha]
  module

#print axioms flatTerm
#print axioms kernel
#print axioms compare
end
end Jones.Period
