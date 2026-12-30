import Mathlib.Data.Matrix.Mul
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Ring

/-!
# Rigidity at two components

The graph expansion is on paper. The input to freezing is its successive
coefficient identities, in integral cut coordinates. The matrices of
splits may have more rows than vertices. Include the total row and use
the cuts of one spanning tree to get a left inverse.
-/

namespace Jones.CutRigidity

/-- The connected spanning polynomial of a four-cycle with alternating
edge weights. The formula works over formal power series. -/
theorem opposite {R : Type*} [CommRing R] (x y : R)
    (h : (1+x)*(1+y) = 1) :
    2*x^2*y + 2*x*y^2 + x^2*y^2 = -(x*y)^2 := by
  have e : x+y+x*y = 0 := by
    calc
      _ = (1+x)*(1+y) - 1 := by ring
      _ = 0 := by rw [h, sub_self]
  calc
    _ = 2*x*y*(x+y+x*y) - (x*y)^2 := by ring
    _ = _ := by rw [e, mul_zero, zero_sub]

variable {I J A B : Type*} [Fintype I] [Fintype J] [Fintype A] [Fintype B]

theorem even_sum (c x : I → ℤ) (pos : ∀ i, 0 < c i) (k : ℕ)
    (zero : ∑ i, c i * (x i ^ k)^2 = 0) : ∀ i, x i ^ k = 0 := by
  have h := (Finset.sum_eq_zero_iff_of_nonneg
    (s := Finset.univ) (f := fun i => c i * (x i ^ k)^2)
    (fun i _ => mul_nonneg (pos i).le (sq_nonneg _))).mp zero
  intro i
  have hi := (mul_eq_zero.mp (h i (Finset.mem_univ i))).resolve_left (pos i).ne'
  rw [sq] at hi
  exact (mul_eq_zero.mp hi).elim id id

/-- All split measurements, including a total row on either side.
The input for order four is needed only after the quadratic test. -/
theorem frozen [DecidableEq I] [DecidableEq J]
    (L : Matrix A I ℤ) (R : Matrix B J ℤ)
    (l : Matrix I A ℤ) (r : Matrix J B ℤ)
    (hl : l * L = 1) (hr : r * R = 1)
    (V : Matrix I J ℤ) (s : A) (t : B)
    (p : A ⊕ B → ℤ) (q : A × B → ℤ)
    (hp : ∀ i, 0 < p i) (hq : ∀ j, 0 < q j)
    (first : (L * V * R.transpose) s t = 0)
    (second : (L * V * R.transpose) s t = 0 →
      ∑ i, p i * (Sum.elim (fun a => (L * V * R.transpose) a t)
        (fun b => (L * V * R.transpose) s b) i ^ 1)^2 = 0)
    (fourth : (∀ a, (L * V * R.transpose) a t = 0) →
      (∀ b, (L * V * R.transpose) s b = 0) →
      ∑ j : A × B, q j * ((L * V * R.transpose) j.1 j.2 ^ 2)^2 = 0) :
    V = 0 := by
  let M := L * V * R.transpose
  have e := even_sum p _ hp 1 (second first)
  have col : ∀ a, M a t = 0 := fun a => by
    simpa only [M, Sum.elim_inl, pow_one] using e (.inl a)
  have row : ∀ b, M s b = 0 := fun b => by
    simpa only [M, Sum.elim_inr, pow_one] using e (.inr b)
  have d := even_sum q _ hq 2 (fourth col row)
  have he : L * V * R.transpose = 0 := by
    ext a b
    have hd := d (a,b)
    rw [sq] at hd
    exact (mul_eq_zero.mp hd).elim id id
  calc
    V = l * (L * V * R.transpose) * r.transpose := by
      rw [← Matrix.mul_assoc, ← Matrix.mul_assoc, hl, Matrix.one_mul,
          Matrix.mul_assoc, ← Matrix.transpose_mul, hr, Matrix.transpose_one,
          Matrix.mul_one]
    _ = 0 := by rw [he, Matrix.mul_zero, Matrix.zero_mul]

#print axioms opposite
#print axioms even_sum
#print axioms frozen

end Jones.CutRigidity
