import Mathlib.Data.Finset.Prod
import Mathlib.Algebra.Order.BigOperators.Group.Finset

/-!
# Spacing from bounds on pairwise overlaps

Remove the smaller endpoint of each pair at distance between 1 and H.
The intervals of length H + 1 starting at the remaining indices are disjoint.
Their union lies in the first N + H positions. All bounds use natural numbers.
-/

namespace Jones.PowerDensity

open Finset

variable {S : Finset ℕ} {N H M : ℕ}

def overlap (S : Finset ℕ) (h : ℕ) : Finset ℕ :=
  S.filter fun x => x + h ∈ S

theorem separated_card (hS : S ⊆ range N)
    (hsep : ∀ x ∈ S, ∀ y ∈ S, x < y → x + H < y) :
    S.card ≤ (N + H) / (H + 1) := by
  rw [Nat.le_div_iff_mul_le (by omega)]
  have h : (S ×ˢ range (H+1)).card ≤ (range (N+H)).card := by
    apply card_le_card_of_injOn (fun xy => xy.1 + xy.2)
    · rintro ⟨x, i⟩ hxi
      obtain ⟨hx, hi⟩ := mem_product.mp hxi
      have hxN := mem_range.mp (hS hx)
      have := mem_range.mp hi
      apply mem_range.mpr
      change x+i < N+H
      omega
    · rintro ⟨x, i⟩ hxi ⟨y, j⟩ hyj he
      obtain ⟨hx, hi⟩ := mem_product.mp hxi
      obtain ⟨hy, hj⟩ := mem_product.mp hyj
      have hi' := mem_range.mp hi
      have hj' := mem_range.mp hj
      change x + i = y + j at he
      have hxy : x = y := by
        rcases lt_trichotomy x y with h | h | h
        · have := hsep x hx y hy h
          omega
        · exact h
        · have := hsep y hy x hx h
          omega
      exact Prod.ext hxy (show i = j by omega)
  simpa only [card_product, card_range] using h

/-- A bound using the sum of the overlap sizes for shifts 1 through H. -/
theorem card_le_spacing_add_sum (hS : S ⊆ range N) (H : ℕ) :
    S.card ≤ (N + H) / (H + 1) + ∑ k ∈ range H, (overlap S (k+1)).card := by
  let B := (range H).biUnion fun k => overlap S (k+1)
  refine (card_le_card_sdiff_add_card (s := S) (t := B)).trans (Nat.add_le_add ?_ card_biUnion_le)
  apply separated_card (sdiff_subset.trans hS)
  intro x hx y hy hxy
  obtain ⟨hxS, hxB⟩ := mem_sdiff.mp hx
  have hyS := (mem_sdiff.mp hy).1
  by_contra! h
  apply hxB
  refine mem_biUnion.mpr ⟨y-x-1, mem_range.mpr (by omega), ?_⟩
  apply mem_filter.mpr
  exact ⟨hxS, by rwa [show x + (y-x-1+1) = y by omega]⟩

/-- The bound also applies when S is empty or H is zero. -/
theorem card_le_spacing_add_mul (hS : S ⊆ range N)
    (hM : ∀ h : ℕ, 1 ≤ h → h ≤ H → (overlap S h).card ≤ M) :
    S.card ≤ (N + H) / (H + 1) + H * M := by
  refine (card_le_spacing_add_sum hS H).trans (Nat.add_le_add_left ?_ _)
  simpa only [card_range, Nat.nsmul_eq_mul] using
    sum_le_card_nsmul (range H) (fun k => (overlap S (k+1)).card) M
      (fun k hk => hM (k+1) (Nat.succ_pos k) (mem_range.mp hk))

#print axioms separated_card
#print axioms card_le_spacing_add_sum
#print axioms card_le_spacing_add_mul

end Jones.PowerDensity
