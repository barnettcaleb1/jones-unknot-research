import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Data.Nat.Factorial.Basic

/-!
# Passing from a logarithm to a paired closure

P lifts paired coordinates and D takes their differences. The geometric
inputs are exactness at W, the vanishing of D L P for the logarithm L,
and preservation of the paired subspace by both changes of coordinates.
In the exponential application the finite expansion of transport in L
must also be supplied. The change of coordinates can be any linear
equivalence with the stated preservation properties.
-/

namespace Jones.PairLog

variable {K V W : Type*} [Field K] [AddCommGroup V] [Module K V]
  [AddCommGroup W] [Module K W]
  (P : V →ₗ[K] W) (D : W →ₗ[K] V) (L : Module.End K W)

theorem power_preserves (exactW : LinearMap.ker D = LinearMap.range P)
    (vanish : D.comp (L.comp P) = 0) (n : ℕ) {w : W}
    (hw : w ∈ LinearMap.range P) :
    (L ^ n) w ∈ LinearMap.range P := by
  induction n with
  | zero =>
    rw [pow_zero]
    exact hw
  | succ n ih =>
    obtain ⟨v, hv⟩ := ih
    rw [pow_succ', Module.End.mul_eq_comp, LinearMap.comp_apply, ← hv,
      ← exactW, LinearMap.mem_ker]
    exact LinearMap.congr_fun vanish v

/-- The finite set of exponents can include zero, allowing a constant term. -/
theorem polynomial_closure (exactW : LinearMap.ker D = LinearMap.range P)
    (vanish : D.comp (L.comp P) = 0) (B : Module.End K W)
    (S : Finset ℕ) (c : ℕ → K) (expansion : B = ∑ n ∈ S, c n • L ^ n)
    (g : W ≃ₗ[K] W)
    (fg : ∀ w ∈ LinearMap.range P, g w ∈ LinearMap.range P)
    (bg : ∀ w ∈ LinearMap.range P, g.symm w ∈ LinearMap.range P) :
    D.comp ((g.toLinearMap.comp (B.comp g.symm.toLinearMap)).comp P) = 0 := by
  apply LinearMap.ext
  intro v
  change D (g (B (g.symm (P v)))) = 0
  apply LinearMap.mem_ker.mp
  rw [exactW]
  apply fg
  rw [expansion, LinearMap.sum_apply]
  apply Submodule.sum_mem
  intro n _
  rw [LinearMap.smul_apply]
  exact Submodule.smul_mem _ _ (power_preserves P D L exactW vanish n
    (bg _ ⟨v, rfl⟩))

/-- A truncated exponential over a characteristic-zero field. -/
theorem exponential_closure [CharZero K]
    (exactW : LinearMap.ker D = LinearMap.range P)
    (vanish : D.comp (L.comp P) = 0) (B : Module.End K W)
    (N : ℕ) (expansion : B = ∑ n ∈ Finset.range N, (n.factorial : K)⁻¹ • L ^ n)
    (g : W ≃ₗ[K] W)
    (fg : ∀ w ∈ LinearMap.range P, g w ∈ LinearMap.range P)
    (bg : ∀ w ∈ LinearMap.range P, g.symm w ∈ LinearMap.range P) :
    D.comp ((g.toLinearMap.comp (B.comp g.symm.toLinearMap)).comp P) = 0 :=
  polynomial_closure P D L exactW vanish B (Finset.range N)
    (fun n => (n.factorial : K)⁻¹) expansion g fg bg

end Jones.PairLog

#print axioms Jones.PairLog.power_preserves
#print axioms Jones.PairLog.polynomial_closure
#print axioms Jones.PairLog.exponential_closure
