import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Data.Nat.Factorization.Induction

/-!
# Common divisors of indices with nonzero Euler moments

Only the Fermat congruences are needed once one positive-index
moment is nonzero. The weighted power sum can have negative integer
exponents and coefficients.
-/
namespace Jones.EulerGcd

def FermatShifts (M : ℕ → ℤ) : Prop :=
  ∀ p : ℕ, p.Prime → ∀ r : ℕ, 0 < r →
    (M (r+p-1) : ZMod p) = (M r : ZMod p)

variable {M : ℕ → ℤ} {d g : ℕ}

/-- Every prime away from a fixed nonzero moment is one modulo g. -/
theorem prime_one (hM : FermatShifts M) (hd : 0 < d) (hMd : M d ≠ 0)
    (hg : ∀ r : ℕ, 0 < r → M r ≠ 0 → g ∣ r)
    (p : ℕ) (hp : p.Prime) (hpM : ¬ p ∣ (M d).natAbs) :
    (p : ZMod g) = 1 := by
  have hn : M (d+p-1) ≠ 0 := by
    intro hzero
    have hz : (M d : ZMod p) = 0 := by
      rw [← hM p hp d hd, hzero, Int.cast_zero]
    have hdiv := Int.natAbs_dvd_natAbs.mpr ((ZMod.intCast_zmod_eq_zero_iff_dvd _ _).mp hz)
    exact hpM (by simpa using hdiv)
  have hp0 := hp.pos
  have hsub : g ∣ p-1 := by
    simpa only [show d+p-1-d = p-1 by omega] using
      Nat.dvd_sub (hg (d+p-1) (by omega) hn) (hg d hd hMd)
  have hcast := (ZMod.natCast_eq_zero_iff _ _).mpr hsub
  calc
    _ = ((↑((p-1)+1 : ℕ)) : ZMod g) := by rw [Nat.sub_add_cancel hp0]
    _ = 1 := by rw [Nat.cast_add,hcast,Nat.cast_one,zero_add]

private theorem product_one (n : ℕ) (hn : 0 < n)
    (h : ∀ p : ℕ, p.Prime → p ∣ n → (p : ZMod g) = 1) :
    (n : ZMod g) = 1 := by
  induction n using induction_on_primes with
  | zero => omega
  | one => exact Nat.cast_one
  | prime_mul p a hp ih =>
    have ha : 0 < a := Nat.pos_of_ne_zero (fun h₀ ↦ by simp [h₀] at hn)
    have ha₁ : (a : ZMod g) = 1 :=
      ih ha fun q hq hd ↦ h q hq (dvd_trans hd (dvd_mul_left a p))
    rw [Nat.cast_mul,h p hp (dvd_mul_right p a),ha₁,one_mul]

/-- A single nonzero positive moment rules out every common positive divisor
of the nonvanishing indices except 1 and 2. -/
theorem common_dvd_two (hM : FermatShifts M) (hd : 0 < d) (hMd : M d ≠ 0)
    (hpos : 0 < g) (hg : ∀ r : ℕ, 0 < r → M r ≠ 0 → g ∣ r) :
    g ∣ 2 := by
  let N := 4*g*(M d).natAbs - 1
  have hlarge : 4 ≤ 4*g*(M d).natAbs :=
    (Nat.le_mul_of_pos_right 4 hpos).trans
      (Nat.le_mul_of_pos_right _ (Int.natAbs_pos.mpr hMd))
  have hN : N+1 = 4*g*(M d).natAbs := Nat.sub_add_cancel (by omega)
  have hc : (N : ZMod g) = 1 := by
    apply product_one N (by omega)
    intro p hp hpN
    apply prime_one hM hd hMd hg p hp
    intro hpM
    have he : p ∣ N+1 := hN.symm ▸ dvd_trans hpM (dvd_mul_left _ _)
    exact hp.not_dvd_one ((Nat.dvd_add_iff_right hpN).mpr he)
  have hgN : g ∣ N+1 := by
    rw [hN]
    exact dvd_trans (dvd_mul_left _ _) (dvd_mul_right _ _)
  have hz := (ZMod.natCast_eq_zero_iff _ _).mpr hgN
  rw [Nat.cast_add,hc,Nat.cast_one,one_add_one_eq_two] at hz
  exact (ZMod.natCast_eq_zero_iff _ _).mp (by rw [Nat.cast_two]; exact hz)

variable {ι : Type*} [Fintype ι]

def moment (c e : ι → ℤ) (r : ℕ) : ℤ := ∑ i, c i * (e i)^r

theorem moment_shifts (c e : ι → ℤ) : FermatShifts (moment c e) := by
  intro p hp r hr
  let _ : Fact p.Prime := ⟨hp⟩
  unfold moment
  rw [Int.cast_sum, Int.cast_sum]
  apply Finset.sum_congr rfl
  intro i _
  rw [Int.cast_mul,Int.cast_mul,Int.cast_pow,Int.cast_pow,
    show r+p-1 = (r-1)+p by omega, pow_add, ZMod.pow_card,
    ← pow_succ, Nat.sub_add_cancel hr]

theorem moment_common_dvd_two (c e : ι → ℤ) (hd : 0 < d) (hMd : moment c e d ≠ 0)
    (hpos : 0 < g) (hg : ∀ r : ℕ, 0 < r → moment c e r ≠ 0 → g ∣ r) :
    g ∣ 2 :=
  common_dvd_two (moment_shifts c e) hd hMd hpos hg

#print axioms prime_one
#print axioms common_dvd_two
#print axioms moment_shifts
#print axioms moment_common_dvd_two
end Jones.EulerGcd
