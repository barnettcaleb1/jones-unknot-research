import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Algebra.Module.LinearMap.End
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

/-!
# Changing one crossing after a motion of the closing arcs

The skein argument supplies joint separation by the rows, the
idempotents and the twist scalar. The theorem here deduces a single
varying letter from those hypotheses. The final step proves the
existence of real zeros for the resulting functions.
-/

namespace Jones.CrossingRows

section Linear
variable {R M ι : Type*} [CommRing R] [AddCommGroup M] [Module R M]

/-- Extract the column from a baseline and its perturbed values. -/
theorem read_column [IsDomain R] (f : M →ₗ[R] R) (L : ι → M →ₗ[R] R)
    (separate : ∀ v, f v = 0 → (∀ i, L i v = 0) → v = 0)
    (x y : M) (a : R) (ha : a ≠ 0) (base : f x = f y)
    (test : ∀ i, f x + a * L i x = f y + a * L i y) : x = y := by
  apply sub_eq_zero.mp
  refine separate _ (by rw [map_sub, base, sub_self]) ?_
  intro i
  have h := test i
  rw [base] at h
  rw [map_sub, mul_left_cancel₀ ha (add_left_cancel h), sub_self]

/-- A projected displacement cannot disappear from all the rows. -/
theorem select_row (f : M →ₗ[R] R) (L : ι → M →ₗ[R] R)
    (separate : ∀ v, f v = 0 → (∀ i, L i v = 0) → v = 0)
    (P : Module.End R M) (x : M) (base : f (P x) = 0) (moved : P x ≠ 0) :
    ∃ i, L i (P x) ≠ 0 := by
  by_contra! h
  exact moved (separate _ base h)

/-- Powers of a twist with two channels. -/
theorem powers (H P : Module.End R M) (t : R)
    (step : ∀ v, H v = v + (t - 1) • P v)
    (idem : ∀ v, P (P v) = P v) (x : M) (n : ℕ) :
    (H ^ n) x = x + (t^n - 1) • P x := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [pow_succ', Module.End.mul_apply, ih, step, map_add, map_smul, idem,
      smul_add, smul_smul]
    simp only [add_assoc, ← add_smul]
    congr 2
    ring

/-- One member of the original fixed row set and one repeated motion
give an exact two-term expression, with nonzero varying coefficient. -/
theorem varying_row [IsDomain R] (f : M →ₗ[R] R) (L : ι → M →ₗ[R] R)
    (separate : ∀ v, f v = 0 → (∀ i, L i v = 0) → v = 0)
    (H P : Module.End R M) (t a : R) (ha : a ≠ 0)
    (step : ∀ v, H v = v + (t - 1) • P v)
    (idem : ∀ v, P (P v) = P v) (x : M) (base : f (P x) = 0)
    (moved : P x ≠ 0) :
    ∃ i, a * L i (P x) ≠ 0 ∧ ∀ n : ℕ,
      f ((H ^ n) x) + a * L i ((H ^ n) x) =
        (f x + a * L i x - a * L i (P x)) + a * L i (P x) * t^n := by
  obtain ⟨i,hi⟩ := select_row f L separate P x base moved
  refine ⟨i, mul_ne_zero ha hi, fun n => ?_⟩
  rw [powers H P t step idem, map_add, map_smul, base, map_add, map_smul]
  simp only [smul_eq_mul]
  ring

end Linear

section FiniteChoice

variable {K V I : Type*} [Field K] [AddCommGroup V] [Module K V]

/-- Return of a subspace under a positive power already implies invariance
under the associated idempotent. In a finite invariant family each member
has such a return for each letter. -/
theorem fixed_subspace (H P : I → Module.End K V) (t : K)
    (step : ∀ i v, H i v = v + (t - 1) • P i v)
    (idem : ∀ i v, P i (P i v) = P i v)
    (S : Submodule K V)
    (returns : ∀ i, ∃ n : ℕ, t^n ≠ 1 ∧ ∀ x ∈ S, (H i ^ n) x ∈ S) :
    ∀ i x, x ∈ S → P i x ∈ S := by
  intro i x hx
  obtain ⟨n, hn, ret⟩ := returns i
  have h := S.sub_mem (ret x hx) hx
  rw [powers (H i) (P i) t (step i) (idem i), add_sub_cancel_left] at h
  have h' := S.smul_mem (t^n - 1)⁻¹ h
  rwa [smul_smul, inv_mul_cancel₀ (sub_ne_zero.mpr hn), one_smul] at h'

end FiniteChoice

theorem negative_tail (t C B : ℝ) (ht : 1 < t) (hB : B < 0) :
    ∃ k : ℕ, ∀ n ≥ k, C + B * t^n < 0 := by
  obtain ⟨k,hk⟩ := pow_unbounded_of_one_lt (C / (-B)) ht
  refine ⟨k, fun n hn => ?_⟩
  have hn' := hk.trans_le (pow_le_pow_right₀ ht.le hn)
  have := (div_lt_iff₀ (neg_pos.mpr hB)).mp hn'
  linarith

/-- Once the sign of the crossing is chosen, every sufficiently long
power gives a neighbor with a root in the prescribed interval. -/
theorem roots (V : ℕ → ℝ → ℝ) (t T C B : ℝ) (ht : 1 < t) (hT : 1 < T) (hB : B < 0)
    (hc : ∀ n, ContinuousOn (V n) (Set.Icc 1 t))
    (h1 : ∀ n, V n 1 = 1)
    (he : ∀ n, V n t = C + B * T^n) :
    ∃ k : ℕ, ∀ n ≥ k, ∃ x ∈ Set.Ioo 1 t, V n x = 0 := by
  obtain ⟨k,hk⟩ := negative_tail T C B hT hB
  refine ⟨k, fun n hn => ?_⟩
  have v : V n t < 0 := by rw [he]; exact hk n hn
  have w : 0 < V n 1 := by rw [h1]; exact zero_lt_one
  obtain ⟨x,hx,h0⟩ := intermediate_value_Icc' ht.le (hc n)
    (show (0:ℝ) ∈ Set.Icc (V n t) (V n 1) from ⟨v.le, w.le⟩)
  refine ⟨x, ⟨hx.1.lt_of_ne ?_,hx.2.lt_of_ne ?_⟩,h0⟩
  · rintro rfl
    exact w.ne h0.symm
  · rintro rfl
    exact v.ne h0

end Jones.CrossingRows

#print axioms Jones.CrossingRows.read_column
#print axioms Jones.CrossingRows.select_row
#print axioms Jones.CrossingRows.powers
#print axioms Jones.CrossingRows.varying_row
#print axioms Jones.CrossingRows.negative_tail
#print axioms Jones.CrossingRows.roots
#print axioms Jones.CrossingRows.fixed_subspace
