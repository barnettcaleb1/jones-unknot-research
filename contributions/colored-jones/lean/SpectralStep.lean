import Mathlib.Analysis.Complex.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-!
# Elimination and transfer of the integral estimate
H models the integral of log plus. The analytic bounds are inputs.
-/
namespace Jones.SpectralStep
open Finset
variable {K ι : Type*} [Field K] [DecidableEq ι]

def pivot (D : K →+ K) (b L f : K) : K := (D f - b*f) / L

theorem erase_pivot (D : K →+ K) (s : Finset ι) (f : ι → K)
    (k : ι) (hk : k ∈ s) (hf : f k ≠ 0) (L : K) :
    let b := D (f k) / f k
    ∑ j ∈ s.erase k, pivot D b L (f j) = pivot D b L (∑ j ∈ s, f j) := by
  intro b
  have hz : pivot D b L (f k) = 0 := by
    simp [pivot, b, div_mul_cancel₀ _ hf]
  have e := sum_erase_add s (fun j => pivot D b L (f j)) hk
  rw [hz, add_zero] at e
  rw [e]
  simp only [pivot, map_sum, mul_sum, div_eq_mul_inv]
  rw [← Finset.sum_mul, Finset.sum_sub_distrib]

theorem transfer (D : K →+ K) (b L X S : K) (hX : pivot D b L X ≠ 0)
    (hS : pivot D b L S ≠ 0)
    (H : K → ℝ) (h : ∀ a b, H (a*b) ≤ H a + H b)
    (A B C : ℝ)
    (left : H (X / pivot D b L X) ≤ A)
    (middle : H (pivot D b L X / pivot D b L S) ≤ B)
    (right : H (pivot D b L S / S) ≤ C) :
    H (X/S) ≤ A + B + C := by
  let U := pivot D b L X
  let V := pivot D b L S
  have e : X/S = (X/U) * (U/V) * (V/S) := by
    simp only [U, V, div_eq_mul_inv]
    field_simp
  rw [e]
  exact (h _ _).trans (add_le_add ((h _ _).trans (add_le_add left middle)) right)

#print axioms erase_pivot
#print axioms transfer
end Jones.SpectralStep
