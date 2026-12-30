import Mathlib.Algebra.CharP.Defs
import Mathlib.Algebra.Group.Torsion
import Mathlib.Data.Finset.Max
import Mathlib.LinearAlgebra.LinearIndependent.Defs

/-!
# Lifting distinct leading coordinates to integer independence

The coordinate test uses only the pivot rows, so it also applies to finite
truncations of a logarithmic derivative. Saturation is required only on
the lattice of integer relations.
-/

namespace Jones.LogPivots

variable {ι α F : Type*} [Fintype ι] [LinearOrder α] [CommRing F] [IsDomain F]

/-- Look at the earliest pivot with nonzero coefficient. -/
theorem pivot_zero (f : ι → α → F) (ord : ι → α)
    (distinct : Function.Injective ord) (leading : ∀ i, f i (ord i) ≠ 0)
    (early : ∀ i j, ord i < ord j → f j (ord i) = 0)
    (a : ι → F) (rel : ∀ j, ∑ i, a i * f i (ord j) = 0) : ∀ i, a i = 0 := by
  classical
  intro k
  by_contra hk
  let s := Finset.univ.filter fun i => a i ≠ 0
  have mem (i : ι) : i ∈ s ↔ a i ≠ 0 := by simp [s]
  obtain ⟨j, hj, hjmin⟩ := s.exists_min_image ord ⟨k, (mem k).mpr hk⟩
  have h := rel j
  rw [Finset.sum_eq_single_of_mem j (Finset.mem_univ j)] at h
  · exact (mul_ne_zero ((mem j).mp hj) (leading j)) h
  · intro i _ hij
    by_cases ha : a i = 0
    · rw [ha, zero_mul]
    have lt := lt_of_le_of_ne (hjmin i ((mem i).mpr ha)) (fun he => hij (distinct he.symm))
    rw [early j i lt, mul_zero]

variable {M : Type*} [AddCommGroup M] {p : ℕ} [CharP F p]

/-- The coordinate equations need only hold on the relation lattice. -/
theorem independent (g : ι → M) (f : ι → α → F) (ord : ι → α)
    (hp : p.Prime)
    (distinct : Function.Injective ord) (leading : ∀ i, f i (ord i) ≠ 0)
    (early : ∀ i j, ord i < ord j → f j (ord i) = 0)
    (sat : ∀ a : ι → ℤ, ∑ i, ((p : ℤ) * a i) • g i = 0 → ∑ i, a i • g i = 0)
    (reduce : ∀ a : ι → ℤ, ∑ i, a i • g i = 0 →
      ∀ j, ∑ i, (a i : F) * f i (ord j) = 0) : LinearIndependent ℤ g := by
  have powers (n : ℕ) : ∀ a : ι → ℤ, ∑ i, a i • g i = 0 →
      ∀ i, (p : ℤ) ^ n ∣ a i := by
    induction n with
    | zero => simp
    | succ n ih =>
      intro a ha i
      have modp := pivot_zero f ord distinct leading early (fun i => (a i : F)) (reduce a ha)
      have hd (j : ι) : (p : ℤ) ∣ a j :=
        (CharP.intCast_eq_zero_iff F p (a j)).mp (modp j)
      choose b hb using hd
      have hbrel := sat b (by simp_rw [← hb]; exact ha)
      obtain ⟨z, hz⟩ := ih b hbrel i
      exact ⟨z, by rw [hb i, hz, pow_succ', mul_assoc]⟩
  apply Fintype.linearIndependent_iff.mpr
  intro a ha i
  by_contra hi
  obtain ⟨z, hz⟩ := powers (a i).natAbs a ha i
  have hd : p ^ (a i).natAbs ∣ (a i).natAbs :=
    ⟨z.natAbs, by simpa [Int.natAbs_mul, Int.natAbs_pow] using congrArg Int.natAbs hz⟩
  exact (Nat.lt_pow_self hp.one_lt).not_ge (Nat.le_of_dvd (Int.natAbs_pos.mpr hi) hd)

/-- An additive coordinate map on a torsion-free group supplies both hypotheses. -/
theorem of_hom [IsAddTorsionFree M] (g : ι → M) (f : M →+ (α → F)) (ord : ι → α)
    (hp : p.Prime)
    (distinct : Function.Injective ord) (leading : ∀ i, f (g i) (ord i) ≠ 0)
    (early : ∀ i j, ord i < ord j → f (g j) (ord i) = 0) : LinearIndependent ℤ g := by
  refine independent g (fun i => f (g i)) ord hp distinct leading early ?_ ?_
  · intro a ha
    have hpz : (p : ℤ) ≠ 0 := Int.natCast_ne_zero.mpr hp.ne_zero
    apply (IsAddTorsionFree.zsmul_eq_zero_iff_right hpz).mp
    simpa only [Finset.smul_sum, mul_smul] using ha
  · intro a ha j
    have h := congrFun (congrArg f ha) (ord j)
    simp only [map_sum, map_zsmul, map_zero, Finset.sum_apply, Pi.smul_apply,
      Pi.zero_apply] at h
    simpa only [zsmul_eq_mul] using h

#print axioms pivot_zero
#print axioms independent
#print axioms of_hom

end Jones.LogPivots
