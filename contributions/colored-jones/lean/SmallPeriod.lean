import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-! Arithmetic part of the small action obstruction. The inputs encode
the degrees contributed by the prime powers in the torsion formula.
They must be supplied by the field argument. -/
namespace Jones.SmallPeriod

/-- u is the extra factor at 2 and 3. The rational primes 5 and 7 are
encoded by their real cyclotomic degrees b and c. -/
theorem order_bound {u b c : ℕ} (hu : 1 ≤ u) (hb : b = 1 ∨ b = 2)
    (hc : c = 1 ∨ c = 3) (h : u*b*c ≤ 4) :
    24*u*(if b = 2 then 5 else 1)*(if c = 3 then 7 else 1) ≤ 240 := by
  rcases hb with rfl|rfl <;> rcases hc with rfl|rfl <;>
    norm_num at * <;> omega

/-- A nonzero action in the small interval cannot be torsion under the
degree bound. Use the order of the group, not necessarily that of a generator. -/
theorem separate {x : ℝ} (hpos : 0 < x) (hsmall : x ≤ 1 / 264)
    {u b c w : ℕ} (hu : 1 ≤ u) (hb : b = 1 ∨ b = 2)
    (hc : c = 1 ∨ c = 3) (h : u*b*c ≤ 4) (hw : 0 < w)
    (hord : w = 24*u*(if b = 2 then 5 else 1)*(if c = 3 then 7 else 1)) :
    ¬ ∃ z : ℤ, (w : ℝ) * x = z := by
  rintro ⟨z,hz⟩
  have hbound : w ≤ 240 := by rw [hord]; exact order_bound hu hb hc h
  have hle : (w : ℝ) ≤ 240 := by exact_mod_cast hbound
  have hw' : 0 < (w : ℝ) := by exact_mod_cast hw
  have hz' : (0 : ℝ) < z := hz ▸ mul_pos hw' hpos
  have hzi : (0 : ℤ) < z := by exact_mod_cast hz'
  have hz1 : (1 : ℝ) ≤ z := by exact_mod_cast (show (1 : ℤ) ≤ z by omega)
  linarith [mul_le_mul_of_nonneg_right hle hpos.le]

#print axioms order_bound
#print axioms separate
end Jones.SmallPeriod
