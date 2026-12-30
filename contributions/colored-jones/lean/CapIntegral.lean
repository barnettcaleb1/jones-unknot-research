import Mathlib.Tactic.NormNum
import Mathlib.Tactic.NoncommRing
import Mathlib.RingTheory.Nilpotent.Defs

/-!
# Integral straightening of cap operators

Encode the odd operator as L = 1 + 2N, and keep W = N + N².
The iteration uses polynomial operations, so no division by two is
required. Even preservation of anticommutation works over arbitrary rings.
-/
namespace Jones.CapIntegral

variable {A : Type*} [Ring A]

def L (N : A) := 1 + 2 * N
def W (N : A) := N + N * N
def step (N : A) := N - L N * W N

theorem square (N : A) : L N * L N = 1 + 4 * W N := by
  unfold L W
  simp only [two_mul]
  noncomm_ring

theorem new_error (N : A) :
    W (step N) = W N ^ 2 * (4 * W N - 3) := by
  unfold step W L
  simp only [show (4 : A) = 2 + 2 by norm_num, add_mul, two_mul]
  noncomm_ring

theorem odd_step {D N : A} (anti : D * L N = -(L N * D)) :
    D * L (step N) = -(L (step N) * D) := by
  have zero := eq_neg_iff_add_eq_zero.mp anti
  apply eq_neg_iff_add_eq_zero.mpr
  calc
    _ = (D * L N + L N * D) * (1 - 2 * W N) +
          L N * ((D * L N + L N * D) * N - N * (D * L N + L N * D)) := by
      unfold step L W
      simp only [two_mul]
      noncomm_ring
    _ = 0 := by rw [zero]; simp

theorem error_power {n : ℕ} {N : A} (h : W N ^ (2*n) = 0) :
    W (step N) ^ n = 0 := by
  have comm : Commute (W N) (4 * W N - 3) := by
    exact ((Commute.ofNat_right _ 4).mul_right (Commute.refl _)).sub_right
      (Commute.ofNat_right _ 3)
  rw [new_error, (comm.pow_left 2).mul_pow, ← pow_mul, h, zero_mul]

theorem iteration {D N : A} (anti : D * L N = -(L N * D)) (n : ℕ) :
    D * L (step^[n] N) = -(L (step^[n] N) * D) := by
  induction n with
  | zero => exact anti
  | succ n ih =>
    rw [Function.iterate_succ_apply']
    exact odd_step ih

theorem reaches (N : A) (n : ℕ) (hn : W N ^ (2^n) = 0) :
    W (step^[n] N) = 0 := by
  induction n generalizing N with
  | zero =>
    rw [pow_zero, pow_one] at hn
    exact hn
  | succ n ih =>
    rw [Function.iterate_succ_apply]
    rw [pow_succ'] at hn
    exact ih _ (error_power hn)

theorem reduction {B : Type*} [Ring B] (f : A →+* B) (N : A)
    (h : f (W N) = 0) (n : ℕ) :
    f (step^[n] N) = f N := by
  induction n with
  | zero => rfl
  | succ n ih =>
    have hj : f (W (step^[n] N)) = 0 := by
      simpa only [W, map_add, map_mul, ih] using h
    rw [Function.iterate_succ_apply', step, map_sub, map_mul, hj, mul_zero, sub_zero, ih]

theorem normalize {B : Type*} [Ring B] (f : A →+* B) (D N : A)
    (anti : D * L N = -(L N * D)) (nil : IsNilpotent (W N)) (h : f (W N) = 0) :
    ∃ K : A, L K * L K = 1 ∧ D * L K = -(L K * D) ∧ f K = f N := by
  obtain ⟨n, hn⟩ := nil
  refine ⟨step^[n] N, ?_, iteration anti n, reduction f N h n⟩
  rw [square, reaches N n (pow_eq_zero_of_le Nat.lt_two_pow_self.le hn), mul_zero, add_zero]

/-- When the involution J is L K and the parity Π is L P,
this is the integral polynomial quotient (1 − JΠ)/2. -/
def change (K P : A) := -(K + P + 2 * (K * P))

theorem change_twice (K P : A) :
    2 * change K P = 1 - L K * L P := by
  unfold change L
  simp only [two_mul]
  noncomm_ring

/-- The source data for the second quotient are L N, J = L K
and wM = 2Z. -/
def coupling (N K Z : A) := 1 + N + K + 2 * (N * K) + Z * L K

theorem coupling_twice (N K Z : A) :
    2 * coupling N K Z = 1 + L N * L K + (2 * Z) * L K := by
  unfold coupling L
  simp only [two_mul]
  noncomm_ring

theorem conjugate {K P : A} (k : W K = 0) (p : W P = 0) :
    L K * change K P = change K P * (-L P) := by
  rw [mul_neg]
  apply eq_neg_iff_add_eq_zero.mpr
  calc
    _ = -(2 * (W K * L P + L K * W P)) := by
      unfold W L change
      simp only [two_mul]
      noncomm_ring
    _ = 0 := by simp [k, p]

theorem change_reduction {B : Type*} [Ring B] (f : A →+* B)
    {K P : A} (k : f K = -1 - f P) (p : f (W P) = 0) :
    f (change K P) = 1 := by
  calc
    _ = 1 + 2 * f (W P) := by
      unfold W change
      simp only [map_neg, map_add, map_mul, k, two_mul]
      noncomm_ring
    _ = 1 := by simp [p]

theorem coupling_reduction {B : Type*} [Ring B] (f : A →+* B)
    {N K Z : A} (n : f (W N) = 0) (k : f K = f N) (z : f Z = 0) :
    f (coupling N K Z) = 1 := by
  calc
    _ = 1 + 2 * f (W N) := by
      unfold W coupling
      simp only [map_one, map_add, map_mul, k, z, two_mul]
      noncomm_ring
    _ = 1 := by simp [n]

#print axioms square
#print axioms new_error
#print axioms odd_step
#print axioms error_power
#print axioms iteration
#print axioms reaches
#print axioms reduction
#print axioms normalize
#print axioms change_twice
#print axioms coupling_twice

#print axioms conjugate
#print axioms change_reduction
#print axioms coupling_reduction

end Jones.CapIntegral
