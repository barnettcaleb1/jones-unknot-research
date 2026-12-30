import Mathlib.LinearAlgebra.Matrix.Charpoly.FiniteField

/-!
# A parity obstruction on a finite block

Assume the coefficient identity on a single block and that the two
grade-changing coefficients have zero diagonal. The trace in characteristic
two detects the parity of the number of slots. No rank, invertibility or
differential relations are assumed for the individual matrices.
-/

namespace Jones.IslandTrace

open Matrix

variable {ι : Type*} [Fintype ι]

theorem trace_pair_zero (P Q : Matrix ι ι (ZMod 2)) :
    trace (P * Q + Q * P) = 0 := by
  rw [trace_add, trace_mul_comm P Q, ZModModule.add_self]

variable [DecidableEq ι]

theorem trace_square_zero_of_zero_diag (T : Matrix ι ι (ZMod 2))
    (hd : ∀ i, T i i = 0) : trace (T * T) = 0 := by
  have ht : trace T = 0 := by simp [Matrix.trace, hd]
  rw [← pow_two, ZMod.trace_pow_card, ht, zero_pow (by decide : 2 ≠ 0)]

/-- Taking traces kills all paired products and the two squares.
Only the identity contributes to the trace of the right hand side. -/
theorem even_of_island
    (T0 T1 T2 T3 D0 D1 D2 D3 H0 H1 H2 H3 : Matrix ι ι (ZMod 2))
    (h1 : ∀ i, T1 i i = 0) (h2 : ∀ i, T2 i i = 0)
    (eq : T0 * T3 + T3 * T0 + T1 * T1 + T2 * T2 =
      1 + (D0 * H3 + H3 * D0) + (D3 * H0 + H0 * D3) +
          (D1 * H2 + H2 * D1) + (D2 * H1 + H1 * D2)) :
    Even (Fintype.card ι) := by
  have h := congrArg Matrix.trace eq
  rw [trace_add, trace_add, trace_pair_zero,
      trace_square_zero_of_zero_diag T1 h1, trace_square_zero_of_zero_diag T2 h2,
      trace_add, trace_add, trace_add, trace_add, trace_one, trace_pair_zero,
      trace_pair_zero, trace_pair_zero, trace_pair_zero] at h
  exact ZMod.natCast_eq_zero_iff_even.mp (by simpa using h.symm)

#print axioms trace_pair_zero
#print axioms trace_square_zero_of_zero_diag
#print axioms even_of_island

end Jones.IslandTrace
