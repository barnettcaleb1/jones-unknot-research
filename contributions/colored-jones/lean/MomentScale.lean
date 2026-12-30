import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.BigOperators.Group.Finset.Piecewise
import Mathlib.Algebra.Field.Rat

/-!
# A common scale for Euler moment ratios

An integral relation among active orders must give a multiplicative
relation among the corresponding ratios. The proof uses a supplied
integer combination attaining the common divisor.
-/

namespace Jones.MomentScale
open Finset
variable {G : Type*} [CommGroup G] {S : Set ℕ} {R : ℕ → G} {g : ℕ}

def Respects (R : ℕ → G) (S : Set ℕ) : Prop :=
  ∀ (T : Finset ℕ) (z : ℕ → ℤ), (∀ i ∈ T, i ∈ S) →
    (∑ i ∈ T, z i * (i : ℤ)) = 0 → (∏ i ∈ T, R i ^ z i) = 1


private theorem padded (T U : Finset ℕ) (h : T ⊆ U) (z : ℕ → ℤ) (R : ℕ → G) :
    (∑ i ∈ U, (if i ∈ T then z i else 0) * (i : ℤ)) =
      (∑ i ∈ T, z i * (i : ℤ)) ∧
    (∏ i ∈ U, R i ^ (if i ∈ T then z i else 0)) =
      ∏ i ∈ T, R i ^ z i := by
  constructor
  · simp only [ite_mul, zero_mul, sum_ite_mem, inter_eq_right.mpr h]
  · calc
      _ = ∏ i ∈ U, if i ∈ T then R i ^ z i else 1 := by
        apply prod_congr rfl
        intro i _
        split <;> simp_all
      _ = _ := by rw [prod_ite_mem,inter_eq_right.mpr h]

/-- The two combinations can overlap. Subtract in their union. -/
theorem equal_sums (hR : Respects R S) {T U : Finset ℕ}
    (hT : ∀ i ∈ T, i ∈ S) (hU : ∀ i ∈ U, i ∈ S) (z w : ℕ → ℤ)
    (hs : (∑ i ∈ T, z i * (i : ℤ)) = ∑ i ∈ U, w i * (i : ℤ)) :
    (∏ i ∈ T, R i ^ z i) = ∏ i ∈ U, R i ^ w i := by
  obtain ⟨ht,pt⟩ := padded T (T ∪ U) subset_union_left z R
  obtain ⟨hu,pu⟩ := padded U (T ∪ U) subset_union_right w R
  have hd := hR (T ∪ U) (fun i ↦ (if i ∈ T then z i else 0) -
    (if i ∈ U then w i else 0)) (by
      intro i hi
      exact (mem_union.mp hi).elim (hT i) (hU i)) (by
      simp only [sub_mul,sum_sub_distrib,ht,hu,hs,sub_self])
  simp only [zpow_sub,← div_eq_mul_inv,prod_div_distrib,pt,pu,div_eq_one] at hd
  exact hd

/-- The scale is the product of the ratios with the given Bézout powers. -/
theorem explicit_scale (hR : Respects R S) (hg : ∀ i ∈ S, g ∣ i)
    (T : Finset ℕ) (hT : ∀ i ∈ T, i ∈ S) (c : ℕ → ℤ)
    (hc : (∑ i ∈ T, c i * (i : ℤ)) = (g : ℤ)) (i : ℕ) (hi : i ∈ S) :
    R i = (∏ j ∈ T, R j ^ c j) ^ (i / g) := by
  let n := i / g
  have hs : (∑ j ∈ T, c j * (n : ℤ) * (j : ℤ)) = (i : ℤ) := by
    simp only [mul_right_comm (c _) (n : ℤ)]
    rw [← sum_mul,hc,← Nat.cast_mul,Nat.mul_div_cancel' (hg i hi)]
  have e := equal_sums hR (T := {i}) (by simpa) hT (fun _ ↦ 1)
    (fun j ↦ c j * (n : ℤ)) (by simpa using hs.symm)
  simp only [prod_singleton,zpow_one,zpow_mul,zpow_natCast,prod_pow] at e
  exact e

private theorem scale_product (T : Finset ℕ) (u : G) (z : ℕ → ℤ) :
    (∏ i ∈ T, u ^ z i) = u ^ (∑ i ∈ T, z i) := by
  induction T using Finset.induction_on with
  | empty => simp
  | @insert i T hi ih => rw [prod_insert hi, sum_insert hi, zpow_add, ih]

private theorem divide_sum {T : Finset ℕ} {c : ℕ → ℤ} {r : ℤ} (hg : 0 < g)
    (hd : ∀ i ∈ T, g ∣ i)
    (hc : (∑ i ∈ T, c i * (i : ℤ)) = r * (g : ℤ)) :
    (∑ i ∈ T, c i * ↑(i / g : ℕ)) = r := by
  apply mul_right_cancel₀ (show (g : ℤ) ≠ 0 by omega)
  rw [← hc,sum_mul]
  apply sum_congr rfl
  intro i hi
  rw [mul_assoc,← Nat.cast_mul,Nat.div_mul_cancel (hd i hi)]

/-- The common scale is unique, also for a group with torsion. -/
theorem unique_scale (hR : Respects R S) (hg : 0 < g) (hd : ∀ i ∈ S, g ∣ i)
    (T : Finset ℕ) (hT : ∀ i ∈ T, i ∈ S) (c : ℕ → ℤ)
    (hc : (∑ i ∈ T, c i * (i : ℤ)) = (g : ℤ)) :
    ∃! u : G, ∀ i ∈ S, R i = u ^ (i / g) := by
  refine ⟨∏ j ∈ T, R j ^ c j, explicit_scale hR hd T hT c hc, ?_⟩
  intro u hu
  have he := divide_sum (r := 1) hg (fun i hi ↦ hd i (hT i hi)) (by rwa [one_mul])
  symm
  calc
    _ = ∏ j ∈ T, u ^ (c j * (↑(j / g : ℕ) : ℤ)) := by
      apply prod_congr rfl
      intro j hj
      rw [hu j (hT j hj),mul_comm,zpow_mul,zpow_natCast]
    _ = u := by rw [scale_product,he,zpow_one]

theorem rational_scale {A : ℕ → ℚˣ} (hA : Respects A S)
    (hg : 0 < g) (hd : ∀ i ∈ S, g ∣ i)
    (T : Finset ℕ) (hT : ∀ i ∈ T, i ∈ S) (c : ℕ → ℤ)
    (hc : (∑ i ∈ T, c i * (i : ℤ)) = (g : ℤ)) :
    ∃! u : ℚˣ, ∀ i ∈ S, A i = u ^ (i / g) :=
  unique_scale hA hg hd T hT c hc

#print axioms equal_sums
#print axioms explicit_scale
#print axioms unique_scale
#print axioms rational_scale
end Jones.MomentScale
