import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Analysis.MeanInequalities
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
# Finite mean masses and signed diagonal energy

The arithmetic and knot inputs remain explicit: nonnegative masses, a
nonzero distinguished frequency, the lower bound on its mean mass, and
zero mass detecting zero frequency. The finite AM-GM step is proved
below; algebraic integrality, field norms and the knot interpretation
are not modeled here. The ordered-field results cover both Q and R.
-/
namespace Jones.Energy
open Finset

variable {ι R V : Type*} [DecidableEq ι]
  [Field R] [LinearOrder R] [IsStrictOrderedRing R]

/-- Only the distinguished row needs a lower bound of one. -/
theorem mass_collapse (S : Finset ι) (mass : ι → R) (base : ι)
    (hbase : base ∈ S) (hnonneg : ∀ i ∈ S, 0 ≤ mass i)
    (hone : 1 ≤ mass base) (htotal : ∑ i ∈ S, mass i = 1) :
    mass base = 1 ∧ ∀ i ∈ S, i ≠ base → mass i = 0 := by
  have hrest : 0 ≤ ∑ i ∈ S.erase base, mass i :=
    sum_nonneg fun i hi => hnonneg i (mem_of_mem_erase hi)
  have hsplit : mass base + (∑ i ∈ S.erase base, mass i) = 1 := by
    rw [add_sum_erase _ _ hbase]
    exact htotal
  have hb : mass base = 1 := by linarith
  have hz : (∑ i ∈ S.erase base, mass i) = 0 := by linarith
  refine ⟨hb, ?_⟩
  intro i hi hne
  have hei : i ∈ S.erase base := mem_erase.mpr ⟨hne, hi⟩
  exact (sum_eq_zero_iff_of_nonneg
    (fun j hj => hnonneg j (mem_of_mem_erase hj))).mp hz i hei

variable [Zero V]

/-- Unit total mean mass and a nonzero distinguished frequency force
all remaining frequencies to vanish. -/
theorem frequency_collapse (S : Finset ι) (mass : ι → R) (frequency : ι → V)
    (base : ι) (hbase : base ∈ S)
    (hnonneg : ∀ i ∈ S, 0 ≤ mass i)
    (hzero : ∀ i ∈ S, mass i = 0 ↔ frequency i = 0)
    (hgap : ∀ i ∈ S, frequency i ≠ 0 → 1 ≤ mass i)
    (hnonzero : frequency base ≠ 0)
    (htotal : ∑ i ∈ S, mass i = 1) :
    mass base = 1 ∧ ∀ i ∈ S, i ≠ base → frequency i = 0 := by
  obtain ⟨hb, hz⟩ :=
    mass_collapse S mass base hbase hnonneg (hgap base hbase hnonzero) htotal
  exact ⟨hb, fun i hi hne => (hzero i hi).mp (hz i hi hne)⟩

omit [DecidableEq ι] in
/-- Product at least one forces arithmetic mean at least one.
In the application the entries are conjugate squared absolute values. -/
theorem mean_ge_one_of_product (S : Finset ι) (x : ι → ℝ)
    (hne : S.Nonempty) (hx : ∀ i ∈ S, 0 ≤ x i)
    (hprod : 1 ≤ ∏ i ∈ S, x i) :
    1 ≤ (∑ i ∈ S, x i) / (S.card : ℝ) := by
  have hc : 0 < (S.card : ℝ) := by exact_mod_cast hne.card_pos
  have hm := Real.geom_mean_le_arith_mean S (fun _ => 1) x
    (by intros; norm_num) (by simpa using hc) hx
  simp only [Real.rpow_one, one_mul, Finset.sum_const,
    nsmul_eq_mul, mul_one] at hm
  have hroot : (1 : ℝ) ≤ (∏ i ∈ S, x i) ^ ((S.card : ℝ)⁻¹) :=
    Real.one_le_rpow hprod (inv_nonneg.mpr hc.le)
  exact hroot.trans hm

omit [DecidableEq ι] in
/-- A finite sum of squares is positive exactly when an entry is nonzero. -/
theorem squares_pos_iff (S : Finset ι) (u : ι → R) :
    0 < ∑ i ∈ S, u i ^ 2 ↔ ∃ i ∈ S, u i ≠ 0 := by
  constructor
  · intro hpos
    by_contra! hz
    have hsum : (∑ i ∈ S, u i ^ 2) = 0 := by
      apply sum_eq_zero
      intro i hi
      simp [hz i hi]
    rw [hsum] at hpos
    exact (lt_irrefl (0 : R)) hpos
  · rintro ⟨i, hi, hne⟩
    exact lt_of_lt_of_le (sq_pos_of_ne_zero hne)
      (single_le_sum (fun j _ => sq_nonneg (u j)) hi)

def diagonal (d : ℕ) (S : Finset ι) (u : ι → R) : R :=
  (-1 : R) ^ d * ∑ i ∈ S, u i ^ 2

omit [DecidableEq ι] [LinearOrder R] [IsStrictOrderedRing R] in
/-- Correcting the prescribed sign recovers the unsigned square sum. -/
theorem sign_square (d : ℕ) (S : Finset ι) (u : ι → R) :
    (-1 : R) ^ d * diagonal d S u = ∑ i ∈ S, u i ^ 2 := by
  have hs : (-1 : R) ^ d * (-1 : R) ^ d = 1 := by
    rw [← mul_pow]
    simp
  unfold diagonal
  rw [← mul_assoc, hs, one_mul]

omit [DecidableEq ι] in
theorem signed_diagonal_positive (d : ℕ) (S : Finset ι) (u : ι → R)
    (hne : ∃ i ∈ S, u i ≠ 0) :
    0 < (-1 : R) ^ d * diagonal d S u := by
  rw [sign_square]
  exact (squares_pos_iff S u).mpr hne

omit [DecidableEq ι] in
theorem signed_diagonal_ne_zero (d : ℕ) (S : Finset ι) (u : ι → R)
    (hne : ∃ i ∈ S, u i ≠ 0) :
    diagonal d S u ≠ 0 := by
  intro hz
  have hp := signed_diagonal_positive d S u hne
  rw [hz, mul_zero] at hp
  exact (lt_irrefl (0 : R)) hp

#print axioms mass_collapse
#print axioms frequency_collapse
#print axioms mean_ge_one_of_product
#print axioms squares_pos_iff
#print axioms sign_square
#print axioms signed_diagonal_positive
#print axioms signed_diagonal_ne_zero
end Jones.Energy
