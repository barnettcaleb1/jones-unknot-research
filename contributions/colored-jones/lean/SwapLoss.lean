import SwapResidue

/-!
# Centered moments with splitting loss

A row index is one generator. An arrow removed by splitting contributes
two consecutive rows. We allow the splitting differential to be nonzero.
-/
namespace Jones.SwapLoss
open Jones.SwapJet Jones.SwapResidue

variable {ι : Type*} [Fintype ι] (row : ι → ℤ)

def variance : ℤ :=
  ∑ i, ((row i).negOnePow : ℤ) * (row i - slope row)^2

theorem centered (unit : mass row = 1) :
    variance row = 2 * defect row := by
  have pt (x y : ℤ) : (x-y)^2 =
      2*second x + (1-2*y)*x + y^2 := by
    rw [twice_second]
    ring
  have expand (y : ℤ) :
      (∑ i, ((row i).negOnePow : ℤ) * (row i - y)^2) =
        2 * quadratic row + (1-2*y) * slope row + mass row * y^2 := by
    unfold quadratic slope mass
    rw [Finset.mul_sum, Finset.mul_sum, Finset.sum_mul,
        ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro i _
    rw [pt]
    ring
  rw [variance, expand, unit, defect, mul_sub, twice_second]
  ring

theorem scale {A B M t a : ℤ} (unit : mass row = 1)
    (h : 2*(2*t*a) ∣ A*(variance row*A + 2*B*M)) :
    2*(4*t*a) ∣ 2*A*(2*defect row*A + B*(2*M)) := by
  rw [centered row unit] at h
  obtain ⟨k,hk⟩ := h
  refine ⟨k, ?_⟩
  calc
    _ = 2*(A*(2*defect row*A + 2*B*M)) := by ring
    _ = _ := by rw [hk]; ring

/-- Apply the residue lemma to the double with its own signed mean.
The splitting differential need not vanish. -/
theorem double_rank (unit : mass row = 1) {A B X Y t a x₀ o p q M : ℤ}
    (ha : a ≠ 0) (hx : x₀ ≠ 0) (ht : t ≠ 0)
    (fa : A = a*p) (fx : X = x₀*q) (fac : A*Y-B*X = t*o)
    (ho : Odd o) (hp : Odd p) (hq : Odd q)
    (cap : 2*(2*t*a) ∣ A*(variance row*A + 2*B*M))
    (seam : 2*(2*t*x₀) ∣ X*(variance row*X + 2*Y*M)) :
    (Fintype.card ι : ℤ) ≡ ((slope row).negOnePow : ℤ) [ZMOD 8] :=
  rank_of_squares row unit ha hx ht fa fx fac ho hp hq
    (scale row unit cap) (scale row unit seam)

theorem shift (m b r s : ℤ) :
    4*b + (2*m)^2 - (2*s + r) - (2*m-r)^2 =
    4*b - (2*s + r + r^2 - 4*m*r) := by ring

/-- Correction for the one-copy space from the lost pairs. -/
theorem corrected (unit : mass row = 1) (v r s : ℤ)
    (eq : v = 4*defect row - (2*s + r + r^2 - 4*slope row*r))
    (hv : 8 ∣ v) :
    (Fintype.card ι : ℤ) ≡ ((slope row).negOnePow : ℤ) +
      (2*s + r + r^2 - 4*slope row*r) [ZMOD 8] := by
  refine (rank_taylor row unit).trans ?_
  unfold Int.ModEq
  omega

theorem loss (n d p : ℤ) (sq : n = d^2 + 2*p) (hd : Odd d)
    (hn : n ≡ 1 [ZMOD 8] ∨ n ≡ -1 [ZMOD 8]) :
    p ≡ 0 [ZMOD 4] ∨ p ≡ 3 [ZMOD 4] := by
  have h : d^2 ≡ 1 [ZMOD 8] := by
    obtain ⟨k,rfl⟩ := hd
    apply Int.modEq_of_dvd
    refine ⟨-second (k+1), ?_⟩
    rw [show 8*(-second (k+1)) = -4*(2*second (k+1)) by ring, twice_second]
    ring
  unfold Int.ModEq at *
  omega

#print axioms centered
#print axioms scale
#print axioms double_rank
#print axioms shift
#print axioms corrected
#print axioms loss
end Jones.SwapLoss
