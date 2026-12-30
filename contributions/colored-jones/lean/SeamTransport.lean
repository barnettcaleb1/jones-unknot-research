import Mathlib.Algebra.Algebra.Basic
import Mathlib.RingTheory.Nilpotent.Basic
import Mathlib.Tactic.Abel

/-!
# Integral transport for ordered visits

In a ring of operators, a list of signed reverse saddles has two sums,
one over even sublists and one over odd sublists, with order preserved.
The coupled recurrences account for the signs from inserting a visit
in the graded commutator. No factorial or division by two is needed.

The diagram supplies the neck and dot slide at each visit, the
anticommutation of distinct reverse edges, and the marked endpoint
values. The ring argument here uses those local identities explicitly.
-/

namespace Jones.SeamTransport

variable {R : Type*} [Ring R]

def total : List R → R
  | [] => 0
  | v :: vs => v + total vs

/-- The initial endpoint has difference a from the final one, and z is
twice the final signed centered dot. Both of these are integral.
Starting with a = 0 models a closed component cut at one marked edge.
The operators d and z are fixed throughout the traversal. -/
inductive Walk (d z : R) : R → List R → Prop
  | nil : Walk d z 0 []
  | step {a b v : R} {vs : List R}
      (rest : Walk d z b vs)
      (neck : d * v + v * d = a - b)
      (slide : v * b = -((a + z) * v))
      (dot : v * z = z * v)
      (anti : total vs * v = -(v * total vs))
      (square : v * v = 0) :
      Walk d z a (v :: vs)

variable {k : Type*} [CommRing k] [Algebra k R]

/-- Each sublist of length 2m or 2m+1 has coefficient t^m. -/
def sums (t : k) : List R → R × R
  | [] => (1,0)
  | v :: vs =>
    let p := sums t vs
    (p.1 + t • (v * p.2), p.2 + v * p.1)

def even (t : k) (vs : List R) : R := (sums t vs).1
def odd (t : k) (vs : List R) : R := (sums t vs).2

theorem even_step (t : k) (v : R) (vs : List R) :
    even t (v :: vs) = even t vs + t • (v * odd t vs) := rfl

theorem odd_step (t : k) (v : R) (vs : List R) :
    odd t (v :: vs) = odd t vs + v * even t vs := rfl

/-- The two signs track insertion before an even or an odd suffix. -/
theorem telescope {d z a : R} {vs : List R} (w : Walk d z a vs) (t : k) :
    d * even t vs - even t vs * d = t • ((a + z) * odd t vs) ∧
    d * odd t vs + odd t vs * d = a * even t vs := by
  induction w with
  | nil => simp [even, odd, sums]
  | @step a b v vs rest neck slide dot anti square ih =>
    obtain ⟨he, ho⟩ := ih
    have hv : d * v = a - b - v * d := eq_sub_of_add_eq neck
    have hb : v * (b + z) = -(a * v) := by
      rw [mul_add, slide, dot, add_mul]
      abel
    have e1 : d * (v * odd t vs) - v * odd t vs * d =
        (a - b) * odd t vs + (a + z) * (v * even t vs) := by
      calc
        _ = (a - b) * odd t vs - v * (d * odd t vs + odd t vs * d) := by
          rw [← mul_assoc, hv, sub_mul, mul_add, mul_assoc, mul_assoc]
          abel
        _ = _ := by rw [ho, ← mul_assoc v, slide, neg_mul, sub_neg_eq_add, mul_assoc (a + z)]
    have e2 : d * (v * even t vs) + v * even t vs * d =
        (a - b) * even t vs + t • (a * (v * odd t vs)) := by
      calc
        _ = (a - b) * even t vs - v * (d * even t vs - even t vs * d) := by
          rw [← mul_assoc, hv, sub_mul, mul_sub, mul_assoc, mul_assoc]
          abel
        _ = _ := by
          rw [he, mul_smul_comm, ← mul_assoc v, hb, neg_mul, smul_neg, sub_neg_eq_add, mul_assoc a]
    rw [even_step, odd_step]
    constructor
    · rw [mul_add, add_mul, mul_smul_comm, smul_mul_assoc, add_sub_add_comm, he,
          ← smul_sub, e1, ← smul_add, mul_add (a + z), add_mul b, sub_mul]
      congr 1
      rw [add_mul a, add_mul a]
      abel
    · rw [mul_add, add_mul, add_add_add_comm, ho, e2, sub_mul, mul_add a, mul_smul_comm]
      abel

/-- Multiplying the even sum by the sum of all single visits gives the
odd sum. The paired identity also proves termination at the last visit. -/
theorem singles {d z a : R} {vs : List R} (w : Walk d z a vs) (t : k) :
    total vs * even t vs = odd t vs ∧ total vs * odd t vs = 0 := by
  induction w with
  | nil => simp [total, odd, even, sums]
  | @step a b v vs rest neck slide dot anti square ih =>
    obtain ⟨he, ho⟩ := ih
    have h (x : R) : (v + total vs) * (v * x) = -(v * (total vs * x)) := by
      rw [← mul_assoc, add_mul, square, zero_add, anti, neg_mul, mul_assoc]
    rw [total, even_step, odd_step]
    constructor
    · rw [mul_add, mul_smul_comm, h, ho, mul_zero, neg_zero, smul_zero, add_zero, add_mul, he,
        add_comm]
    · rw [mul_add, h, he, add_mul, ho, add_zero, add_neg_cancel]

theorem invertible {d z a : R} {vs : List R} (w : Walk d z a vs) (t : k) :
    IsUnit (even t vs) := by
  induction w with
  | nil => exact isUnit_one
  | @step a b v vs rest neck slide dot anti square ih =>
    have nil : IsNilpotent (t • (v * total vs)) := by
      refine ⟨2, ?_⟩
      rw [pow_two, smul_mul_assoc, mul_smul_comm, ← mul_assoc, mul_assoc v (total vs) v,
          anti, mul_neg, ← mul_assoc v v, square, zero_mul, neg_zero, zero_mul, smul_zero,
          smul_zero]
    rw [even_step, ← (singles rest t).1, ← mul_assoc, ← smul_mul_assoc, add_comm,
        ← one_mul (even t vs)]
    simpa [add_mul] using nil.isUnit_add_one.mul ih

theorem transport {d z : R} {vs : List R} (w : Walk d z 0 vs) (t : k) :
    (d - t • (z * total vs)) * even t vs = even t vs * d := by
  have he := (telescope w t).1
  rw [zero_add, ← (singles w t).1, ← mul_assoc z] at he
  rw [sub_mul, smul_mul_assoc, ← he]
  abel

theorem conjugate {d z : R} {vs : List R} (w : Walk d z 0 vs) (t : k) :
    ∃ U : Rˣ, (U : R) * d * (↑(U⁻¹) : R) = d - t • (z * total vs) := by
  obtain ⟨U, hu⟩ := invertible w t
  have eq := transport w t
  rw [← hu] at eq
  refine ⟨U, ?_⟩
  rw [← eq, mul_assoc, Units.mul_inv, mul_one]

#print axioms telescope
#print axioms singles
#print axioms invertible
#print axioms transport
#print axioms conjugate

end Jones.SeamTransport
