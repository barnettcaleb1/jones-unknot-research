import Jones.TwoStrand

/-!
# Integer powers of a two-strand crossing

Away from δ = 0, the usual two channels give a formula after multiplication
by δ. At δ = 0 the two channels coincide. The coefficient of the nilpotent
turnback then records the signed exponent itself.
-/

namespace Jones.TL₂

variable {R : Type*} [CommRing R] (A : Rˣ)

/-- Integer exponents include negative braids via the proven crossing inverse. -/
def braid (n : ℤ) : TL₂ (delta A) := ↑(crossing A ^ n)

@[simp] theorem braid_zero : braid A 0 = I (delta A) := by
  unfold braid
  rw [zpow_zero]
  rfl

@[simp] theorem braid_one : braid A 1 = positive A := by
  unfold braid
  rw [zpow_one]
  rfl

@[simp] theorem braid_neg_one : braid A (-1) = negative A := by
  unfold braid
  rw [zpow_neg_one]
  rfl

theorem braid_add (n m : ℤ) : braid A (n + m) = braid A n * braid A m := by
  unfold braid
  rw [zpow_add, Units.val_mul]

theorem braid_succ (n : ℤ) : braid A (n + 1) = braid A n * positive A := by
  rw [braid_add, braid_one]

theorem braid_pred (n : ℤ) : braid A (n - 1) = braid A n * negative A := by
  rw [sub_eq_add_neg, braid_add, braid_neg_one]

theorem braid_re (n : ℤ) : (braid A n).re = (↑(A ^ n) : R) := by
  induction n using Int.induction_on with
  | zero => rw [braid_zero, zpow_zero]; rfl
  | succ i ih =>
    rw [braid_succ, product, zpow_add, zpow_one, Units.val_mul]
    exact congrArg (· * (A : R)) ih
  | pred i ih =>
    rw [braid_pred, product, zpow_sub, zpow_one, Units.val_mul]
    exact congrArg (· * (↑(A⁻¹) : R)) ih

/-- Coefficient recurrence in the basis I, e. No division by δ is used. -/
theorem braid_im_succ (n : ℤ) :
    (braid A (n + 1)).im =
      (↑(A ^ n) : R) * ↑(A⁻¹) + (braid A n).im * ↑A +
        delta A * (braid A n).im * ↑(A⁻¹) := by
  rw [braid_succ, product, braid_re]
  rfl

theorem braid_im_pred (n : ℤ) :
    (braid A (n - 1)).im =
      (↑(A ^ n) : R) * ↑A + (braid A n).im * ↑(A⁻¹) +
        delta A * (braid A n).im * ↑A := by
  rw [braid_pred, product, braid_re]
  rfl

def curl : Rˣ := -(A⁻¹ ^ (3 : ℕ))

theorem turn_braid (n : ℤ) : turn (braid A n) = (↑(curl A ^ n) : R) := by
  induction n using Int.induction_on with
  | zero => rw [braid_zero, turn_I, zpow_zero, Units.val_one]
  | succ i ih =>
    rw [braid_succ, turn_mul, turn_positive, ih, zpow_add, zpow_one, Units.val_mul]
    simp [curl]
  | pred i ih =>
    rw [braid_pred, turn_mul, turn_negative, ih, zpow_sub, zpow_one, Units.val_mul]
    simp [curl]

/-- The weighted trace formula stays valid when δ is a zero divisor. -/
theorem delta_tr_braid (n : ℤ) :
    delta A * tr (braid A n) =
      (delta A ^ 2 - 1) * (↑(A ^ n) : R) + ↑(curl A ^ n) := by
  have h := (recover (braid A n)).1
  rw [braid_re, turn_braid] at h
  exact sub_eq_iff_eq_add.mp h

section Degenerate

variable (hδ : delta A = 0)
include hδ

/-- A single step translated by A². Both sides are valid for all n in ℤ. -/
private theorem im_step (n : ℤ) :
    (braid A (n + 1)).im * (A : R)^2 =
      ((↑(A ^ n) : R) + (braid A n).im * (A : R)^2) * ↑A := by
  have hi : (↑(A⁻¹) : R) * (A : R)^2 = A := by
    rw [pow_two, ← mul_assoc, Units.inv_mul, one_mul]
  simp only [braid_im_succ, hδ, zero_mul, add_zero]
  rw [add_mul, mul_assoc _ (↑(A⁻¹) : R), hi]
  ring

private theorem im_equiv (n : ℤ) :
    ((braid A (n + 1)).im * (A : R)^2 = ((n + 1 : ℤ) : R) * ↑(A ^ (n + 1))) ↔
    ((braid A n).im * (A : R)^2 = (n : R) * ↑(A ^ n)) := by
  rw [im_step A hδ, zpow_add, zpow_one, Units.val_mul, Int.cast_add, Int.cast_one]
  have hr : ((n : R) + 1) * (↑(A ^ n) * (A : R)) =
      ((↑(A ^ n) : R) + (n : R) * ↑(A ^ n)) * ↑A := by ring
  rw [hr]
  exact ⟨fun h => add_left_cancel (A.isUnit.mul_right_cancel h), fun h => by rw [h]⟩

/-- At δ = 0, tr reads the nilpotent coefficient. Multiplying by A² gives
the signed exponent times Aⁿ, including for negative n. -/
theorem tr_braid_delta_zero (n : ℤ) :
    tr (braid A n) * (A : R)^2 = (n : R) * ↑(A ^ n) := by
  simp only [tr_apply, hδ, zero_mul, zero_add]
  induction n using Int.induction_on with
  | zero => simp [I]
  | succ i ih => exact (im_equiv A hδ i).mpr ih
  | pred i ih =>
    apply (im_equiv A hδ (-↑i - 1)).mp
    rw [sub_add_cancel]
    exact ih

/-- For an arbitrary exterior vector the normalized observable is affine in n. -/
theorem pair_braid_delta_zero (x : TL₂ (delta A)) (n : ℤ) :
    pair x (braid A n) * (A : R)^2 =
      (x.im * (A : R)^2 + (n : R) * x.re) * ↑(A ^ n) := by
  have h := tr_braid_delta_zero A hδ n
  simp only [tr_apply, hδ, zero_mul, zero_add] at h
  rw [pair_apply, braid_re]
  simp only [hδ, zero_mul, zero_add, add_zero]
  rw [add_mul, mul_assoc x.re (braid A n).im, h]
  ring

theorem parameter_fourth : (A : R)^4 = -1 := by
  have h : (A : R)^2 * delta A = - (A : R)^4 - 1 := by
    calc
      _ = - (A : R)^4 - ((A : R) * ↑(A⁻¹))^2 := by unfold delta; ring
      _ = _ := by rw [Units.mul_inv, one_pow]
  rw [hδ, mul_zero] at h
  exact neg_eq_iff_eq_neg.mp (sub_eq_zero.mp h.symm)

theorem parameter_power_eighth (n : ℤ) : (↑(A ^ n) : R)^8 = 1 := by
  have h8 : A ^ (8 : ℤ) = 1 := by
    apply Units.ext
    rw [show (8 : ℤ) = ((4 * 2 : ℕ) : ℤ) by decide, zpow_natCast,
      Units.val_pow_eq_pow_val, pow_mul, parameter_fourth A hδ]
    simp
  rw [← Units.val_pow_eq_pow_val, ← zpow_natCast, ← zpow_mul, zpow_mul']
  rw [show ((8 : ℕ) : ℤ) = 8 by decide, h8, one_zpow, Units.val_one]

theorem tr_braid_eighth (n : ℤ) : tr (braid A n)^8 = (n : R)^8 := by
  have h := congrArg (fun y : R => y^8) (tr_braid_delta_zero A hδ n)
  rw [mul_pow, mul_pow, parameter_power_eighth A hδ, mul_one] at h
  have h₂ : ((A : R)^2)^8 = 1 := by
    rw [← Units.val_pow_eq_pow_val, ← zpow_natCast]
    exact parameter_power_eighth A hδ _
  rwa [h₂, mul_one] at h

/-- In characteristic zero, a trace equal to any signed power of A forces
the two-strand exponent to have absolute value one. -/
theorem abs_eq_one_of_trace_monomial [CharZero R] (n k : ℤ)
    (h : tr (braid A n) = (↑(A ^ k) : R) ∨ tr (braid A n) = - (↑(A ^ k) : R)) :
    n.natAbs = 1 := by
  have he : (n : R)^8 = 1 := by
    rw [← tr_braid_eighth A hδ n]
    rcases h with h | h
    · rw [h, parameter_power_eighth A hδ]
    · rw [h, show (8 : ℕ) = 2 * 4 by decide, pow_mul, neg_sq, ← pow_mul]
      exact parameter_power_eighth A hδ _
  have hz : n^8 = (1 : ℤ) := by
    apply Int.cast_injective (α := R)
    rw [Int.cast_pow, Int.cast_one, he]
  apply (Nat.pow_left_inj (n := 8) (by decide)).mp
  rw [← Int.natAbs_pow, hz, one_pow]
  rfl

/-- Exact signed-monomial test in the special fibre. -/
theorem trace_monomial_iff [CharZero R] (n : ℤ) :
    (∃ k : ℤ, tr (braid A n) = (↑(A ^ k) : R) ∨
      tr (braid A n) = - (↑(A ^ k) : R)) ↔ n.natAbs = 1 := by
  constructor
  · rintro ⟨k,h⟩
    exact abs_eq_one_of_trace_monomial A hδ n k h
  · intro hn
    have ho := Int.natAbs_eq n
    rw [hn, Nat.cast_one] at ho
    rcases ho with rfl | rfl
    · refine ⟨↑(3 : ℕ), Or.inr ?_⟩
      rw [braid_one, tr_positive, zpow_natCast, Units.val_pow_eq_pow_val]
    · refine ⟨-↑(3 : ℕ), Or.inr ?_⟩
      rw [braid_neg_one, tr_negative, zpow_neg, zpow_natCast, ← inv_pow,
        Units.val_pow_eq_pow_val]

end Degenerate

#print axioms braid_zero
#print axioms braid_one
#print axioms braid_neg_one
#print axioms braid_add
#print axioms braid_succ
#print axioms braid_pred
#print axioms braid_re
#print axioms braid_im_succ
#print axioms braid_im_pred
#print axioms turn_braid
#print axioms delta_tr_braid
#print axioms tr_braid_delta_zero
#print axioms pair_braid_delta_zero
#print axioms parameter_fourth
#print axioms parameter_power_eighth
#print axioms tr_braid_eighth
#print axioms abs_eq_one_of_trace_monomial
#print axioms trace_monomial_iff

end Jones.TL₂
