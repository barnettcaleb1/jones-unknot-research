import Mathlib.Analysis.Complex.AbsMax
import Mathlib.Analysis.Complex.RemovableSingularity
import Mathlib.LinearAlgebra.LinearIndependent.Basic
import Mathlib.Tactic.Linarith

/-!
The sampling test along one complex line, then extraction of independent
differences of two disjoint parts of a grid. The deformation coordinates,
construction of the weighted polynomial and degree estimates, transfer at
isolated characters and topological equalities are inputs from the paper.
-/
namespace Jones.Grid
open Metric

theorem detect {g : ℂ → ℂ} (hol : Differentiable ℂ g)
    (peak : 0 < ‖g 0‖)
    (bd : ∀ z : ℂ, ‖z‖ = 4 → ‖g z‖ ≤ 2 * ‖g 0‖) :
    g 1 ≠ 0 := by
  intro vanish
  have dif : DifferentiableOn ℂ (dslope g 1) (Set.univ) :=
    (Complex.differentiableOn_dslope Filter.univ_mem).mpr hol.differentiableOn
  have value (z : ℂ) (hz : z ≠ 1) :
      ‖dslope g 1 z‖ = ‖g z‖ / ‖z - 1‖ := by
    rw [dslope_of_ne _ hz, slope, vanish, vsub_eq_sub, sub_zero, norm_smul, norm_inv,
        div_eq_mul_inv, mul_comm]
  have upper : ∀ z ∈ frontier (ball (0 : ℂ) 4),
      ‖dslope g 1 z‖ ≤ 2 * ‖g 0‖ / 3 := by
    rw [frontier_ball _ (by norm_num)]
    intro z hz
    rw [mem_sphere, dist_zero_right] at hz
    have hl := norm_sub_norm_le z (1 : ℂ)
    rw [hz, norm_one] at hl
    have hp : 3 ≤ ‖z - 1‖ := by linarith
    have ne : z ≠ 1 := by intro he; rw [he, norm_one] at hz; norm_num at hz
    rw [value z ne]
    exact div_le_div₀ (by positivity) (bd z hz) (by norm_num) hp
  have hh := Complex.norm_le_of_forall_mem_frontier_norm_le isBounded_ball
      (dif.mono (Set.subset_univ _)).diffContOnCl upper
      (subset_closure (mem_ball_self (by norm_num)))
  rw [value _ zero_ne_one, zero_sub, norm_neg, norm_one, div_one] at hh
  linarith

variable {F V W ι : Type} [Field F] [AddCommGroup V] [Module F V]
    [AddCommGroup W] [Module F W] [Fintype ι]

/-- Each paired block is indexed once. The two injections have disjoint
images as part of the hypothesis on the full array. -/
theorem kernel_family (v : ι ⊕ ι → V) (ev : V →ₗ[F] W)
    (free : LinearIndependent F v)
    (equal : ∀ i, ev (v (.inl i)) = ev (v (.inr i))) :
    LinearIndependent F (fun i => v (.inl i) - v (.inr i)) ∧
    ∀ i, v (.inl i) - v (.inr i) ∈ LinearMap.ker ev := by
  constructor
  · rw [Fintype.linearIndependent_iff]
    intro c hc i
    have h : ∑ j, (Sum.elim c (fun k => -c k) j) • v j = 0 := by
      rw [Fintype.sum_sum_type]
      simpa only [Sum.elim_inl, Sum.elim_inr, neg_smul, smul_add, smul_neg,
        Finset.sum_neg_distrib, Finset.sum_add_distrib, sub_eq_add_neg] using hc
    exact (Fintype.linearIndependent_iff.mp free _ h) (.inl i)
  · intro i
    rw [LinearMap.mem_ker, map_sub, equal, sub_self]

end Jones.Grid
#print axioms Jones.Grid.detect
#print axioms Jones.Grid.kernel_family
