import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring

/-! Two coordinates for the norm obstruction. Geometry and the
local-global principle are proved separately. -/
namespace Jones.TraceForm

variable {K : Type*} [Field K] [CharZero K]

def val (b x y : K) := x^2+b*y^2

def Minus (b d : K) : Prop :=
  ∃ x y z w : K, val b x y - d * val b z w = -1

def Weighted (b d : K) : Prop :=
  ∃ p s r t : K, d = val b p s + val b r t

theorem express {b d : K} (h : Minus b d) : Weighted b d := by
  obtain ⟨x, y, z, w, hn⟩ := h
  by_cases e : val b z w = 0
  · rw [e, mul_zero, sub_zero] at hn
    refine ⟨(d+1)/2, 0, x*((d-1)/2), y*((d-1)/2), ?_⟩
    unfold val at hn ⊢
    linear_combination -((d-1)/2)^2 * hn
  · let a := val b z w
    refine ⟨(x*z-b*y*w)/a, (x*w+y*z)/a, z/a, w/a, ?_⟩
    have ha : a ≠ 0 := e
    unfold val
    field_simp
    unfold val at hn
    unfold a val
    linear_combination -(z^2+b*w^2) * hn

omit [CharZero K] in
theorem reverseAux {b d p s r t : K} (h : d = val b p s + val b r t)
    (he : val b r t ≠ 0) : Minus b d := by
  let a := val b r t
  have ha : a ≠ 0 := he
  refine ⟨(p*r+b*s*t)/a, (s*r-p*t)/a, r/a, t/a, ?_⟩
  unfold val
  field_simp
  unfold val at h
  unfold a val
  linear_combination -(r^2+b*t^2) * h

theorem criterion {b d : K} (hd : d ≠ 0) : Minus b d ↔ Weighted b d := by
  refine ⟨express, ?_⟩
  rintro ⟨p, s, r, t, h⟩
  by_cases he : val b r t = 0
  · rw [add_comm] at h
    apply reverseAux h
    intro hz
    rw [he, hz, add_zero] at h
    exact hd h
  · exact reverseAux h he

#print axioms express
#print axioms reverseAux
#print axioms criterion
end Jones.TraceForm
