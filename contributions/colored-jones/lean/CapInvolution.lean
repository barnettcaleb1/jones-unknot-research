import Mathlib.Tactic.NormNum
import Mathlib.Tactic.NoncommRing
import Mathlib.Algebra.Algebra.Rat
import Mathlib.RingTheory.Nilpotent.Defs

/-!
# Finite normalization of an odd operator

In a possibly noncommutative rational algebra, run the Newton step
L ↦ L(3 − L²)/2. If L² − 1 is nilpotent, this reaches an involution.
The step preserves anticommutation and every specialization in which
L is already an involution.
-/

namespace Jones.CapInvolution
variable {A : Type*} [Ring A] [Algebra ℚ A]

def half (A : Type*) [Ring A] [Algebra ℚ A] : A := algebraMap ℚ A (1/2)

def err (L : A) := L * L - 1
def step (L : A) := L * (1 - err L * half A)

private theorem half_comm (a : A) : Commute a (half A) :=
  (Algebra.commutes _ a).symm

private theorem halves (x : A) : x * half A + x * half A = x := by
  rw [← mul_add, half, ← map_add, show (1/2 : ℚ) + 1/2 = 1 by norm_num, map_one, mul_one]

theorem new_error (L : A) :
    err (step L) = (err L * half A)^2 * (err L - 3) := by
  have comm : Commute (1 - err L * half A) L := by
    exact (Commute.one_left _).sub_left
      ((((Commute.refl L).mul_left (Commute.refl L)).sub_left
        (Commute.one_left L)).mul_left (half_comm L).symm)
  change (L * (1 - err L * half A)) * (L * (1 - err L * half A)) - 1 = _
  rw [← sq, comm.symm.mul_pow, sq L, ← sub_add_cancel (L*L) 1]
  set e := err L * half A
  have h : err L = e + e := (halves (err L)).symm
  change (err L + 1) * (1 - e)^2 - 1 = e^2 * (err L - 3)
  rw [h]
  noncomm_ring

theorem odd_step {D L : A} (anti : D * L = -(L * D)) :
    D * step L = -(step L * D) := by
  have dbl : Commute D (L * L) := by
    change D * (L * L) = L * L * D
    rw [← mul_assoc, anti, neg_mul, mul_assoc L D, anti, mul_neg, neg_neg, mul_assoc]
  have comm : Commute D (1 - err L * half A) :=
    (Commute.one_right _).sub_right
      ((dbl.sub_right (Commute.one_right _)).mul_right (half_comm D))
  rw [step, ← mul_assoc, anti, neg_mul, mul_assoc L D, comm.eq, mul_assoc]

theorem error_power {n : ℕ} {L : A} (h : err L ^ (2*n) = 0) :
    err (step L) ^ n = 0 := by
  have comm : Commute (err L * half A) (err L - 3) := by
    exact ((Commute.refl _).mul_left (half_comm _).symm).sub_right
      (Commute.ofNat_right _ 3)
  rw [new_error, (comm.pow_left 2).mul_pow, ← pow_mul,
    (half_comm (err L)).mul_pow, h, zero_mul, zero_mul]

theorem iteration {D L : A} (anti : D * L = -(L * D)) (n : ℕ) :
    D * (step^[n] L) = -(step^[n] L * D) := by
  induction n with
  | zero => exact anti
  | succ n ih =>
    rw [Function.iterate_succ_apply']
    exact odd_step ih

theorem reaches (L : A) (n : ℕ) (hn : err L ^ (2^n) = 0) :
    step^[n] L * step^[n] L = 1 := by
  induction n generalizing L with
  | zero =>
    rw [pow_zero, pow_one] at hn
    exact sub_eq_zero.mp hn
  | succ n ih =>
    rw [Function.iterate_succ_apply]
    rw [pow_succ'] at hn
    exact ih _ (error_power hn)

theorem reduction {B : Type*} [Ring B] (f : A →+* B)
    (L : A) (h : f (err L) = 0) (n : ℕ) :
    f (step^[n] L) = f L := by
  induction n with
  | zero => rfl
  | succ n ih =>
    have hj : f (err (step^[n] L)) = 0 := by
      simpa only [err, map_sub, map_mul, map_one, ih] using h
    rw [Function.iterate_succ_apply', step, map_mul, map_sub, map_one, map_mul,
        hj, zero_mul, sub_zero, mul_one, ih]

theorem normalize {B : Type*} [Ring B] (f : A →+* B) (D L : A)
    (anti : D * L = -(L * D)) (nil : IsNilpotent (err L)) (h : f (err L) = 0) :
    ∃ J : A, J * J = 1 ∧ D * J = -(J * D) ∧ f J = f L := by
  obtain ⟨n, hn⟩ := nil
  exact ⟨step^[n] L, reaches L n (pow_eq_zero_of_le Nat.lt_two_pow_self.le hn),
    iteration anti n, reduction f L h n⟩

#print axioms new_error
#print axioms odd_step
#print axioms error_power
#print axioms iteration
#print axioms reaches
#print axioms reduction
#print axioms normalize
end Jones.CapInvolution
