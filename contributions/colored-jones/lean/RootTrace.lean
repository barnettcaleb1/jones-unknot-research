import Mathlib.RingTheory.RootsOfUnity.PrimitiveRoots
import Mathlib.Tactic.Ring

/-!
# A first-order recurrence and the two root sums in genus one

The recurrence and the symmetric coefficient bound are inputs. The highest
paired coefficient, denoted a, is the last Habiro coefficient in the paper.
-/
namespace Jones.RootTrace
open Finset

theorem blocks {R : Type*} [CommRing R] {p : ℕ} {f : ℕ → R} {c : R}
    (hf : ∀ j, f (j+p) + c * f j = 0) (n k : ℕ) :
    f (n + k*p) = f n * (-c)^k := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [Nat.succ_mul, ← add_assoc, eq_neg_of_add_eq_zero_left (hf _), ih, pow_succ]
    ring

variable {K : Type*} [Field K] {p : ℕ} {ζ : K}

theorem lower_sum (hζ : IsPrimitiveRoot ζ p) (j : ℕ) (hj : 0 < j)
    (hlt : j < p) (x : K) :
    ∑ i ∈ range p, (x * ζ^i)^j = 0 := by
  have hn := hζ.pow_ne_one_of_pos_of_lt hj.ne' hlt
  have hz : (ζ^j)^p = 1 := by rw [← pow_mul, mul_comm, pow_mul, hζ.pow_eq_one, one_pow]
  have hs : ∑ i ∈ range p, (ζ^j)^i = 0 := by
    apply (mul_eq_zero.mp ?_).resolve_left (sub_ne_zero.mpr hn)
    rw [mul_geom_sum, hz, sub_self]
  simp_rw [mul_pow, pow_right_comm ζ _ j]
  rw [← mul_sum, hs, mul_zero]

theorem edge_sum (hζ : IsPrimitiveRoot ζ p) (x : K) :
    ∑ i ∈ range p, (x * ζ^i)^p = (p : K) * x^p := by
  simp_rw [mul_pow, pow_right_comm ζ _ p, hζ.pow_eq_one, one_pow, mul_one]
  simp

def weighted (p : ℕ) (b a : K) (u : ℕ → K) (z : K) : K :=
  b + (∑ j ∈ range (p-1), u j * (z^(j+1) + (z⁻¹)^(j+1))) +
    a * (z^p + (z⁻¹)^p)

theorem trace (hζ : IsPrimitiveRoot ζ p) (b a : K) (u : ℕ → K) (x : K) :
    ∑ i ∈ range p, weighted p b a u (x * ζ^i) =
      (p : K) * (b + a * (x^p + (x^p)⁻¹)) := by
  have hm : ∑ i ∈ range p, (∑ j ∈ range (p-1),
      u j * ((x * ζ^i)^(j+1) + ((x * ζ^i)⁻¹)^(j+1))) = 0 := by
    rw [sum_comm]
    apply sum_eq_zero
    intro j hj
    have ht := mem_range.mp hj
    simp_rw [mul_inv, ← inv_pow]
    rw [← mul_sum, sum_add_distrib, lower_sum hζ _ (by omega) (by omega),
      lower_sum hζ.inv _ (by omega) (by omega), add_zero, mul_zero]
  unfold weighted
  rw [sum_add_distrib, sum_add_distrib, hm, ← mul_sum, sum_add_distrib, edge_sum hζ]
  simp_rw [mul_inv, ← inv_pow]
  rw [edge_sum hζ.inv, inv_pow, sum_const, card_range, nsmul_eq_mul]
  ring

theorem comparison (hζ : IsPrimitiveRoot ζ p) (b a : K) (u : ℕ → K) (x : K)
    (hx : x^p + (x^p)⁻¹ - 2 ≠ 0) :
    (∑ i ∈ range p, weighted p b a u (x * ζ^i)) / (x^p + (x^p)⁻¹ - 2) =
    (∑ i ∈ range p, weighted p b a u (1 * ζ^i)) / (x^p + (x^p)⁻¹ - 2) +
    (p : K) * a := by
  rw [trace hζ,trace hζ,one_pow,inv_one]
  rw [← sub_eq_iff_eq_add' , ← sub_div, div_eq_iff hx]
  ring

#print axioms blocks
#print axioms lower_sum
#print axioms edge_sum
#print axioms trace
#print axioms comparison
end Jones.RootTrace
