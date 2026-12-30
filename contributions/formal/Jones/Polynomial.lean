import Jones.Detection
import Mathlib.Algebra.Polynomial.Laurent

/-!
# The normalized Laurent polynomial of a two-strand braid closure

The exponent is the writhe for the braid orientation. The trace is normalized
to give 1 on a circle, and the positive crossing has curl value -A³.
-/
namespace Jones.TL₂
open Shadow

variable {R S : Type*} [CommRing R] [CommRing S]

def normalized (A : Rˣ) (w : List Bool) : R :=
  ↑(curl A ^ total w) * tr (rowValue A w)

theorem normalized_of_exponent (A : Rˣ) (w : List Bool) (hn : (total w).natAbs = 1) :
    normalized A w = 1 := by
  have h := Int.natAbs_eq (total w)
  rw [hn, Nat.cast_one] at h
  rw [normalized, rowValue_braid]
  rcases h with h | h
  · rw [h, braid_one, tr_positive, zpow_one, curl, Units.val_neg,
      Units.val_pow_eq_pow_val, neg_mul_neg, ← mul_pow, Units.inv_mul, one_pow]
  · rw [h, braid_neg_one, tr_negative, zpow_neg, zpow_one]
    have hc : - (↑(A⁻¹) : R)^3 = ↑(curl A) := by
      rw [curl, Units.val_neg, Units.val_pow_eq_pow_val]
    rw [hc, Units.inv_mul]

theorem map_normalized (f : R →+* S) (A : Rˣ) (B : Sˣ)
    (ha : f A = ↑B) (hb : f (↑A⁻¹) = ↑B⁻¹) (w : List Bool) :
    f (normalized A w) = normalized B w := by
  have hd : f (delta A) = delta B := by simp [delta, ha, hb]
  have hc : Units.map f.toMonoidHom (curl A) = curl B := by
    apply Units.ext
    change f (↑(curl A)) = _
    simp [curl, hb]
  have hp (k : ℤ) : f ↑(curl A ^ k) = ↑(curl B ^ k) := by
    change ((Units.map f.toMonoidHom (curl A ^ k) : Sˣ) : S) = _
    rw [map_zpow, hc]
  have hr (v : List Bool) :
      f (rowValue A v).re = (rowValue B v).re ∧
      f (rowValue A v).im = (rowValue B v).im := by
    induction v with
    | nil => exact ⟨map_one f, map_zero f⟩
    | cons b v ih =>
      cases b <;> simp only [rowValue, List.map_cons, List.prod_cons, Bool.false_eq_true,
        ite_false, ite_true, product, positive, negative, map_add, map_mul, hd, ha, hb] at *
      all_goals rw [ih.1, ih.2]; exact ⟨rfl,rfl⟩
  simp only [normalized, tr_apply, map_mul, map_add, hp, hd, (hr w).1, (hr w).2]

theorem normalized_test [CharZero R] (A : Rˣ) (hδ : delta A = 0) (w : List Bool) :
    normalized A w = 1 ↔ Shadow.Equiv (clasp (row w)) Diagram.wire := by
  rw [clasp_reduction_iff]
  refine ⟨fun h => ?_, normalized_of_exponent A w⟩
  have h8 : curl A ^ (8 : ℤ) = 1 := by
    apply Units.ext
    rw [show (8 : ℤ) = ((2 * 4 : ℕ) : ℤ) by decide, zpow_natCast,
      Units.val_pow_eq_pow_val, curl, Units.val_neg, Units.val_pow_eq_pow_val,
      pow_mul, neg_sq, ← pow_mul, ← pow_mul, show 3 * (2 * 4) = 8 * 3 by decide, pow_mul]
    have hA : (↑A⁻¹ : R)^8 = 1 := by
      simpa using parameter_power_eighth A hδ (-1)
    rw [hA, one_pow, Units.val_one]
  have hc : (↑(curl A ^ total w) : R)^8 = 1 := by
    rw [← Units.val_pow_eq_pow_val, ← zpow_natCast, ← zpow_mul, zpow_mul',
      show ((8 : ℕ) : ℤ) = 8 by decide, h8,
      one_zpow, Units.val_one]
  have he := congrArg (fun y : R => y^8) h
  change normalized A w ^ 8 = (1:R)^8 at he
  rw [normalized, rowValue_braid, mul_pow, hc, one_mul, tr_braid_eighth A hδ, one_pow] at he
  have hz : total w ^ 8 = (1 : ℤ) := by
    apply Int.cast_injective (α := R)
    rw [Int.cast_pow, Int.cast_one, he]
  apply (Nat.pow_left_inj (n := 8) (by decide)).mp
  rw [← Int.natAbs_pow, hz, one_pow]
  rfl

open LaurentPolynomial

noncomputable def variableA : (LaurentPolynomial ℤ)ˣ :=
  ⟨T 1, T (-1), by rw [← T_add, add_neg_cancel, T_zero],
    by rw [← T_add, neg_add_cancel, T_zero]⟩

noncomputable def polynomial (w : List Bool) : LaurentPolynomial ℤ :=
  normalized variableA w

theorem specialize (A : Rˣ) (w : List Bool) :
    eval₂ (Int.castRingHom R) A (polynomial w) = normalized A w := by
  apply map_normalized
  · change eval₂ (Int.castRingHom R) A (T 1) = _
    rw [eval₂_T, zpow_one]
  · change eval₂ (Int.castRingHom R) A (T (-1)) = _
    rw [eval₂_T, zpow_neg, zpow_one]

/-- An eighth root in a tower of two quadratic algebras over ℤ. -/
abbrev Gaussian := QuadraticAlgebra ℤ (-1) 0
def i : Gaussian := ⟨0,1⟩
abbrev Octic := QuadraticAlgebra Gaussian i 0
def eighth : Octicˣ :=
  ⟨⟨0,1⟩, ⟨0,-i⟩, by decide +kernel, by decide +kernel⟩

theorem delta_eighth : delta eighth = 0 := by decide +kernel

/-- No input hypotheses beyond the signed word. -/
theorem polynomial_detection (w : List Bool) :
    polynomial w = 1 ↔ Shadow.Equiv (clasp (row w)) Diagram.wire := by
  constructor
  · intro h
    apply (normalized_test eighth delta_eighth w).mp
    rw [← specialize, h, map_one]
  · intro h
    exact normalized_of_exponent variableA w ((clasp_reduction_iff w).mp h)

#print axioms normalized_of_exponent
#print axioms map_normalized
#print axioms normalized_test
#print axioms specialize
#print axioms delta_eighth
#print axioms polynomial_detection
end Jones.TL₂
