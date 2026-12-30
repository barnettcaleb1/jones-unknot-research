import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Algebra.Module.BigOperators

/-!
# Support forced by vanishing moments

The coefficients can be in any module over the given field. In particular
the result applies to reductions of cyclotomic coefficients in characteristic
p even when that coefficient ring has zero divisors.
-/

namespace Jones.RootSupport
open Finset

variable {K ι M : Type*} [Field K] [AddCommGroup M] [Module K M] [Fintype ι]

/-- The first h power moments vanish, including moment zero when h is positive. -/
def Vanish (x : ι → K) (u : ι → M) (h : ℕ) : Prop :=
  ∀ k : ℕ, k < h → ∑ i, x i ^ k • u i = 0

open scoped Classical

/-- Eliminate one point at the cost of one moment. -/
theorem drop_point {x : ι → K} {u : ι → M} {h : ℕ}
    (hv : Vanish x u (h+1)) (j : ι) :
    Vanish x (fun i ↦ (x i - x j) • u i) h := by
  intro k hk
  calc
    _ = ∑ i, (x i ^ (k+1) • u i - x j • x i ^ k • u i) := by
      apply sum_congr rfl
      intro i _
      rw [← mul_smul, mul_sub, sub_smul, pow_succ, mul_comm _ (x j), mul_smul (x j)]
    _ = 0 := by
      rw [sum_sub_distrib, ← smul_sum, hv (k+1) (by omega), hv k (by omega),
        smul_zero, sub_zero]

/-- The vector-valued Vandermonde bound. -/
theorem support_bound {x : ι → K} (hx : Function.Injective x)
    {u : ι → M} {h : ℕ} (hv : Vanish x u h) (hu : ∃ i, u i ≠ 0) :
    h+1 ≤ #{i | u i ≠ 0} := by
  induction h generalizing u with
  | zero =>
    obtain ⟨j,hj⟩ := hu
    exact card_pos.mpr ⟨j, mem_filter.mpr ⟨mem_univ _,hj⟩⟩
  | succ h ih =>
    obtain ⟨j,hj⟩ := hu
    let v (i : ι) := (x i - x j) • u i
    have hu' : ∃ i, v i ≠ 0 := by
      by_contra hn
      have hz : ∑ i, u i = 0 := by simpa using hv 0 (by omega)
      have ho : ∀ i ∈ (univ : Finset ι), i ≠ j → u i = 0 := by
        intro i _ hne
        by_contra hi
        exact hn ⟨i, smul_ne_zero (sub_ne_zero.mpr (hx.ne hne)) hi⟩
      rw [sum_eq_single_of_mem j (mem_univ j) ho] at hz
      exact hj hz
    have hlt : #{i | v i ≠ 0} < #{i | u i ≠ 0} := by
      apply card_lt_card
      have hsub : ({i | v i ≠ 0} : Finset ι) ⊆ ({i | u i ≠ 0} : Finset ι) := by
        intro i hi
        obtain ⟨hi₁,hi₂⟩ := mem_filter.mp hi
        refine mem_filter.mpr ⟨hi₁,fun h₀ ↦ hi₂ ?_⟩
        simp [v,h₀]
      refine (ssubset_iff_of_subset hsub).mpr ⟨j,mem_filter.mpr ⟨mem_univ _,hj⟩,?_⟩
      simp [v]
    exact Nat.succ_le_of_lt (lt_of_le_of_lt (ih (drop_point hv j) hu') hlt)

/-- When the exponents fill a finite field, the constant moments vanish
on the same range. Subtract an arbitrary common coefficient. -/
theorem unequal_count [Fintype K] {u : K → M} {h : ℕ}
    (hh : h ≤ Fintype.card K - 1) (hv : Vanish id u h)
    (hu : ∃ i j, u i ≠ u j) (c : M) : h+1 ≤ #{i | u i ≠ c} := by
  have h' : Vanish (id : K → K) (fun i ↦ u i - c) h := by
    intro k hk
    simp only [smul_sub, sum_sub_distrib]
    rw [hv k hk, ← sum_smul]
    simp [FiniteField.sum_pow_lt_card_sub_one K k (lt_of_lt_of_le hk hh)]
  have hn : ∃ i, u i - c ≠ 0 := by
    obtain ⟨i,j,hij⟩ := hu
    by_contra h₀
    have he : ∀ z, u z = c := fun z ↦ sub_eq_zero.mp (Classical.byContradiction fun hz ↦ h₀ ⟨z,hz⟩)
    exact hij ((he i).trans (he j).symm)
  simpa only [ne_eq, sub_eq_zero] using support_bound Function.injective_id h' hn

theorem unequal_pairs [Fintype K] {u : K → M} {h : ℕ}
    (hh : h ≤ Fintype.card K - 1) (hv : Vanish id u h)
    (hu : ∃ i j, u i ≠ u j) :
    Fintype.card K * (h+1) ≤ ∑ j, #{i | u i ≠ u j} := by
  calc
    _ = ∑ _ : K, (h+1) := by simp
    _ ≤ _ := sum_le_sum fun j _ ↦ unequal_count hh hv hu (u j)

#print axioms drop_point
#print axioms support_bound
#print axioms unequal_count
#print axioms unequal_pairs
end Jones.RootSupport
