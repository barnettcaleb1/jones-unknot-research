import SlopeBudget
import MirrorLine

/-!
# A common contribution to the torsion on both sides

Lengths E,O,P are the dimensions of the even, odd and mirror odd parts.
Their widths e,o,p are dimensions after killing U+V. The two small
length exclusions come from the genus theorem and extension of a
functional on cycles, respectively. These are paper inputs.
-/

namespace Jones.HiddenFloor

/-- Convert the one-coset lemma to a length statement for any
chosen finite binary space. This avoids a Jordan form assumption. -/
theorem tiny_length {A : Type*} [AddCommGroup A]
    (W U V S : A →+ A) (size width : ℕ)
    (binary : ∀ x : A, x+x = 0) (sum : ∀ x, W x = U x + V x)
    (cu : ∀ x, U (W x) = W (U x)) (cv : ∀ x, V (W x) = W (V x))
    (cs : ∀ x, S (W x) = W (S x))
    (swap : ∀ x, S (U x) = V (S x)) (onto : Function.Surjective S)
    (unil : ∀ x, ∃ n : ℕ, U^[n] x = 0)
    (wnil : ∃ n : ℕ, ∀ x, W^[n] x = 0)
    (small : width ≤ 1 → MirrorLine.Small W)
    (zero : (∀ x, W x = 0) → size = width) (one : width ≤ 1) : size = width :=
  zero (MirrorLine.collapse W U V S binary sum cu cv cs swap onto unil wnil (small one))

structure Lengths where
  E : ℕ
  O : ℕ
  P : ℕ
  j : ℕ
  j' : ℕ
  e : ℕ
  o : ℕ
  p : ℕ
  euler : E = O + j
  mirror : E = P + j'
  tinyE : e ≤ 1 → E = e
  tinyO : o ≤ 1 → O = o
  tinyP : p ≤ 1 → P = p
  large : 1 < E
  extend : O = 0 ∨ (O = 1 ∧ 0 < j) → j' = 0
  dual : P = 0 ∨ (P = 1 ∧ 0 < j') → j = 0

theorem widths (L : Lengths) : 2 ≤ L.e ∧ (2 ≤ L.o ∨ 2 ≤ L.p) := by
  rcases L with ⟨E,O,P,j,j',e,o,p,h,k,a,b,c,d,g,_⟩
  dsimp
  constructor
  · by_contra! z
    have := a (by omega)
    omega
  · by_contra! z
    have ao := b (by omega)
    have ap := c (by omega)
    have := g (by omega)
    omega

theorem bounds (L : Lengths) (T v : ℤ)
    (mass : T = 2*(L.e:ℤ) + L.o + L.p)
    (bias : v = (L.o:ℤ) - L.p) :
    6 ≤ T ∧ 8 ≤ T + |v| ∧ |v| + 4 ≤ T := by
  obtain ⟨h,k⟩ := widths L
  have a := neg_le_abs v
  have b := le_abs_self v
  have c := abs_le.mpr (show -(T-4) ≤ v ∧ v ≤ T-4 by omega)
  omega

/-- Apply the earlier grid inequality to the odd terms after
removing the identical even profiles. -/
theorem grid (L : Lengths) (H G : ℕ → ℤ) (m : ℕ) (T : ℤ)
    (mass : T = 2*(L.e:ℤ) + L.o + L.p)
    (zh : H 0 = 0) (zg : G 0 = 0) (sh : H (m+2) = H m) (sg : G (m+2) = G m)
    (ch : ∀ j ≤ m, 0 ≤ SlopeBudget.bend H j)
    (cg : ∀ j ≤ m, 0 ≤ SlopeBudget.bend G j)
    (mid : H (m+1) + G (m+1) = ((m:ℤ)+1)*((L.o:ℤ)+L.p)) :
    SlopeBudget.variation (fun j => H j-G j) m + 8*((m:ℤ)+1) ≤ 2*((m:ℤ)+1)*T := by
  have a := SlopeBudget.le_cost H G m zh zg sh sg ch cg
  rw [mid] at a
  have b : ((L.o:ℤ)+L.p)+4 ≤ T := by have := (widths L).1; omega
  have c := mul_le_mul_of_nonneg_left b (show 0 ≤ (m:ℤ)+1 by omega)
  linarith only [a, c]

#print axioms tiny_length
#print axioms widths
#print axioms bounds
#print axioms grid
end Jones.HiddenFloor
