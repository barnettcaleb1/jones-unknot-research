import Mathlib.RingTheory.Derivation.Basic
import Mathlib.LinearAlgebra.LinearIndependent.Basic
import Mathlib.LinearAlgebra.Matrix.Nonsingular
import Mathlib.Tactic.NormNum

/-!
# Differential-field rank from the first derivative rows

The main induction uses only additivity, the product rule, and
independence for coefficients killed by the derivation. The final
theorems use an actual derivation over a field containing every constant.
No analytic ODE uniqueness or geometric input is assumed.
-/
namespace Jones.TransportRank

open Finset

variable {ι L : Type*} [DecidableEq ι] [Field L]

def dit (d : L →+ L) : ℕ → L → L
  | 0, x => x
  | n + 1, x => d (dit d n x)

@[simp] theorem dit_zero (d : L →+ L) (x : L) : dit d 0 x = x := rfl
@[simp] theorem dit_succ (d : L →+ L) (n : ℕ) (x : L) :
    dit d (n + 1) x = d (dit d n x) := rfl

def ConstantIndependent (d : L →+ L) (S : Finset ι) (ψ : ι → L) : Prop :=
  ∀ c : ι → L, (∀ i ∈ S, d (c i) = 0) →
    (∑ i ∈ S, c i * ψ i) = 0 → ∀ i ∈ S, c i = 0

theorem constantIndependent_mono (d : L →+ L) (S T : Finset ι) (ψ : ι → L)
    (hST : T ⊆ S) (hψ : ConstantIndependent d S ψ) :
    ConstantIndependent d T ψ := by
  intro c hc hsum
  let c' : ι → L := fun i => if i ∈ T then c i else 0
  have hc' : ∀ i ∈ S, d (c' i) = 0 := by
    intro i _
    by_cases hi : i ∈ T
    · simpa [c', hi] using hc i hi
    · simp [c', hi]
  have hsum' : (∑ i ∈ S, c' i * ψ i) = 0 := by
    calc
      _ = ∑ i ∈ S, if i ∈ T then c i * ψ i else 0 := by
        apply sum_congr rfl
        intro i _
        by_cases hi : i ∈ T <;> simp [c', hi]
      _ = ∑ i ∈ T, c i * ψ i := by
        rw [sum_ite_mem, inter_eq_right.mpr hST]
      _ = 0 := hsum
  have hz := hψ c' hc' hsum'
  intro i hi
  simpa [c', hi] using hz i (hST hi)

omit [DecidableEq ι] in
/-- The product rule forces a derivation to kill one. -/
theorem deriv_one (d : L →+ L)
    (hprod : ∀ a b, d (a * b) = d a * b + a * d b) : d 1 = 0 := by
  have h := hprod 1 1
  simp only [one_mul, mul_one] at h
  have h' : d 1 + 0 = d 1 + d 1 := by simpa only [add_zero] using h
  exact (add_left_cancel h').symm

/-- A finite family independent over the constants has no nonzero
dependence among its first `card S` derivative rows. -/
theorem derivative_rows (d : L →+ L)
    (hprod : ∀ a b, d (a * b) = d a * b + a * d b)
    (S : Finset ι) (ψ : ι → L) :
    ConstantIndependent d S ψ → ∀ c : ι → L,
      (∀ r < S.card, (∑ i ∈ S, c i * dit d r (ψ i)) = 0) →
      ∀ i ∈ S, c i = 0 := by
  induction S using Finset.induction_on with
  | empty =>
      intro _ _ _ i hi
      exact (notMem_empty i hi).elim
  | @insert j S hj ih =>
      intro hψ c hrows
      have hψS := constantIndependent_mono d (insert j S) S ψ
        (subset_insert j S) hψ
      by_cases hcj : c j = 0
      · have hrowsS : ∀ r < S.card, (∑ i ∈ S, c i * dit d r (ψ i)) = 0 := by
          intro r hr
          have h := hrows r (by rw [card_insert_of_notMem hj]; omega)
          simpa only [sum_insert hj, hcj, zero_mul, zero_add] using h
        have hz := ih hψS c hrowsS
        intro i hi
        obtain rfl | hi := mem_insert.mp hi
        · exact hcj
        · exact hz i hi
      · let b : ι → L := fun i => (c j)⁻¹ * c i
        have hbj : b j = 1 := inv_mul_cancel₀ hcj
        have hbrows : ∀ r < (insert j S).card,
            (∑ i ∈ insert j S, b i * dit d r (ψ i)) = 0 := by
          intro r hr
          calc
            _ = (c j)⁻¹ * ∑ i ∈ insert j S, c i * dit d r (ψ i) := by
              simp only [b, mul_assoc, mul_sum]
            _ = 0 := by rw [hrows r hr, mul_zero]
        have hdbj : d (b j) = 0 := by rw [hbj, deriv_one d hprod]
        have hdrows : ∀ r < S.card,
            (∑ i ∈ S, d (b i) * dit d r (ψ i)) = 0 := by
          intro r hr
          have hr' : r < (insert j S).card := by
            rw [card_insert_of_notMem hj]; omega
          have hrnext : r + 1 < (insert j S).card := by
            rw [card_insert_of_notMem hj]; omega
          have hd := congrArg d (hbrows r hr')
          simp only [map_sum, hprod, map_zero, sum_add_distrib] at hd
          have hn := hbrows (r + 1) hrnext
          change (∑ i ∈ insert j S, b i * d (dit d r (ψ i))) = 0 at hn
          rw [hn, add_zero, sum_insert hj, hdbj, zero_mul, zero_add] at hd
          exact hd
        have hdb : ∀ i ∈ S, d (b i) = 0 := ih hψS (fun i => d (b i)) hdrows
        have hbconst : ∀ i ∈ insert j S, d (b i) = 0 := by
          intro i hi
          obtain rfl | hi := mem_insert.mp hi
          · exact hdbj
          · exact hdb i hi
        have hbzero : (∑ i ∈ insert j S, b i * ψ i) = 0 :=
          hbrows 0 (by rw [card_insert_of_notMem hj]; omega)
        have hbad := hψ b hbconst hbzero j (mem_insert_self j S)
        rw [hbj] at hbad
        exact (one_ne_zero hbad).elim

section ConstantsField

variable {K : Type*} [Field K] [Algebra K L]

omit [DecidableEq ι] in
/-- The explicit constants hypothesis used below is that every element
killed by `d` comes from the scalar field. A `K`-derivation already kills
the image of `K`. -/
theorem constantIndependent_of_linearIndependent [Fintype ι]
    (d : Derivation K L L)
    (hconstants : ∀ x : L, d x = 0 → ∃ c : K, algebraMap K L c = x)
    (ψ : ι → L) (hψ : LinearIndependent K ψ) :
    ConstantIndependent d.toLinearMap.toAddMonoidHom univ ψ := by
  intro a ha hsum
  choose c hc using fun i => hconstants (a i) (ha i (mem_univ i))
  have hcSum : (∑ i, c i • ψ i) = 0 := by
    simpa only [Algebra.smul_def, hc] using hsum
  have hz := Fintype.linearIndependent_iff.mp hψ c hcSum
  intro i _
  rw [← hc i, hz i, map_zero]

def wronskianMatrix (d : Derivation K L L) (k : ℕ) (ψ : Fin k → L) :
    Matrix (Fin k) (Fin k) L :=
  fun r i => dit d.toLinearMap.toAddMonoidHom r.val (ψ i)

/-- Wronskian columns of a constant-linearly independent family are
linearly independent over the entire differential field. -/
theorem wronskian_columns (d : Derivation K L L)
    (hconstants : ∀ x : L, d x = 0 → ∃ c : K, algebraMap K L c = x)
    (k : ℕ) (ψ : Fin k → L) (hψ : LinearIndependent K ψ) :
    LinearIndependent L (wronskianMatrix d k ψ).col := by
  classical
  apply Fintype.linearIndependent_iff.mpr
  intro c hsum i
  have hc := derivative_rows d.toLinearMap.toAddMonoidHom
    (fun a b => by
      change d (a * b) = d a * b + a * d b
      simpa only [smul_eq_mul, mul_comm, add_comm] using d.leibniz a b)
    univ ψ (constantIndependent_of_linearIndependent d hconstants ψ hψ) c
  apply hc ?_ i (mem_univ i)
  intro r hr
  have hrk : r < k := by simpa only [card_univ, Fintype.card_fin] using hr
  have h := congrFun hsum (⟨r, hrk⟩ : Fin k)
  simpa only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul, Pi.zero_apply,
    Matrix.col, Matrix.transpose_apply, wronskianMatrix] using h

/-- The derivative rows are independent as well. -/
theorem wronskian_rows (d : Derivation K L L)
    (hconstants : ∀ x : L, d x = 0 → ∃ c : K, algebraMap K L c = x)
    (k : ℕ) (ψ : Fin k → L) (hψ : LinearIndependent K ψ) :
    LinearIndependent L (wronskianMatrix d k ψ).row :=
  (Matrix.Nonsingular.of_linearIndependent_col
    (wronskian_columns d hconstants k ψ hψ)).linearIndependent_row

/-- No nonzero operator using only derivatives of orders `0,...,k-1`
can annihilate `k` constant-linearly independent elements. -/
theorem no_lower_order_operator (d : Derivation K L L)
    (hconstants : ∀ x : L, d x = 0 → ∃ c : K, algebraMap K L c = x)
    (k : ℕ) (ψ : Fin k → L) (hψ : LinearIndependent K ψ)
    (a : Fin k → L)
    (hsol : ∀ i, (∑ r, a r * dit d.toLinearMap.toAddMonoidHom r.val (ψ i)) = 0) :
    ∀ r, a r = 0 := by
  apply Fintype.linearIndependent_iff.mp (wronskian_rows d hconstants k ψ hψ) a
  funext i
  simpa only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul, Pi.zero_apply,
    wronskianMatrix, Matrix.row] using hsol i

end ConstantsField

#print axioms derivative_rows
#print axioms constantIndependent_of_linearIndependent
#print axioms wronskian_columns
#print axioms wronskian_rows
#print axioms no_lower_order_operator

end Jones.TransportRank
