import SwapJet

/-!
# Residue classes of two lengths

The first lemma uses one free score and oppositely signed pairs.
For each of two linear forms the geometric input is a decomposition of
the scores of this kind, and its signed second moment. We preserve the
odd factors during elimination so no valuation conventions are needed.
-/

namespace Jones.SwapResidue

open SwapJet

/-- An even modulus on score differences gains a factor two on squares. -/
theorem paired_square {κ : Type*} [Fintype κ] (x y sign : κ → ℤ) (f L : ℤ)
    (even : 2 ∣ L) (steps : ∀ i, L ∣ x i - y i)
    (mean : f + ∑ i, sign i * (x i - y i) = 0) :
    2 * L ∣ f^2 + ∑ i, sign i * (x i ^ 2 - y i ^ 2) := by
  have hf : L ∣ f := by
    rw [eq_neg_of_add_eq_zero_left mean, dvd_neg]
    exact Finset.dvd_sum fun i _ => dvd_mul_of_dvd_right (steps i) _
  apply dvd_add
  · rw [sq]
    exact mul_dvd_mul (even.trans hf) hf
  · apply Finset.dvd_sum
    intro i _
    have hs : 2 ∣ x i + y i := by
      rw [show x i + y i = x i - y i + 2 * y i by ring]
      exact dvd_add (even.trans (steps i)) (dvd_mul_right _ _)
    apply dvd_mul_of_dvd_right
    rw [sq_sub_sq]
    exact mul_dvd_mul hs (steps i)

/-- Cancel the even part of the direction coefficient. -/
theorem directional {A B t a p b M : ℤ} (ha : a ≠ 0) (fac : A = a*p)
    (h : 2*(4*t*a) ∣ 2*A*(2*b*A+B*M)) :
    4*t ∣ p*(2*b*A+B*M) := by
  obtain ⟨k, hk⟩ := h
  refine ⟨k, ?_⟩
  apply mul_left_cancel₀ (mul_ne_zero (by decide : (2 : ℤ) ≠ 0) ha)
  calc
    _ = 2*A*(2*b*A+B*M) := by rw [fac]; ring
    _ = _ := by rw [hk]; ring

/-- Eliminate the mixed moment M using the determinant of the directions. -/
theorem eliminate {A B X Y t o p q b M : ℤ} (ht : t ≠ 0)
    (fac : A*Y-B*X = t*o) (ho : Odd o) (hp : Odd p) (hq : Odd q)
    (h₁ : 4*t ∣ p*(2*b*A+B*M)) (h₂ : 4*t ∣ q*(2*b*X+Y*M)) :
    Even b := by
  obtain ⟨i, hi⟩ := h₁
  obtain ⟨j, hj⟩ := h₂
  have twice : b*o*p*q = 2*(Y*q*i-B*p*j) := by
    apply mul_left_cancel₀ (mul_ne_zero (by decide : (2 : ℤ) ≠ 0) ht)
    calc
      _ = 2*b*(t*o)*p*q := by ring
      _ = Y*q*(p*(2*b*A+B*M))-B*p*(q*(2*b*X+Y*M)) := by rw [← fac]; ring
      _ = _ := by rw [hi, hj]; ring
  apply Int.not_odd_iff_even.mp
  intro hb
  exact Int.not_odd_iff_even.mpr (even_iff_two_dvd.mpr ⟨_, twice⟩)
    (((hb.mul ho).mul hp).mul hq)

/-- On the two-copy alphabet use the same mixed moment in both directions.
Choose a, x₀, t to be the powers of two dividing A, X, AY−BX respectively. -/
theorem rank_of_squares {ι : Type*} [Fintype ι] (row : ι → ℤ)
    (unit : mass row = 1) {A B X Y t a x₀ o p q M : ℤ}
    (ha : a ≠ 0) (hx : x₀ ≠ 0) (ht : t ≠ 0)
    (fa : A = a*p) (fx : X = x₀*q) (fac : A*Y-B*X = t*o)
    (ho : Odd o) (hp : Odd p) (hq : Odd q)
    (h₁ : 2*(4*t*a) ∣ 2*A*(2*defect row*A+B*M))
    (h₂ : 2*(4*t*x₀) ∣ 2*X*(2*defect row*X+Y*M)) :
    (Fintype.card ι : ℤ) ≡ ((slope row).negOnePow : ℤ) [ZMOD 8] := by
  have he := eliminate ht fac ho hp hq (directional ha fa h₁) (directional hx fx h₂)
  obtain ⟨k, hk⟩ := even_iff_two_dvd.mp he
  apply (rank_taylor row unit).trans
  apply Int.modEq_of_dvd
  refine ⟨-k, ?_⟩
  rw [hk]
  ring

#print axioms paired_square
#print axioms directional
#print axioms eliminate
#print axioms rank_of_squares

end Jones.SwapResidue
