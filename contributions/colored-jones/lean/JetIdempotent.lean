import Mathlib.Algebra.Group.Hom.End
import Mathlib.RingTheory.Nilpotent.Basic
import Mathlib.Tactic.NoncommRing
import Mathlib.Tactic.NormNum

/-!
# Nilpotent inner commutators and idempotents

The ambient ring is associative and unital, with no commutativity or
characteristic hypothesis. Nilpotence of the commutator at the idempotent
itself suffices for centrality. The optional lifting result uses the
explicit correction `3a² - 2a³` and squares the idempotence discrepancy.
-/
namespace Jones.JetIdempotent

variable {R S : Type*} [Ring R] [Ring S]

def ad (s : R) : AddMonoid.End R where
  toFun r := s * r - r * s
  map_zero' := by simp
  map_add' a b := by noncomm_ring

@[simp] theorem ad_apply (s r : R) : ad s r = s * r - r * s := rfl

/-- A fixed vector is fixed by every power of an additive endomorphism. -/
theorem pow_apply_fixed (f : AddMonoid.End R) (x : R) (hx : f x = x) (n : ℕ) :
    (f ^ n) x = x := by
  induction n with
  | zero => rfl
  | succ n ih =>
      rw [pow_succ]
      change (f ^ n) (f x) = x
      rw [hx, ih]

theorem fixed_eq_zero (f : AddMonoid.End R) (hf : IsNilpotent f)
    (x : R) (hx : f x = x) : x = 0 := by
  obtain ⟨n, hn⟩ := hf
  have h := pow_apply_fixed f x hx n
  rw [hn, AddMonoid.End.zero_apply] at h
  exact h.symm

/-- The eigenvalue minus one is also impossible for a nilpotent map. -/
theorem neg_fixed_eq_zero (f : AddMonoid.End R) (hf : IsNilpotent f)
    (x : R) (hx : f x = -x) : x = 0 := by
  obtain ⟨n, hn⟩ := hf
  have hfix : (f ^ 2) x = x := by
    change f (f x) = x
    rw [hx, map_neg, hx, neg_neg]
  have hnil : IsNilpotent (f ^ 2) := by
    refine ⟨n, ?_⟩
    rw [← pow_mul, Nat.mul_comm 2 n, pow_mul, hn]
    simp
  exact fixed_eq_zero (f ^ 2) hnil x hfix

/-- Peirce's upper off-diagonal corner has commutator eigenvalue one. -/
theorem upper_corner_eigen (e r : R) (he : e * e = e) :
    ad e (e * r * (1 - e)) = e * r * (1 - e) := by
  have he' (x : R) : e * (e * x) = e * x := by rw [← mul_assoc, he]
  unfold ad
  change e * (e * r * (1 - e)) - (e * r * (1 - e)) * e = _
  noncomm_ring [he, he']

/-- The opposite corner has commutator eigenvalue minus one. -/
theorem lower_corner_eigen (e r : R) (he : e * e = e) :
    ad e ((1 - e) * r * e) = -((1 - e) * r * e) := by
  have he' (x : R) : e * (e * x) = e * x := by rw [← mul_assoc, he]
  unfold ad
  change e * ((1 - e) * r * e) - ((1 - e) * r * e) * e = _
  noncomm_ring [he, he']

/-- Only nilpotence of `ad e`, not of every inner commutator, is needed. -/
theorem central_of_ad_nilpotent (e : R) (he : e * e = e)
    (hnil : IsNilpotent (ad e)) : ∀ r : R, e * r = r * e := by
  intro r
  have hu : e * r * (1 - e) = 0 :=
    fixed_eq_zero (ad e) hnil _ (upper_corner_eigen e r he)
  have hl : (1 - e) * r * e = 0 :=
    neg_fixed_eq_zero (ad e) hnil _ (lower_corner_eigen e r he)
  apply sub_eq_zero.mp
  calc
    e * r - r * e = e * r * (1 - e) - (1 - e) * r * e := by noncomm_ring
    _ = 0 := by rw [hu, hl, sub_self]

theorem idempotents_central (hnil : ∀ s : R, IsNilpotent (ad s))
    (e : R) (he : e * e = e) : ∀ r : R, e * r = r * e :=
  central_of_ad_nilpotent e he (hnil e)

theorem idempotents_central_uniform (N : ℕ) (hN : ∀ s : R, (ad s) ^ N = 0)
    (e : R) (he : e * e = e) : ∀ r : R, e * r = r * e :=
  central_of_ad_nilpotent e he ⟨N, hN e⟩

def correct (a : R) : R := 3 * a ^ 2 - 2 * a ^ 3

theorem correct_difference (a : R) :
    correct a - a = (a ^ 2 - a) * (1 - 2 * a) := by
  unfold correct
  noncomm_ring

/-- One correction squares the idempotence discrepancy. -/
theorem correct_discrepancy (a : R) :
    (correct a) ^ 2 - correct a = (a ^ 2 - a) ^ 2 * (4 * (a ^ 2 - a) - 3) := by
  unfold correct
  noncomm_ring

theorem correct_same_image (f : R →+* S) (a : R) (ha : (f a) ^ 2 = f a) :
    f (correct a) = f a := by
  have hd : f (a ^ 2 - a) = 0 := by rw [map_sub, map_pow, ha, sub_self]
  apply sub_eq_zero.mp
  rw [← map_sub, correct_difference, map_mul, hd, zero_mul]

/-- A discrepancy killed by exponent `2n` becomes one killed by exponent `n`. -/
theorem correct_half_exponent (a : R) (n : ℕ) (hn : (a ^ 2 - a) ^ (2 * n) = 0) :
    ((correct a) ^ 2 - correct a) ^ n = 0 := by
  have hc : Commute ((a ^ 2 - a) ^ 2) (4 * (a ^ 2 - a) - 3) := by
    change (a ^ 2 - a) ^ 2 * (4 * (a ^ 2 - a) - 3) =
      (4 * (a ^ 2 - a) - 3) * (a ^ 2 - a) ^ 2
    noncomm_ring
  rw [correct_discrepancy, hc.mul_pow, ← pow_mul, hn, zero_mul]

/-- Repeating the correction lifts an idempotent whenever a power-of-two
exponent kills the discrepancy. -/
theorem lift_power_two (f : R →+* S) (m : ℕ) (a : R)
    (ha : (f a) ^ 2 = f a) (hn : (a ^ 2 - a) ^ (2 ^ m) = 0) :
    ∃ e : R, e ^ 2 = e ∧ f e = f a := by
  induction m generalizing a with
  | zero =>
      refine ⟨a, ?_, rfl⟩
      exact sub_eq_zero.mp (by simpa only [pow_zero, pow_one] using hn)
  | succ m ih =>
      have himage := correct_same_image f a ha
      have hnew : ((correct a) ^ 2 - correct a) ^ (2 ^ m) = 0 :=
        correct_half_exponent a (2 ^ m) (by
          simpa only [pow_succ, Nat.mul_comm] using hn)
      obtain ⟨e, he, hfe⟩ := ih (correct a) (by rw [himage]; exact ha) hnew
      exact ⟨e, he, hfe.trans himage⟩

/-- Explicit polynomial correction proves the usual nilpotent-discrepancy
lifting statement, without assuming the whole kernel of `f` nilpotent. -/
theorem lift_nilpotent_discrepancy (f : R →+* S) (a : R)
    (ha : (f a) ^ 2 = f a) (hn : IsNilpotent (a ^ 2 - a)) :
    ∃ e : R, e ^ 2 = e ∧ f e = f a := by
  obtain ⟨n, hn⟩ := hn
  apply lift_power_two f n a ha
  exact pow_eq_zero_of_le (show n ≤ 2 ^ n from Nat.le_of_lt Nat.lt_two_pow_self) hn

#print axioms central_of_ad_nilpotent
#print axioms idempotents_central
#print axioms idempotents_central_uniform
#print axioms correct_discrepancy
#print axioms correct_half_exponent
#print axioms lift_power_two
#print axioms lift_nilpotent_discrepancy

end Jones.JetIdempotent
