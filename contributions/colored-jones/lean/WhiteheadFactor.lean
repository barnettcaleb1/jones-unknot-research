import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-!
# Whitehead factorization via a finite q-difference

For values indexed by the points q^a, the nth q-difference means iterating
(f(z)-f(qz))/z. Our input is the product of two normalized geometric generating
functions on that lattice. The identification with the satellite operator and
the positivity proof for the two resulting factors remain separate steps.
-/

namespace Jones.WhiteheadFactor

open Finset

variable {F : Type*} [Field F]

def diff (q : F) (f : ℕ → F) : ℕ → ℕ → F
  | 0, a => f a
  | n+1, a => (diff q f n a - diff q f n (a+1)) / q^a

def gauss (q : F) : ℕ → ℕ → F
  | 0, 0 => 1
  | 0, _+1 => 0
  | _+1, 0 => 1
  | n+1, k+1 => gauss q n k + q^(k+1) * gauss q n (k+1)

lemma gauss_gt {n k : ℕ} (q : F) (h : n < k) : gauss q n k = 0 := by
  induction n generalizing k with
  | zero => cases k with
    | zero => omega
    | succ => rfl
  | succ n ih =>
    cases k with
    | zero => omega
    | succ k => simp [gauss, ih (k := k) (by omega), ih (k := k+1) (by omega)]

lemma gauss_zero (n : ℕ) (q : F) : gauss q n 0 = 1 := by cases n <;> rfl

lemma gauss_split (n : ℕ) (q : F) (w : ℕ → F) :
    ∑ k ∈ range (n+2), gauss q (n+1) k * w k =
      (∑ k ∈ range (n+1), gauss q n k * w (k+1)) +
      (∑ k ∈ range (n+1), gauss q n k * q^k * w k) := by
  rw [sum_range_succ']
  simp only [gauss, add_mul, sum_add_distrib]
  rw [add_assoc]
  congr 1
  have h := sum_range_succ' (fun k => gauss q n k * q^k * w k) (n+1)
  rw [sum_range_succ] at h
  simp only [gauss_gt q (Nat.lt_succ_self n), zero_mul, add_zero, pow_zero,
    mul_one, gauss_zero] at h
  rw [h]
  simp only [mul_comm (q ^ (_ + 1))]

theorem q_leibniz {q : F} (hq : q ≠ 0) (f g : ℕ → F) (n a : ℕ) :
    diff q (fun j => f j * g j) n a =
      ∑ k ∈ range (n+1), gauss q n k * diff q f k a * diff q g (n-k) (a+k) := by
  induction n generalizing a with
  | zero => simp [diff, gauss]
  | succ n ih =>
    simp only [diff, ih, ← sum_sub_distrib, div_eq_mul_inv, sum_mul]
    simp only [mul_assoc]
    rw [gauss_split n q (fun k => diff q f k a * diff q g (n+1-k) (a+k))]
    rw [← sum_add_distrib]
    refine sum_congr rfl fun k hk => ?_
    have hkn := mem_range.mp hk
    rw [show n+1-k = n-k+1 by omega, show n+1-(k+1) = n-k by omega,
      show a+1+k = a+(k+1) by omega, diff, diff, pow_add]
    field_simp
    ring_nf

def poch (q b : F) : ℕ → F
  | 0 => 1
  | n+1 => poch q b n * (1 - b * q^n)

lemma poch_succ (q b : F) (n : ℕ) :
    poch q b (n+1) = poch q b n * (1 - b * q^n) := rfl

lemma poch_ne_zero {q b : F} (hb : ∀ k : ℕ, 1 - b * q^k ≠ 0) (n : ℕ) :
    poch q b n ≠ 0 := by
  induction n with
  | zero => exact one_ne_zero
  | succ n ih => exact mul_ne_zero ih (hb n)

theorem gauss_closed {q : F} (h : ∀ k : ℕ, 1 - q * q^k ≠ 0)
    {n k : ℕ} (hkn : k ≤ n) :
    gauss q n k = poch q q n / (poch q q k * poch q q (n-k)) := by
  induction n generalizing k with
  | zero =>
    have : k = 0 := by omega
    simp [this, gauss, poch]
  | succ n ih =>
    have hp := poch_ne_zero h
    cases k with
    | zero => simp [gauss, show poch q q 0 = 1 from rfl, hp]
    | succ k =>
      by_cases hk : n = k
      · subst k
        rw [gauss, gauss_gt q (Nat.lt_succ_self n), ih (le_refl _)]
        simp [show poch q q 0 = 1 from rfl, hp]
      obtain ⟨a, ha⟩ := Nat.exists_eq_add_of_le (show k+1 ≤ n by omega)
      rw [gauss, ih (show k ≤ n by omega), ih (show k+1 ≤ n by omega),
        show n-k = a+1 by omega, show n-(k+1) = a by omega,
        show n+1-(k+1) = a+1 by omega, poch_succ q q (a), poch_succ q q (k), poch_succ q q (n)]
      have ha' := h a
      have hk' := h k
      field_simp
      rw [ha, pow_add, pow_succ]
      ring_nf

theorem diff_poch {q : F} (hq : q ≠ 0) (c : F) (n a : ℕ) :
    diff q (poch q c) n a = c^n * poch q c a := by
  induction n generalizing a with
  | zero => simp [diff]
  | succ n ih =>
    rw [diff, ih, ih, poch_succ q c (a), pow_succ]
    field_simp
    ring_nf

theorem diff_ratio {q b : F} (hq : q ≠ 0) (hb : ∀ k : ℕ, 1 - b^2 * q^k ≠ 0)
    (n a : ℕ) :
    diff q (fun j => poch q b j / poch q (b^2) j) n a =
      b^n * poch q b n * poch q b a / poch q (b^2) (a+n) := by
  induction n generalizing a with
  | zero => simp [diff, poch]
  | succ n ih =>
    rw [diff, ih, ih, show a+1+n = a+n+1 by omega, show a+(n+1) = a+n+1 by omega,
      poch_succ q (b^2) (a+n), poch_succ q b (a), poch_succ q b (n), pow_succ b n]
    have hp := poch_ne_zero hb (a+n)
    have hp' := hb (a+n)
    field_simp
    rw [pow_add]
    ring_nf

theorem factor_sum {q b : F} (hq : q ≠ 0) (hb : ∀ k : ℕ, 1 - b^2 * q^k ≠ 0)
    (c : F) (M : ℕ) :
    diff q (fun j => poch q b j / poch q (b^2) j * poch q c j) M 0 =
      ∑ k ∈ range (M+1),
        gauss q M k * (b^k * poch q b k / poch q (b^2) k) * (c^(M-k) * poch q c k) := by
  rw [q_leibniz hq (fun j => poch q b j / poch q (b^2) j) (poch q c)]
  simp only [diff_ratio hq hb, diff_poch hq, zero_add, show poch q b 0 = 1 from rfl, mul_one]

lemma poch_shift {q : F} (h : ∀ k : ℕ, 1 - q * q^k ≠ 0) (a k : ℕ) :
    poch q (q^(a+1)) k = poch q q (a+k) / poch q q a := by
  induction k with
  | zero => simp [poch, poch_ne_zero h]
  | succ k ih =>
    rw [poch_succ, ih, ← Nat.add_assoc, poch_succ, pow_succ q a, pow_add]
    ring

def prefactor (q : F) (N s : ℕ) :=
  (1 - q^(2*s+1)) / (1 - q^(N+1)) *
    (poch q q s * poch q q (N+s+1)) /
    (q^(s*(N-s)) * poch q q (N-s) * poch q q (2*s+1))

def left (q : F) (N l : ℕ) :=
  q^((N+1)*(N-l)) * poch q q (N+l+1) / poch q q (N-l)

def right (q : F) (l s : ℕ) :=
  poch q q l / (poch q q (l-s) * poch q q (l+s+1))

lemma factor_term {q : F} (hq : q ≠ 0) (h : ∀ j : ℕ, 1 - q * q^j ≠ 0)
    (N s k : ℕ) (hk : k ≤ N-s) :
    prefactor q N s * (gauss q (N-s) k *
      ((q^(s+1))^k * poch q (q^(s+1)) k / poch q ((q^(s+1))^2) k) *
      ((q^(N+s+2))^(N-s-k) * poch q (q^(N+s+2)) k)) =
      q^(N-s) * (1 - q^(2*s+1)) / (1 - q^(N+1)) *
      (left q N (s+k) * right q (s+k) s) := by
  have hp := poch_ne_zero h
  have hn : 1 - q^(N+1) ≠ 0 := by rw [pow_succ']; exact h N
  have hpow : (q^(s+1))^k * (q^(N+s+2))^(N-s-k) =
      q^(s*(N-s)) * (q^(N-s) * q^((N+1)*(N-s-k))) := by
    rw [← pow_mul, ← pow_mul, ← pow_add, ← pow_add, ← pow_add]
    congr 1
    have hh := Nat.add_sub_of_le hk
    calc
      _ = s * (k + (N-s-k)) + (k + (N-s-k) + (N+1)*(N-s-k)) := by ring
      _ = _ := by rw [hh]
  unfold prefactor left right
  rw [gauss_closed h hk, ← pow_mul q (s+1) 2, show (s+1)*2 = 2*s+1+1 by omega,
    poch_shift h, poch_shift h, poch_shift h,
    show N+s+1+k = N+(s+k)+1 by omega, show 2*s+1+k = s+k+s+1 by omega,
    show s+k-s = k by omega, show N-(s+k) = N-s-k by omega]
  field_simp [hp, show 1 - q^(2*s+1) ≠ 0 by rw [pow_succ']; exact h _]
  rw [hpow, mul_assoc]

/-- Put N=n−1, with s between 0 and N. The matrix entry admits two
lower triangular factors after extracting a positive row and column gauge. -/
theorem matrix_factor {q : F} (hq : q ≠ 0) (h : ∀ j : ℕ, 1 - q * q^j ≠ 0)
    (N s : ℕ) :
    prefactor q N s *
      diff q (fun j => poch q (q^(s+1)) j / poch q ((q^(s+1))^2) j *
        poch q (q^(N+s+2)) j) (N-s) 0 =
      q^(N-s) * (1 - q^(2*s+1)) / (1 - q^(N+1)) *
        ∑ k ∈ range (N-s+1), left q N (s+k) * right q (s+k) s := by
  have hb : ∀ k : ℕ, 1 - (q^(s+1))^2 * q^k ≠ 0 := by
    intro k
    rw [← pow_mul, ← pow_add, show (s+1)*2+k = s+s+1+k+1 by omega, pow_succ']
    exact h _
  rw [factor_sum hq hb, mul_sum, mul_sum]
  exact sum_congr rfl fun k hk => factor_term hq h N s k (Nat.le_of_lt_succ (mem_range.mp hk))

end Jones.WhiteheadFactor

#print axioms Jones.WhiteheadFactor.q_leibniz
#print axioms Jones.WhiteheadFactor.gauss_closed
#print axioms Jones.WhiteheadFactor.matrix_factor
