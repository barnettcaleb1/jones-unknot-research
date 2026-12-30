import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

/-!
# Consecutive valuation pivots

Only values on nonzero vectors matter. The valuation is assumed to keep
the smaller of two distinct values under addition. Scalar multiplication
by a nonzero scalar changes the valuation by a multiple of the period.
No completeness assumption is needed.
-/

namespace Jones.PrimeBasis

variable {V ι : Type*} [AddCommGroup V]

def StrictMin (ν : V → ℤ) : Prop :=
  ∀ x y, x ≠ 0 → y ≠ 0 → ν x < ν y → x + y ≠ 0 ∧ ν (x + y) = ν x

/-- A finite sum with distinct valuations on its nonzero terms vanishes
only when all terms vanish. In the other case its valuation is attained. -/
theorem distinct_sum {ν : V → ℤ} (hν : StrictMin ν) (f : ι → V)
    (hd : ∀ i j, f i ≠ 0 → f j ≠ 0 → ν (f i) = ν (f j) → i = j)
    (t : Finset ι) :
    (∀ i ∈ t, f i = 0) ∨
    (∑ i ∈ t, f i) ≠ 0 ∧ ∃ i ∈ t, f i ≠ 0 ∧ ν (∑ j ∈ t, f j) = ν (f i) := by
  classical
  induction t using Finset.induction_on with
  | empty => simp
  | @insert k t hk ih =>
    rw [Finset.sum_insert hk]
    rcases ih with h | ⟨hne, i, hi, hi0, hval⟩
    · rw [Finset.sum_eq_zero h, add_zero]
      by_cases hk0 : f k = 0
      · left
        intro i hi
        rcases Finset.mem_insert.mp hi with rfl | hit
        · exact hk0
        · exact h i hit
      · exact Or.inr ⟨hk0, k, Finset.mem_insert_self _ _, hk0, rfl⟩
    · right
      have hi' : i ∈ insert k t := Finset.mem_insert_of_mem hi
      by_cases hk0 : f k = 0
      · rw [hk0, zero_add]
        exact ⟨hne, i, hi', hi0, hval⟩
      rcases lt_trichotomy (ν (f k)) (ν (∑ j ∈ t, f j)) with hlt | heq | hgt
      · obtain ⟨h1, h2⟩ := hν _ _ hk0 hne hlt
        exact ⟨h1, k, Finset.mem_insert_self _ _, hk0, h2⟩
      · exact (hk ((hd k i hk0 hi0 (heq.trans hval)).symm ▸ hi)).elim
      · rw [add_comm]
        obtain ⟨h1, h2⟩ := hν _ _ hne hk0 hgt
        exact ⟨h1, i, hi', hi0, h2.trans hval⟩

variable {K : Type*} [Field K] [Module K V]

def ScalarPeriod (K : Type*) [Field K] [Module K V] (ν : V → ℤ) (d : ℤ) : Prop :=
  ∀ (a : K) (x : V), a ≠ 0 → x ≠ 0 → d ∣ ν (a • x) - ν x

/-- Distinct valuation classes suffice for independence over the scalar field. -/
theorem independent [Fintype ι] {ν : V → ℤ} {d : ℤ} (hν : StrictMin ν)
    (hK : ScalarPeriod K ν d) (x : ι → V) (hx : ∀ i, x i ≠ 0)
    (hd : ∀ i j, d ∣ ν (x i) - ν (x j) → i = j) :
    LinearIndependent K x := by
  apply Fintype.linearIndependent_iff.mpr
  intro g hg
  have hdist : ∀ i j, g i • x i ≠ 0 → g j • x j ≠ 0 →
      ν (g i • x i) = ν (g j • x j) → i = j := by
    intro i j hi hj heq
    have h1 := hK (g i) (x i) (fun h => hi (by rw [h, zero_smul])) (hx i)
    have h2 := hK (g j) (x j) (fun h => hj (by rw [h, zero_smul])) (hx j)
    apply hd
    have hsub := dvd_sub h2 h1
    rwa [show ν (x i) - ν (x j) =
      (ν (g j • x j) - ν (x j)) - (ν (g i • x i) - ν (x i)) by omega]
  rcases distinct_sum hν (fun i => g i • x i) hdist Finset.univ with hall | h
  · intro i
    exact (smul_eq_zero.mp (hall i (Finset.mem_univ i))).resolve_right (hx i)
  · exact (h.1 hg).elim

variable {r : ℕ}

/-- The first index is j - 1, the second distinguishes the two pivots at j. -/
def pivot (s : ℤ) (i : Fin r × Fin 2) : ℤ :=
  s + 2 * ((i.1.val : ℤ) + 1) + i.2.val

theorem pivot_range (r : ℕ) (s z : ℤ) :
    (∃ i : Fin r × Fin 2, pivot s i = z) ↔ s + 2 ≤ z ∧ z ≤ s + 2 * r + 1 := by
  constructor
  · rintro ⟨i, rfl⟩
    unfold pivot
    omega
  · rintro ⟨h1,h2⟩
    refine ⟨(⟨(z-s-2).toNat / 2, by omega⟩, ⟨(z-s-2).toNat % 2, by omega⟩), ?_⟩
    dsimp [pivot]
    omega

theorem pivot_distinct (s : ℤ) (i j : Fin r × Fin 2)
    (h : (2 * r : ℤ) ∣ pivot s i - pivot s j) : i = j := by
  have hi := (pivot_range r s _).mp ⟨i, rfl⟩
  have hj := (pivot_range r s _).mp ⟨j, rfl⟩
  have he := Int.eq_zero_of_dvd_of_natAbs_lt_natAbs h (by omega)
  unfold pivot at he
  exact Prod.ext (Fin.ext (by omega)) (Fin.ext (by omega))

theorem paired_independent {ν : V → ℤ} (hν : StrictMin ν)
    (hK : ScalarPeriod K ν (2 * r)) (s : ℤ)
    (x : Fin r × Fin 2 → V) (hx : ∀ i, x i ≠ 0) (hv : ∀ i, ν (x i) = pivot s i) :
    LinearIndependent K x := by
  apply independent hν hK x hx
  intro i j h
  rw [hv, hv] at h
  exact pivot_distinct s i j h

/-- For odd p the two pivots for each j from 1 to (p - 1)/2
give a full basis in dimension p - 1. -/
theorem prime_basis [FiniteDimensional K V] {p : ℕ} (hp : Odd p)
    (hdim : Module.finrank K V = p - 1) {ν : V → ℤ} (hν : StrictMin ν)
    (hK : ScalarPeriod K ν (↑(p-1 : ℕ))) (s : ℤ)
    (x : Fin ((p-1)/2) × Fin 2 → V) (hx : ∀ i, x i ≠ 0)
    (hv : ∀ i, ν (x i) = pivot s i) :
    LinearIndependent K x ∧ Submodule.span K (Set.range x) = ⊤ := by
  obtain ⟨k,hk⟩ := hp
  rw [show (↑(p-1 : ℕ) : ℤ) = 2 * (↑((p-1)/2 : ℕ) : ℤ) by omega] at hK
  have hind := paired_independent hν hK s x hx hv
  refine ⟨hind, hind.span_eq_top_of_card_eq_finrank' ?_⟩
  rw [Fintype.card_prod, Fintype.card_fin, Fintype.card_fin, hdim]
  omega

#print axioms distinct_sum
#print axioms independent
#print axioms pivot_range
#print axioms pivot_distinct
#print axioms paired_independent
#print axioms prime_basis

end Jones.PrimeBasis
