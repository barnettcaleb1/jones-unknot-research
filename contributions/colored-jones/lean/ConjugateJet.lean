import Mathlib.Tactic.NoncommRing
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset

/-!
# Realizing a vanishing derivative by a product of conjugates

The cable and braid representations, characteristic polynomial and its
integral lift are supplied in the manuscript. This calculation takes place
in a noncommutative ring, for instance after truncation at twice the
required order. Signed letters include inverses.
-/
namespace Jones.ConjugateJet
variable {R ι : Type*} [Ring R]

theorem transport {B D S : R} (step : B * D = D * S) (j : ℕ) :
    B ^ j * D = D * S ^ j := by
  induction j with
  | zero => simp
  | succ j ih => rw [pow_succ', mul_assoc, ih, ← mul_assoc, step, mul_assoc, ← pow_succ']

/-- Expand the scalar-polynomial coefficients into monomials.
The side on which D occurs matters since W need not commute with B. -/
theorem substitute (s : Finset ι) (a b : ι → ℕ) (c : ι → ℤ) {B D S W : R}
    (step : B * D = D * S)
    (ann : ∑ i ∈ s, c i • (S ^ a i * W ^ b i) = 0) :
    ∑ i ∈ s, c i • (B ^ a i * D * W ^ b i) = 0 := by
  rw [← mul_zero D, ← ann, Finset.mul_sum]
  exact Finset.sum_congr rfl fun i _ => by
    rw [transport step, mul_assoc, zsmul_eq_mul, zsmul_eq_mul, ← mul_assoc,
        (Int.cast_commute _ D).eq, mul_assoc]

def letter (ε v : R) (positive : Bool) := if positive then 1 + ε * v else 1 - ε * v

def linear (v : R) (positive : Bool) := if positive then v else -v

variable (ε : R) (central : ∀ x, x * ε = ε * x) (sq : ε * ε = 0)
include central sq

theorem first_product (x y : R) :
    (1 + ε * x) * (1 + ε * y) = 1 + ε * (x + y) := by
  have h : ε * x * (ε * y) = 0 := by
    rw [← mul_assoc, mul_assoc ε x, central x, ← mul_assoc, sq, zero_mul, zero_mul]
  rw [mul_add, mul_one, add_mul 1, one_mul, h, add_zero, mul_add, add_assoc]

theorem inverse_letter (x : R) :
    letter ε x true * letter ε x false = 1 ∧ letter ε x false * letter ε x true = 1 := by
  constructor
  · simpa [letter, sub_eq_add_neg] using first_product ε central sq x (-x)
  · simpa [letter, sub_eq_add_neg] using first_product ε central sq (-x) x

theorem product (g : ι → R) (p : ι → Bool) (w : List ι) :
    (w.map (fun i => letter ε (g i) (p i))).prod =
      1 + ε * (w.map (fun i => linear (g i) (p i))).sum := by
  induction w with
  | nil => simp
  | cons i w ih =>
    rw [List.map_cons, List.prod_cons, ih, List.map_cons, List.sum_cons]
    have hx : letter ε (g i) (p i) = 1 + ε * linear (g i) (p i) := by
      cases p i <;> simp [letter, linear, sub_eq_add_neg]
    rw [hx, first_product ε central sq]

/-- At doubled precision the word is exactly the identity. -/
theorem double_order (g : ι → R) (p : ι → Bool) (w : List ι)
    (ann : (w.map (fun i => linear (g i) (p i))).sum = 0) :
    (w.map (fun i => letter ε (g i) (p i))).prod = 1 := by
  rw [product ε central sq, ann, mul_zero, add_zero]

#print axioms transport
#print axioms substitute
#print axioms first_product
#print axioms inverse_letter
#print axioms product
#print axioms double_order
end Jones.ConjugateJet
