import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Int.Basic
import Mathlib.RingTheory.Int.Basic
import Mathlib.Tactic.Abel

/-!
# Integral exchange and small elementary divisors

The coefficient equations of the exchange movies are inputs. The last
lemma applies to one entry in a homogeneous basis of elementary pairs.
-/
namespace Jones.OrbitIntegral
open Finset
variable {R : Type*} [Ring R] {ι : Type*} [Fintype ι]

theorem common (d : R) (A C : ι → R) (i : ι)
    (translate : ∑ j, A j = 0)
    (exchange : ∀ j, d * C j - C j * d = A i - A j) :
    d * (∑ j, C j) - (∑ j, C j) * d = Fintype.card ι • A i := by
  rw [mul_sum, sum_mul, ← sum_sub_distrib]
  simp_rw [exchange]
  rw [sum_sub_distrib, translate, sub_zero, sum_const, card_univ]

theorem first_order (d A B C : R) (chain : d * C + B = A + C * d) :
    d * C - C * d = A - B := by
  calc
    _ = (d * C + B) - C * d - B := by abel
    _ = _ := by rw [chain]; abel

theorem boundary (d C A : R) (m : ℕ) (comm : d * C - C * d = m • A)
    (x z : R) (cycle : d * x = m • z) :
    d * (C * x) = m • (A * x + C * z) := by
  have eq := congrArg (fun t => t * x) comm
  rw [sub_mul, mul_assoc, mul_assoc, cycle, mul_smul_comm, smul_mul_assoc] at eq
  rw [nsmul_add, ← eq]
  abel

theorem entry (p n u a b c x y : ℤ) (v : ℕ) (hp : Prime p)
    (fac : n = p^v * u) (cop : ¬ p ∣ u)
    (eq : b * x - y * c = n * a)
    (hb : p^(v+1) ∣ b) (hc : p^(v+1) ∣ c) :
    p ∣ a := by
  have h : p^(v+1) ∣ n * a := by
    rw [← eq]
    exact dvd_sub (dvd_mul_of_dvd_left hb x) (dvd_mul_of_dvd_right hc y)
  rw [pow_succ, fac, mul_assoc (p^v), mul_dvd_mul_iff_left (pow_ne_zero v hp.ne_zero)] at h
  exact (hp.dvd_or_dvd h).resolve_left cop

#print axioms common
#print axioms first_order
#print axioms boundary
#print axioms entry
end Jones.OrbitIntegral
