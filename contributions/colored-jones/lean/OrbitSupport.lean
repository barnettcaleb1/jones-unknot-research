import Mathlib.LinearAlgebra.FiniteDimensional.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Fin.Basic
import Mathlib.Tactic.ByContra

/-!
# Full periods in one filtration force every phase in a second

The first filtration has a cyclic orbit modulo an invariant subspace.
The second filtration has diagonal phase on each associated grade.
They need not split compatibly. Geometric exchange is an input.
-/
namespace Jones.OrbitSupport
variable {K V : Type*} [Field K] [AddCommGroup V] [Module K V]
variable {m : ℕ} (T : V →ₗ[K] V) (U : Submodule K V)

def packet (m : ℕ) (z : K) (v : ℕ → V) :=
  ∑ j ∈ Finset.range m, (z ^ j) • v j

theorem packet_nonzero (hm : 0 < m) (z : K) (v : ℕ → V) (f : V →ₗ[K] K)
    (kill : ∀ x ∈ U, f x = 0) (one : f (v 0) = 1)
    (off : ∀ i, 0 < i → i < m → f (v i) = 0) : packet m z v ∉ U := by
  intro h
  have hzero := kill _ h
  unfold packet at hzero
  rw [map_sum, Finset.sum_eq_single_of_mem 0 (Finset.mem_range.mpr hm)] at hzero
  · simp [one] at hzero
  · intro i hi ne
    rw [map_smul, off i (Nat.pos_of_ne_zero ne) (Finset.mem_range.mp hi), smul_zero]

theorem packet_mod (z t : K) (inv : t*z = 1) (root : z ^ m = 1)
    (v : ℕ → V) (close : v m = v 0)
    (move : ∀ j, j < m → T (v j) - v (j+1) ∈ U) :
    T (packet m z v) - t • packet m z v ∈ U := by
  have shift : (∑ j ∈ Finset.range m, (z^j) • v (j+1)) = t • packet m z v := by
    let g : ℕ → V := fun j => (z ^ j) • v j
    have h : ∑ j ∈ Finset.range m, g (j+1) = ∑ j ∈ Finset.range m, g j := by
      have e := Finset.sum_range_succ' g m
      rw [Finset.sum_range_succ, show g m = g 0 by simp [g, root, close]] at e
      exact (add_right_cancel e).symm
    change _ = t • ∑ j ∈ Finset.range m, g j
    rw [← h, Finset.smul_sum]
    apply Finset.sum_congr rfl
    intro j _
    dsimp [g]
    rw [smul_smul, pow_succ', ← mul_assoc, inv, one_mul]
  rw [← shift, packet, map_sum, ← Finset.sum_sub_distrib]
  apply U.sum_mem
  intro j hj
  rw [map_smul, ← smul_sub]
  exact U.smul_mem _ (move j (Finset.mem_range.mp hj))


theorem lift [FiniteDimensional K V] (t : K)
    (stable : ∀ x ∈ U, T x ∈ U) {x : V} (hx : x ∉ U)
    (hm : T x - t • x ∈ U) : ∃ y : V, y ≠ 0 ∧ T y = t • y := by
  let D : V →ₗ[K] V := T - t • LinearMap.id
  have inv : ∀ a ∈ U, D a ∈ U := fun a ha => U.sub_mem (stable a ha) (U.smul_mem _ ha)
  by_contra! h
  have inj : Function.Injective D := by
    intro a b hab
    by_contra ne
    apply h (a - b) (sub_ne_zero.mpr ne)
    exact sub_eq_zero.mp (show D (a-b) = 0 by rw [map_sub, hab, sub_self])
  have surj : Function.Surjective (D.restrict inv) := by
    apply LinearMap.injective_iff_surjective.mp
    intro a b e
    exact Subtype.ext (inj (congrArg Subtype.val e))
  obtain ⟨y,hy⟩ := surj ⟨D x, hm⟩
  have eq : (y : V) = x := inj (congrArg Subtype.val hy)
  exact hx (eq ▸ y.property)

variable {ι : Type*} [Fintype ι]

theorem phase (A : (ι → K) →ₗ[K] (ι → K)) (a : ι → ℤ) (w : ι → K)
    (tri : ∀ i x, (∀ j, a i < a j → x j = 0) → A x i = w i * x i)
    {t : K} {y : ι → K} (ne : y ≠ 0) (ev : A y = t • y) :
    ∃ i, w i = t := by
  classical
  have sup : (Finset.univ.filter fun i => y i ≠ 0).Nonempty := by
    by_contra hn
    apply ne
    funext i
    by_contra hi
    exact hn ⟨i, Finset.mem_filter.mpr ⟨Finset.mem_univ _,hi⟩⟩
  obtain ⟨i,hi,maximal⟩ := Finset.exists_max_image _ a sup
  refine ⟨i, mul_right_cancel₀ (Finset.mem_filter.mp hi).2 ?_⟩
  have eq := tri i y (by
    intro j lt
    by_contra hj
    exact lt.not_ge (maximal j (Finset.mem_filter.mpr ⟨Finset.mem_univ _,hj⟩)))
  rw [ev] at eq
  exact eq.symm

theorem footprint (A : (ι → K) →ₗ[K] (ι → K)) (a : ι → ℤ) (w : ι → K)
    (tri : ∀ i x, (∀ j, a i < a j → x j = 0) → A x i = w i * x i)
    (W : Submodule K (ι → K)) (stable : ∀ x ∈ W, A x ∈ W)
    (hm : 0 < m) (v : ℕ → ι → K) (close : v m = v 0)
    (move : ∀ j, j < m → A (v j) - v (j+1) ∈ W)
    (f : (ι → K) →ₗ[K] K) (kill : ∀ x ∈ W, f x = 0)
    (one : f (v 0) = 1) (off : ∀ i, 0 < i → i < m → f (v i) = 0)
    (z t : K) (inv : t*z = 1) (root : z ^ m = 1) : ∃ i, w i = t := by
  have ne := packet_nonzero W hm z v f kill one off
  obtain ⟨y,ny,ev⟩ := lift A W t stable ne (packet_mod A W z t inv root v close move)
  exact phase A a w tri ny ev

#print axioms packet_nonzero
#print axioms packet_mod
#print axioms lift
#print axioms phase
#print axioms footprint
end Jones.OrbitSupport
