import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Algebra.Polynomial.BigOperators
import Mathlib.Data.Rat.Cast.Order

/-!
# The first order invisible at a prescribed set of colors

The nodes are squared dimensions. They can be any distinct rationals.
Include 1 in S to count the free constraint from the normalized color.
The degree rule is required only when every earlier layer is zero at
every color. Deriving this rule from knot theory and realizing a chosen
polynomial by a knot are separate inputs.
-/
namespace Jones.FirstOrder
open Polynomial

variable {S : Finset ℚ} {P : ℚ[X]} {d N : ℕ}

theorem zero_layer (hd : 1 ≤ d) (bound : d ≤ 2 * S.card)
    (deg : P.natDegree ≤ (d - 1) / 2) (van : ∀ x ∈ S, P.eval x = 0) : P = 0 :=
  eq_zero_of_natDegree_lt_card_of_eval_eq_zero' P S van (by omega)

noncomputable def nodal (S : Finset ℚ) : ℚ[X] := ∏ x ∈ S, (X - C x)

theorem nodal_degree (S : Finset ℚ) : (nodal S).natDegree = S.card :=
  natDegree_finsetProd_X_sub_C_eq_card S id

theorem nodal_zero (S : Finset ℚ) (x : ℚ) : (nodal S).eval x = 0 ↔ x ∈ S := by
  simp [nodal, eval_prod, Finset.prod_eq_zero_iff, sub_eq_zero]

/-- At the first permissible order the whole kernel is one line. -/
theorem kernel_line (deg : P.natDegree ≤ S.card) (van : ∀ x ∈ S, P.eval x = 0) :
    ∃ a : ℚ, P = C a * nodal S := by
  refine ⟨P.leadingCoeff, ?_⟩
  by_cases hp : P = 0
  · simp [hp]
  have heq : P.natDegree = S.card := deg.eq_or_lt.resolve_right
    (fun h => hp (eq_zero_of_natDegree_lt_card_of_eval_eq_zero' P S van h))
  have hmonic : (nodal S).Monic := monic_prod_X_sub_C id S
  have hlead := leadingCoeff_ne_zero.mpr hp
  have hb : P.degree = (C P.leadingCoeff * nodal S).degree := by
    rw [degree_eq_natDegree hp, degree_eq_natDegree
      (mul_ne_zero (C_ne_zero.mpr hlead) hmonic.ne_zero),
      natDegree_C_mul_of_isUnit (isUnit_iff_ne_zero.mpr hlead), nodal_degree, heq]
  have hl := degree_sub_lt_left hb hp (by rw [leadingCoeff_mul, leadingCoeff_C, hmonic, mul_one])
  apply sub_eq_zero.mp
  by_contra hne
  apply hne
  refine eq_zero_of_natDegree_lt_card_of_eval_eq_zero' _ S ?_
    ((natDegree_lt_natDegree hne hl).trans_eq heq)
  intro x hx
  rw [eval_sub, van x hx, eval_mul, (nodal_zero S x).mpr hx, mul_zero, sub_zero]

/-- The extremal polynomial still has precisely these roots after
multiplication by the factor coming from a power of two. -/
theorem sharp (h1 : 1 ∈ S) (k : ℕ) :
    let Q := C ((2 : ℚ) ^ k) * nodal S
    Q.natDegree = (2 * S.card + 1 - 1) / 2 ∧
    Q.eval 1 = 0 ∧ ∀ x : ℚ, Q.eval x = 0 ↔ x ∈ S := by
  have hn : (2 : ℚ) ^ k ≠ 0 := pow_ne_zero _ two_ne_zero
  dsimp only
  refine ⟨?_, ?_, ?_⟩
  · rw [natDegree_C_mul_of_isUnit (isUnit_iff_ne_zero.mpr hn), nodal_degree]
    omega
  · rw [eval_mul, (nodal_zero S 1).mpr h1, mul_zero]
  · intro x
    rw [eval_mul, eval_C, mul_eq_zero, nodal_zero, or_iff_right hn]

variable {ι : Type*} {q : ι → ℚ} {u : ℕ → ι → ℚ}

/-- Write u d i for the difference coefficient at order d in color i,
with q i its squared dimension. Equal constant terms are understood. -/
def FirstLayer (q : ι → ℚ) (u : ℕ → ι → ℚ) (N : ℕ) : Prop :=
  ∀ d, 1 ≤ d → d ≤ N → (∀ e, 1 ≤ e → e < d → ∀ i, u e i = 0) →
    ∃ P : ℚ[X], P.natDegree ≤ (d - 1) / 2 ∧ ∀ i, u d i = P.eval (q i)

/-- The measured values are zero through N. Include the automatic
dimension-one row when forming S. -/
def Measured (q : ι → ℚ) (u : ℕ → ι → ℚ) (S : Finset ℚ) (N : ℕ) : Prop :=
  ∀ x ∈ S, ∃ i, q i = x ∧ ∀ d, 1 ≤ d → d ≤ N → u d i = 0

theorem propagate (rule : FirstLayer q u N) (tested : Measured q u S N)
    (d : ℕ) (hd : 1 ≤ d) (hN : d ≤ N) (bound : d ≤ 2 * S.card) :
    ∀ i, u d i = 0 := by
  induction d using Nat.strong_induction_on with
  | h d ih =>
    obtain ⟨P, deg, ev⟩ := rule d hd hN
      (fun e he lt => ih e lt he (by omega) (by omega))
    have zero : P = 0 := by
      apply zero_layer hd bound deg
      intro x hx
      obtain ⟨i, rfl, hi⟩ := tested x hx
      exact (ev i).symm.trans (hi d hd hN)
    intro i
    rw [ev i, zero, eval_zero]

/-- If a difference occurs at the boundary, it occurs at every untested
node, and its values are determined up to one common scalar. -/
theorem boundary (rule : FirstLayer q u N) (tested : Measured q u S N)
    (step : d = 2 * S.card + 1) (hN : d ≤ N) (nz : ∃ i, u d i ≠ 0) :
    ∃ a : ℚ, a ≠ 0 ∧ (∀ i, u d i = a * (nodal S).eval (q i)) ∧
      ∀ i, u d i = 0 ↔ q i ∈ S := by
  obtain ⟨P, deg, ev⟩ := rule d (by omega) hN
    (fun e he lt => propagate rule tested e he (by omega) (by omega))
  obtain ⟨a, eq⟩ := kernel_line (S := S) (P := P) (by omega) (by
    intro x hx
    obtain ⟨i, rfl, hi⟩ := tested x hx
    exact (ev i).symm.trans (hi d (by omega) hN))
  have scaled (i : ι) : u d i = a * (nodal S).eval (q i) := by
    rw [ev i, eq, eval_mul, eval_C]
  have ha : a ≠ 0 := by
    obtain ⟨i, hi⟩ := nz
    exact fun h => hi (by rw [scaled, h, zero_mul])
  refine ⟨a, ha, scaled, fun i => ?_⟩
  rw [scaled, mul_eq_zero, nodal_zero, or_iff_right ha]

/-- A formal example for every precision and every power of two.
No claim of geometric realization is used in this assertion. -/
theorem sharp_profile (h1 : 1 ∈ S) (k N : ℕ) (q : ι → ℚ)
    (cover : ∀ x ∈ S, ∃ i, q i = x) :
    ∃ u : ℕ → ι → ℚ, FirstLayer q u N ∧ Measured q u S N ∧
      (∀ d, d ≠ 2 * S.card + 1 → ∀ i, u d i = 0) ∧
      (∀ i, u (2 * S.card + 1) i = 2 ^ k * (nodal S).eval (q i)) ∧
      ∀ i, u (2 * S.card + 1) i = 0 ↔ q i ∈ S := by
  let Q := C ((2 : ℚ) ^ k) * nodal S
  obtain ⟨deg, _, roots⟩ := sharp h1 k
  refine ⟨fun d i => if d = 2 * S.card + 1 then Q.eval (q i) else 0,
    ?_, ?_, ?_, ?_, ?_⟩
  · intro d _ _ _
    by_cases e : d = 2 * S.card + 1
    · subst d
      exact ⟨Q, deg.le, by simp⟩
    · exact ⟨0, by simp, by simp [e]⟩
  · intro x hx
    obtain ⟨i, rfl⟩ := cover x hx
    have h : Q.eval (q i) = 0 := (roots _).mpr hx
    exact ⟨i, rfl, by simp [h]⟩
  · intro d e i
    simp [e]
  · simp [Q, eval_mul]
  · simpa only [ite_true] using (fun i => roots (q i))

#print axioms zero_layer
#print axioms kernel_line
#print axioms sharp
#print axioms propagate
#print axioms boundary
#print axioms sharp_profile
end Jones.FirstOrder
