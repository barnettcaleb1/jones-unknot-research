import Mathlib.FieldTheory.Finite.Basic
import Mathlib.NumberTheory.Wilson
import Mathlib.Data.Nat.Prime.Factorial

/-!
# The first block of binomial coefficients after clearing a single prime

At degrees p through 2p - 1 the factorial contains precisely one factor
of p. Cancel it over the integers before passing to a field of
characteristic p. The resulting coefficients are the first p ordinary
coefficients multiplied by a - a^p. This rule commutes with convolution
by coefficients regular at p.
-/

namespace Jones.FrobeniusJet

open Polynomial

variable {K : Type*} [Field K]

def falling (a : K) (n : ℕ) : K :=
  ∏ i ∈ Finset.range n, (a - (i : K))

/-- Used only in degrees with factorial nonzero in the field. -/
def binom (a : K) (n : ℕ) : K := falling a n / (n.factorial : K)

/-- Reduction of p times the binomial coefficient, for n < 2p.
Above the first block the division of the factorial by p is in ℕ. -/
def scaled (p : ℕ) (a : K) (n : ℕ) : K :=
  if n < p then (p : K) * binom a n
  else falling a n / (↑(n.factorial / p) : K)

theorem scaled_before_reduction [CharZero K] {p : ℕ} (hp : p.Prime) (a : K) (n : ℕ) :
    scaled p a n = (p : K) * binom a n := by
  unfold scaled
  split
  · rfl
  · rename_i h
    have hd : p ∣ n.factorial := hp.dvd_factorial.mpr (le_of_not_gt h)
    have hn : (n.factorial : K) ≠ 0 := by exact_mod_cast n.factorial_ne_zero
    unfold binom
    symm
    rw [← mul_div_assoc, div_eq_iff hn]
    have hmul : (p : K) * (↑(n.factorial / p) : K) = n.factorial := by
      rw [← Nat.cast_mul, Nat.mul_div_cancel' hd]
    conv_rhs =>
      arg 2
      rw [← hmul]
    rw [mul_left_comm, div_mul_cancel₀]
    exact right_ne_zero_of_mul (hmul.symm ▸ hn)

variable {p j : ℕ} [Fact p.Prime] [CharP K p]

private theorem factorization :
    (X ^ p - X : (ZMod p)[X]) = ∏ i : ZMod p, (X - C i) := by
  have hp := (Fact.out : p.Prime).one_lt
  have hr := FiniteField.roots_X_pow_card_sub_X (ZMod p)
  rw [ZMod.card] at hr
  have hs : (X ^ p - X : (ZMod p)[X]).Splits := by
    rw [splits_iff_card_roots, hr, ← Finset.card_def, Finset.card_univ,
      ZMod.card, FiniteField.X_pow_card_sub_X_natDegree_eq _ hp]
  have hm : (X ^ p - X : (ZMod p)[X]).Monic := by
    apply monic_X_pow_sub
    rw [degree_X]
    exact_mod_cast hp
  rw [hs.eq_prod_roots_of_monic hm, hr]
  rfl

theorem falling_prime (a : K) : falling a p = a ^ p - a := by
  let f := ZMod.castHom (dvd_refl p) K
  have he := congrArg (Polynomial.eval₂ f a) (factorization (p := p))
  simp only [eval₂_finsetProd, eval₂_sub, eval₂_pow, eval₂_X, eval₂_C] at he
  rw [he]
  unfold falling
  refine Finset.prod_bij (fun i _ => (i : ZMod p)) (fun _ _ => Finset.mem_univ _) ?_ ?_ ?_
  · intro i hi j hj hij
    simpa only [ZMod.val_natCast_of_lt (Finset.mem_range.mp hi),
      ZMod.val_natCast_of_lt (Finset.mem_range.mp hj)] using congrArg ZMod.val hij
  · intro b _
    exact ⟨b.val, Finset.mem_range.mpr b.val_lt, ZMod.natCast_zmod_val b⟩
  · intro i _
    rw [map_natCast]

theorem falling_shift (a : K) (n : ℕ) :
    falling a (p+n) = (a ^ p - a) * falling a n := by
  rw [← falling_prime (p := p) a]
  unfold falling
  rw [Finset.prod_range_add]
  simp only [Nat.cast_add, CharP.cast_eq_zero K p, zero_add]

theorem stripped_factorial (n : ℕ) :
    (↑((p+n).factorial / p) : K) = -(n.factorial : K) := by
  have hp : p.Prime := Fact.out
  have hw : ((p-1).factorial : K) = -1 := by
    simpa only [map_natCast, map_neg, map_one] using
      congrArg (ZMod.castHom (dvd_refl p) K) (ZMod.wilsons_lemma p)
  have ht : ((p+1).ascFactorial n : K) = (n.factorial : K) := by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [Nat.ascFactorial_succ, Nat.factorial_succ, Nat.cast_mul, Nat.cast_mul,
        ih]
      simp only [Nat.cast_add, CharP.cast_eq_zero K p, zero_add, Nat.cast_succ]
      rw [add_comm (1 : K)]
  rw [← Nat.factorial_mul_ascFactorial p n, ← Nat.mul_factorial_pred hp.ne_zero,
    Nat.mul_assoc, Nat.mul_div_cancel_left _ hp.pos, Nat.cast_mul, hw, ht, neg_one_mul]

theorem denominator_nonzero (hj : j < p) :
    (↑((p+j).factorial / p) : K) ≠ 0 ∧ (j.factorial : K) ≠ 0 := by
  have hn : (j.factorial : K) ≠ 0 := by
    rw [Ne, CharP.cast_eq_zero_iff K p, (Fact.out : p.Prime).dvd_factorial]
    exact not_le.mpr hj
  rw [stripped_factorial (p := p) (K := K)]
  exact ⟨neg_ne_zero.mpr hn, hn⟩

theorem scaled_shift (a : K) (hj : j < p) :
    scaled p a (p+j) = (a - a ^ p) * binom a j := by
  have hn := (denominator_nonzero (K := K) hj).1
  unfold scaled binom
  rw [ite_eq_right (by omega), div_eq_iff hn, falling_shift (p := p), stripped_factorial (p := p)]
  rw [mul_assoc, mul_neg, div_mul_cancel₀ _ (denominator_nonzero (K := K) hj).2,
    mul_neg, ← neg_mul, neg_sub]

/-- Coefficients of a product in a series variable. -/
def conv (f g : ℕ → K) (n : ℕ) : K :=
  ∑ i ∈ Finset.range (n+1), f i * g (n-i)

theorem convolution (a : K) (f : ℕ → K) (hj : j < p) :
    conv f (scaled p a) (p+j) = (a - a ^ p) * conv f (binom a) j := by
  unfold conv
  rw [← Finset.sum_subset (Finset.range_mono (show j+1 ≤ p+j+1 by omega)) ?_,
    Finset.mul_sum]
  · apply Finset.sum_congr rfl
    intro i hi
    have hi' := Finset.mem_range.mp hi
    rw [show p+j-i = p+(j-i) by omega, scaled_shift a (by omega), mul_left_comm]
  · intro i _ hi
    rw [Finset.mem_range] at hi
    rw [scaled, ite_eq_left (by omega), CharP.cast_eq_zero K p, zero_mul, mul_zero]

#print axioms scaled_before_reduction
#print axioms falling_prime
#print axioms falling_shift
#print axioms stripped_factorial
#print axioms denominator_nonzero
#print axioms scaled_shift
#print axioms convolution

end Jones.FrobeniusJet
