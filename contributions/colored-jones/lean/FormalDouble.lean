import Mathlib.Tactic.NoncommRing
import Mathlib.Tactic.Ring
import Mathlib.Algebra.BigOperators.Ring.Finset

/-! An exterior square admitting the comparison of the cap and the seam.
The hypotheses describe the exterior multiplications and a contraction.
The exterior bases and the signed action on jets are separate inputs. -/
namespace Jones.FormalDouble

variable {R : Type*} [Ring R] {P Q B : R}

/-- Scaling the two exterior generators is absorbed in P and Q.
B contracts the P generator. Work on the occupied part. -/
theorem comparison (p : P*B + B*P = 1) (q : Q*B + B*Q = 0)
    (pq : P*Q + Q*P = 0) (sq : Q*Q = 0) :
    (1+B*Q)*(P+Q) = P*(1+B*Q) ∧
    (1+B*Q)*(1-B*Q) = 1 ∧ (1-B*Q)*(1+B*Q) = 1 := by
  have k : B*Q*(B*Q) = 0 := by
    rw [← mul_assoc, mul_assoc B Q B, eq_neg_of_add_eq_zero_left q]
    simp only [mul_neg, neg_mul, mul_assoc, sq, mul_zero, neg_zero]
  refine ⟨?_, ?_, ?_⟩
  · calc
      _ = P*(1+B*Q) + (1-(P*B+B*P))*Q + B*(P*Q+Q*P) + B*(Q*Q) := by
        noncomm_ring
      _ = _ := by rw [p, pq, sq]; simp
  · rw [add_mul, one_mul, mul_sub, mul_one, k, sub_zero, sub_add_cancel]
  · rw [sub_mul, one_mul, mul_add, mul_one, k, add_zero, add_sub_cancel_right]

/-- The change of basis is polynomial in the positive power of w. -/
theorem scaled {a b : R} (p : P*B + B*P = 1) (q : Q*B + B*Q = 0)
    (pq : P*Q + Q*P = 0) (sq : Q*Q = 0)
    (ha : ∀ x, a*x=x*a) (hb : ∀ x, b*x=x*b) :
    (1+B*(b*Q)) * (a*P + (a*b)*Q) = a*P*(1+B*(b*Q)) := by
  have c : (b*Q)*B+B*(b*Q)=0 := by
    rw [mul_assoc, ← mul_assoc B, ← hb, mul_assoc b B, ← mul_add, q, mul_zero]
  have d : P*(b*Q)+(b*Q)*P=0 := by
    rw [← mul_assoc, ← hb, mul_assoc, mul_assoc b Q, ← mul_add, pq, mul_zero]
  have e : (b*Q)*(b*Q)=0 := by
    rw [← mul_assoc, ← hb (b*Q), mul_assoc, mul_assoc, sq, mul_zero, mul_zero]
  rw [mul_assoc a b, ← mul_add, ← mul_assoc, ← ha, mul_assoc,
    (comparison p c d e).1, mul_assoc]

end Jones.FormalDouble
#print axioms Jones.FormalDouble.comparison
#print axioms Jones.FormalDouble.scaled
