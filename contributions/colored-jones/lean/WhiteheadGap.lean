import Mathlib.Algebra.GroupWithZero.Units.Fintype
import Mathlib.Data.Fintype.Pi
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Field.Basic
import Mathlib.GroupTheory.OrderOfElement

/-!
# A missing odd color in a triangular Whitehead sum

The formula for the transform, the diagonal coefficient and the
existence of suitable inputs are hypotheses from the paper.
The calculation includes m = 0 and m = 1.
-/
namespace Jones.WhiteheadGap
open Finset

variable {F : Type*} {m : ℕ}

section
variable [CommRing F]

def S (u v : ℕ → F) (j : ℕ) : F := u j * v j

def W (a : ℕ → ℕ → F) (s : ℕ → F) (n : ℕ) : F :=
  1 + ∑ i ∈ range n, a n i * (s (2 * i + 1) - 1)

end

section
variable [Field F]

theorem gap (a : ℕ → ℕ → F) (u v : ℕ → F)
    (low : ∀ i < m, S u v (2 * i + 1) = 1)
    (last : u (2 * m + 1) = 0) (diag : a (m + 1) m ≠ 0) :
    (∀ n ≤ m, W a (S u v) n = 1) ∧
    W a (S u v) (m + 1) = 1 - a (m + 1) m ∧ W a (S u v) (m + 1) ≠ 1 := by
  have vanish (n r : ℕ) (hr : r ≤ m) :
      ∑ i ∈ range r, a n i * (S u v (2 * i + 1) - 1) = 0 := by
    apply sum_eq_zero
    intro i hi
    rw [low i ((mem_range.mp hi).trans_le hr), sub_self, mul_zero]
  have endval : W a (S u v) (m + 1) = 1 - a (m + 1) m := by
    rw [W, sum_range_succ, vanish _ _ le_rfl, zero_add, S, last, zero_mul,
      zero_sub, mul_neg, mul_one, sub_eq_add_neg]
  refine ⟨fun n hn => ?_, endval, ?_⟩
  · rw [W, vanish _ _ hn, add_zero]
  · rw [endval, Ne, sub_eq_self]
    exact diag

/-- Additional multiplicative observations can be kept simultaneously.
Bundle exact targets such as classes modulo a finite-type filtration
and characteristic-zero evaluations into T, and finite tests into R.
The first factor is invisible to T, and has unit finite tests and nonzero lower
colors. A single positive power makes every such finite value one.
The comparison factor y need only have the stipulated lower colors. -/
theorem simultaneous [Finite F] {K T R : Type*} [Monoid K] [Monoid T]
    [Monoid R] [Finite R] (target : K →* T) (test : K →* R)
    (J : ℕ → K →* F) (a : ℕ → ℕ → F) (x y : K)
    (exactX : target x = 1) (unitX : IsUnit (test x))
    (lowX : ∀ i < m, J (2 * i + 1) x ≠ 0)
    (lowY : ∀ i < m, J (2 * i + 1) y = 1)
    (last : J (2 * m + 1) x = 0) (diag : a (m + 1) m ≠ 0) :
    ∃ r : ℕ, 0 < r ∧
      let z := x ^ r * y
      target z = target y ∧ test z = test y ∧
      (∀ n ≤ m, W a (fun j => J j z) n = 1) ∧
      W a (fun j => J j z) (m + 1) = 1 - a (m + 1) m ∧
      W a (fun j => J j z) (m + 1) ≠ 1 := by
  let tuple : (Fin m → Fˣ) × Rˣ :=
    (fun i => Units.mk0 (J (2 * i.val + 1) x) (lowX i.val i.isLt), unitX.unit)
  obtain ⟨r, hr, h⟩ := (isOfFinOrder_of_finite tuple).exists_pow_eq_one
  refine ⟨r, hr, ?_⟩
  dsimp only
  have tr := congrArg (fun z : (Fin m → Fˣ) × Rˣ => (z.2 : R)) h
  have rt : test x ^ r = 1 := by simpa [tuple] using tr
  rw [map_mul, map_pow, exactX, one_pow, one_mul, map_mul, map_pow, rt, one_mul]
  refine ⟨rfl, rfl, ?_⟩
  let u (j : ℕ) := J j x ^ r
  let v (j : ℕ) := J j y
  have eq : (fun j => J j (x ^ r * y)) = S u v := by
    funext j
    rw [map_mul, map_pow]
    rfl
  rw [eq]
  apply gap a u v _ _ diag
  · intro i hi
    have hpow := congrArg (fun z : (Fin m → Fˣ) × Rˣ => (z.1 ⟨i, hi⟩ : F)) h
    have hcolor : J (2 * i + 1) x ^ r = 1 := by simpa [tuple] using hpow
    simp [S, u, v, hcolor, lowY i hi]
  · exact (congrArg (· ^ r) last).trans (zero_pow hr.ne')

#print axioms gap
#print axioms simultaneous
end

variable [CommRing F]

/-- Output n depends only on odd inputs up to 2*n-1. -/
theorem agree (a : ℕ → ℕ → F) (s t : ℕ → F) {n : ℕ}
    (same : ∀ i < n, s (2 * i + 1) = t (2 * i + 1)) :
    W a s n = W a t n := by
  unfold W
  refine congrArg (1 + ·) (sum_congr rfl ?_)
  intro i hi
  rw [same i (mem_range.mp hi)]

/-- Choose one new odd input as a product with second factor one.
Every other input is unchanged, including those above the new row.
Over a ring such as ℤ/p^eℤ, the diagonal must be a unit for this step. -/
theorem affine (a : ℕ → ℕ → F) (s : ℕ → F)
    (diag : IsUnit (a (m + 1) m)) (y : F) :
    ∃ x : F, let t := Function.update s (2 * m + 1) (x * 1)
      (∀ n ≤ m, W a t n = W a s n) ∧ W a t (m + 1) = y := by
  let h := 1 + ∑ i ∈ range m, a (m + 1) i * (s (2 * i + 1) - 1)
  obtain ⟨b, hb⟩ := diag.exists_right_inv
  let x := b * (y - h) + 1
  let t := Function.update s (2 * m + 1) (x * 1)
  have low (i : ℕ) (hi : i < m) : t (2 * i + 1) = s (2 * i + 1) :=
    Function.update_of_ne (by omega) _ _
  refine ⟨x, fun n hn => agree a t s (fun i hi => low i (hi.trans_le hn)), ?_⟩
  have partial_eq :
      ∑ i ∈ range m, a (m + 1) i * (t (2 * i + 1) - 1) =
      ∑ i ∈ range m, a (m + 1) i * (s (2 * i + 1) - 1) := by
    refine sum_congr rfl ?_
    intro i hi
    rw [low i (mem_range.mp hi)]
  change W a t (m + 1) = y
  rw [W, sum_range_succ, partial_eq, ← add_assoc]
  change h + a (m + 1) m * (t (2 * m + 1) - 1) = y
  rw [show t (2 * m + 1) = x * 1 from Function.update_self _ _ _, mul_one,
    show x - 1 = b * (y - h) from add_sub_cancel_right _ _,
    ← mul_assoc, hb, one_mul, add_sub_cancel]

/-- When actual inputs can realize the required pair of values, all
extra conditions encoded by P can be imposed at the same time. Only
the lower products, and no higher input values, need to be controlled. -/
theorem lift_target {K : Type*} (P : K → Prop) (u v : K → ℕ → F)
    (a : ℕ → ℕ → F) (s : ℕ → F) (diag : IsUnit (a (m + 1) m))
    (supply : ∀ x : F, ∃ k, P k ∧
      (∀ i < m, S (u k) (v k) (2 * i + 1) = s (2 * i + 1)) ∧
      u k (2 * m + 1) = x ∧ v k (2 * m + 1) = 1) (y : F) :
    ∃ k, P k ∧ (∀ n ≤ m, W a (S (u k) (v k)) n = W a s n) ∧
      W a (S (u k) (v k)) (m + 1) = y := by
  obtain ⟨x, _, hit⟩ := affine a s diag y
  obtain ⟨k, hk, low, hu, hv⟩ := supply x
  refine ⟨k, hk, fun n hn => agree a _ s (fun i hi => low i (hi.trans_le hn)), ?_⟩
  refine Eq.trans (agree a _ _ ?_) hit
  intro i hi
  rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ hi) with h | rfl
  · rw [low i h, Function.update_of_ne (by omega)]
  · rw [Function.update_self, S, hu, hv]

#print axioms agree
#print axioms affine
#print axioms lift_target
end Jones.WhiteheadGap
