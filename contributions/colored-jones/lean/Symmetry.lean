import Mathlib.LinearAlgebra.Vandermonde
import Mathlib.LinearAlgebra.LinearIndependent.Lemmas
import Mathlib.Algebra.BigOperators.Group.Finset.Basic

/-! Classical separation of even parallels and the kernel of an invariant map.
The two coefficient fields are unrelated. The lift of independence from isolated
characters to generic skeins is a geometric input. -/
namespace Jones.Symmetry
open Matrix

variable {F : Type} [Field F] {n : ℕ}

/-- Use the zeroth row as base point, removing the constant column. -/
theorem separated (u : Fin (n+1) → F) (hu : Function.Injective u) :
    LinearIndependent F (fun j : Fin n => fun i : Fin (n+1) =>
      (u i)^(j.val+1) - (u 0)^(j.val+1)) := by
  rw [Fintype.linearIndependent_iff]
  intro c hc
  let d : Fin (n+1) → F :=
    Fin.cons (-(∑ j : Fin n, (u 0)^(j.val+1) * c j)) c
  have hd : d = 0 := by
    apply Matrix.eq_zero_of_forall_index_sum_pow_mul_eq_zero hu
    intro i
    have h := congrFun hc i
    simp only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul, Pi.zero_apply,
      mul_sub, Finset.sum_sub_distrib] at h
    rw [Fin.sum_univ_succ]
    simp only [d, Fin.cons_zero, Fin.cons_succ, Fin.val_zero, Fin.val_succ,
      pow_zero, one_mul]
    rw [neg_add_eq_sub, ← Finset.sum_sub_distrib]
    rw [← Finset.sum_sub_distrib] at h
    simpa only [mul_comm] using h
  intro j
  simpa [d] using congrFun hd j.succ

variable {K V W : Type} [Field K] [AddCommGroup V] [Module K V]
    [AddCommGroup W] [Module K W]

/-- Two lists of actual skeins with common measurements.
The zeroth node is the trace square at the inactive summand. -/
theorem parallel_kernel (u : Fin (n+1) → F) (hu : Function.Injective u)
    (left right : Fin n → V) (ev : V →ₗ[K] W)
    (symm : ∀ j, ev (left j) = ev (right j))
    (lift : LinearIndependent F (fun j : Fin n => fun i : Fin (n+1) =>
      (u i)^(j.val+1) - (u 0)^(j.val+1)) →
      LinearIndependent K (fun j => left j - right j)) :
    LinearIndependent K (fun j => left j - right j) ∧
    ∀ j, left j - right j ∈ LinearMap.ker ev := by
  refine ⟨lift (separated u hu), fun j => ?_⟩
  rw [LinearMap.mem_ker, map_sub, symm, sub_self]

/-- The orbit differences cannot hide a fixed element in characteristic zero. -/
theorem fixed_separation [CharZero K] {G : Type} [Group G] [Fintype G]
    (act : G → V →ₗ[K] V)
    (law : ∀ g h v, act (g*h) v = act g (act h v))
    (x : V) (fixed : ∀ g, act g x = x)
    (hidden : x ∈ Submodule.span K {y : V | ∃ g v, y = act g v - v}) :
    x = 0 := by
  classical
  let total : V →ₗ[K] V := ∑ g, act g
  have hle : Submodule.span K {y : V | ∃ g v, y = act g v - v} ≤ LinearMap.ker total := by
    apply Submodule.span_le.mpr
    rintro y ⟨g,v,rfl⟩
    rw [SetLike.mem_coe, LinearMap.mem_ker, map_sub, sub_eq_zero]
    simp only [total, LinearMap.sum_apply, ← law]
    exact Equiv.sum_comp (Equiv.mulRight g) (fun h => act h v)
  have hx := LinearMap.mem_ker.mp (hle hidden)
  simp only [total, LinearMap.sum_apply, fixed, Finset.sum_const,
    Finset.card_univ, ← Nat.cast_smul_eq_nsmul K] at hx
  exact (smul_eq_zero.mp hx).resolve_left (Nat.cast_ne_zero.mpr Fintype.card_ne_zero)

end Jones.Symmetry
#print axioms Jones.Symmetry.separated
#print axioms Jones.Symmetry.parallel_kernel
#print axioms Jones.Symmetry.fixed_separation
