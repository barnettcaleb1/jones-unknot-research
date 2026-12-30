import AbsoluteOrigin
import EndpointCuts

/-!
# The discrepancy when two pairings have different parity counts

No common upper bound on the ranks of the two differentials is needed.
The row moment is supplied by the hat profile. The sign of a slot is
the parity of its homological height.
-/
namespace Jones.FreeShift
open Jones.AbsoluteOrigin
variable {ι κ : Type*} [Fintype ι] [Fintype κ] {even : ι → Bool}

/-- The shift is determined by the unshifted moment and the signed
target count. This uses only one pairing. -/
theorem difference (P : Pairing even κ) (h a D : ι → ℤ) (c : ℤ)
    (total : ∑ i, sign (even i) = 1)
    (derivative : ∑ i, sign (even i) * a i = 0)
    (degree : ∀ i, a i - h i = D i + c)
    (free : h (P.slot none) = 0)
    (step : ∀ i, h (P.tgt i) = h (P.src i) + 1) :
    (∑ i, sign (even i) * D i) + c = P.rank false - P.rank true := by
  have H := P.moment h (fun _ => 1) step
  simp only [free, mul_one, P.rank_diff, zero_add] at H
  have eq := Finset.sum_congr (s₁ := Finset.univ) rfl
    (fun i _ => congrArg (sign (even i) * ·) (degree i))
  simp only [mul_sub, mul_add, Finset.sum_sub_distrib, Finset.sum_add_distrib,
    ← Finset.sum_mul, derivative, total, one_mul, H] at eq
  omega

/-- Apply the shift identity to the last adjacent-row case. The
source and covering conditions are consequences of the actual
pairing on the indicated rows, supplied as hypotheses. -/
theorem noTable (P : Pairing even κ) (h a D : ι → ℤ) (c : ℤ)
    (total : ∑ i, sign (even i) = 1)
    (derivative : ∑ i, sign (even i) * a i = 0)
    (degree : ∀ i, a i - h i = D i + c)
    (free : h (P.slot none) = 0)
    (step : ∀ i, h (P.tgt i) = h (P.src i) + 1)
    (five : Fintype.card κ = 5)
    (profile : ∑ i, sign (even i) * D i = -1)
    {w b u k l p q x y : ℤ}
    (hw : w % 2 = 0) (hx : x % 2 = 1) (hy : y % 2 = 1)
    (hxy : x ≤ y) (hkl : k ≤ l) (hpq : p ≤ q)
    (hk : x + 3 ≤ k) (hp : x + 3 ≤ p) (hq : y + 3 ≤ q)
    (hbw : b < w) (hwu : w + 4 ≤ u)
    (supports : ∀ z, EndpointCuts.four b u p q z ↔ EndpointCuts.four k l w 0 z)
    (paired : EndpointCuts.partnerD w b u k l p q x y x)
    (slot : c = w + 3 ∨ c = u + 2 ∨ c = k + 1 ∨ c = l + 1 ∨
      c = x + 1 ∨ c = y + 1 ∨ c = p ∨ c = q ∨ c = y)
    (src : 1 ≤ P.rank true)
    (last : P.rank true = 1 → q = c ∨ q < y ∨ q < p ∨ q = w + 4)
    (other : u + 2 = c ∨ EndpointCuts.partnerB w b u k l p q x y u) : False := by
  have H := difference P h a D c total derivative degree free step
  have ranks := P.rank_sum
  rw [five] at ranks
  have count : c = 6 - 2 * P.rank true := by omega
  obtain ⟨rfl, rfl, hpw⟩ :=
    EndpointCuts.bottom hw hx hy hxy hkl hpq hk hp hbw hwu supports paired
  have hs := EndpointCuts.survivor hxy hk hkl hp hpq hpw hwu (by omega) slot
  exact EndpointCuts.ceiling hkl hpq hp hpw hxy hq hwu supports hs count src
    (last (by omega)) other

#print axioms difference
#print axioms noTable
end Jones.FreeShift
