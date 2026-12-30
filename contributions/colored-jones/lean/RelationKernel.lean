import Mathlib.LinearAlgebra.FreeModule.PID
import Mathlib.Data.Nat.Prime.Defs
import Mathlib.Algebra.EuclideanDomain.Int

/-!
# Recovering saturated relations from one residue characteristic

If C is saturated and K is p-saturated, agreement modulo p forces C = K
whenever C ≤ K in a finitely generated abelian group. The argument for a
common kernel of integer forms works without finite generation.
-/

namespace Jones.RelationKernel

variable {M : Type*} [AddCommGroup M] {C K : Submodule ℤ M} {p : ℕ}

/-- An integer form killing C is divisible on K by every power of p. -/
theorem pow_dvd (sub : C ≤ K)
    (sat : ∀ x : M, p • x ∈ K → x ∈ K)
    (cover : ∀ x ∈ K, ∃ c ∈ C, ∃ y : M, x = c + p • y)
    (f : M →ₗ[ℤ] ℤ) (zero : ∀ c ∈ C, f c = 0)
    (n : ℕ) : ∀ x ∈ K, (p : ℤ) ^ n ∣ f x := by
  induction n with
  | zero => simp
  | succ n ih =>
    intro x hx
    obtain ⟨c, hc, y, rfl⟩ := cover x hx
    have hy := sat y (by simpa using K.sub_mem hx (sub hc))
    obtain ⟨z, hz⟩ := ih y hy
    refine ⟨z, ?_⟩
    rw [map_add, zero c hc, zero_add, map_nsmul, nsmul_eq_mul, hz,
      pow_succ', mul_assoc]

/-- Therefore every integer form killing C also kills K. -/
theorem vanish (hp : 1 < p) (sub : C ≤ K)
    (sat : ∀ x : M, p • x ∈ K → x ∈ K)
    (cover : ∀ x ∈ K, ∃ c ∈ C, ∃ y : M, x = c + p • y)
    (f : M →ₗ[ℤ] ℤ) (zero : ∀ c ∈ C, f c = 0)
    (x : M) (hx : x ∈ K) : f x = 0 := by
  by_contra h
  obtain ⟨z, hz⟩ := pow_dvd sub sat cover f zero (f x).natAbs x hx
  have hd : p ^ (f x).natAbs ∣ (f x).natAbs :=
    ⟨z.natAbs, by simpa [Int.natAbs_mul, Int.natAbs_pow] using congrArg Int.natAbs hz⟩
  exact (Nat.lt_pow_self hp).not_ge (Nat.le_of_dvd (Int.natAbs_pos.mpr h) hd)

/-- Common kernels require no finite generation of the ambient group. -/
theorem of_forms {ι : Type*} (forms : ι → M →ₗ[ℤ] ℤ)
    (kernel : ∀ x : M, x ∈ C ↔ ∀ i, forms i x = 0)
    (hp : 1 < p) (sub : C ≤ K)
    (sat : ∀ x : M, p • x ∈ K → x ∈ K)
    (cover : ∀ x ∈ K, ∃ c ∈ C, ∃ y : M, x = c + p • y) : C = K := by
  refine le_antisymm sub fun x hx => (kernel x).mpr fun i => ?_
  exact vanish hp sub sat cover (forms i) (fun c hc => (kernel c).mp hc i) x hx

/-- For saturated C use the coordinate forms of the free quotient. -/
theorem of_saturated [Module.Finite ℤ M] (hp : 1 < p) (sub : C ≤ K)
    (satC : ∀ (a : ℤ) (x : M), a ≠ 0 → a • x ∈ C → x ∈ C)
    (satK : ∀ x : M, p • x ∈ K → x ∈ K)
    (cover : ∀ x ∈ K, ∃ c ∈ C, ∃ y : M, x = c + p • y) : C = K := by
  let : Module.IsTorsionFree ℤ (M ⧸ C) := by
    refine Module.IsTorsionFree.of_smul_eq_zero fun a z haz => ?_
    obtain ⟨x, rfl⟩ := C.mkQ_surjective z
    by_cases ha : a = 0
    · exact Or.inl ha
    right
    rw [← map_smul] at haz
    exact (Submodule.Quotient.mk_eq_zero C).mpr
      (satC a x ha ((Submodule.Quotient.mk_eq_zero C).mp haz))
  let : Module.Finite ℤ (M ⧸ C) := Module.Finite.of_surjective C.mkQ C.mkQ_surjective
  let b := Module.Free.chooseBasis ℤ (M ⧸ C)
  refine of_forms (fun i => (b.coord i).comp C.mkQ) ?_ hp sub satK cover
  intro x
  constructor
  · intro hx i
    have hz : C.mkQ x = 0 := (Submodule.Quotient.mk_eq_zero C).mpr hx
    simp [hz]
  · intro hx
    apply (Submodule.Quotient.mk_eq_zero C).mp
    apply b.repr.injective
    rw [map_zero]
    exact Finsupp.ext hx

/-- The exponent-lattice formulation. -/
theorem lattice {s : ℕ} {C K : Submodule ℤ (Fin s → ℤ)}
    (hp : p.Prime) (sub : C ≤ K)
    (satC : ∀ (a : ℤ) x, a ≠ 0 → a • x ∈ C → x ∈ C)
    (satK : ∀ x, p • x ∈ K → x ∈ K)
    (cover : ∀ x ∈ K, ∃ c ∈ C, ∃ y, x = c + p • y) : C = K :=
  of_saturated hp.one_lt sub satC satK cover

#print axioms pow_dvd
#print axioms vanish
#print axioms of_forms
#print axioms of_saturated
#print axioms lattice

end Jones.RelationKernel
