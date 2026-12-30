import Jones.Shadow.Twist
import Jones.Shadow.Rival

/-!
# Reducing a two-strand braid

Reduce the tail to crossings of one sign. A new first crossing either extends
that row or cancels its first crossing. All moves are relative to the boundary,
so the reduction also works inside the right-hand closure `clasp`.
-/

namespace Shadow
open Diagram

private theorem row_cancel_head (b : Bool) (w : List Bool) :
    Equiv (row (b :: (!b) :: w)) (row w) := by
  have ports : (par wire wire).ins = (row w).ins := by cases w <;> rfl
  exact .trans (.symm (.seq_assoc _ _ _))
    (.trans (.seq (.r2 b) (.refl _)) (.left_unit (.par .wire .wire) ports))

/-- The normal form retains the signed exponent, including the empty row. -/
theorem row_signed_normal_form (w : List Bool) :
    ∃ (b : Bool) (n : ℕ), total w = sign b * (n : ℤ) ∧
      Equiv (row w) (row (List.replicate n b)) := by
  induction w with
  | nil => exact ⟨true, 0, by simp [total], .refl _⟩
  | cons a w ih =>
    obtain ⟨b, n, hn, he⟩ := ih
    have ht : total (a :: w) = sign a + sign b * (n : ℤ) := by
      rw [← hn]
      simp [total]
    have hr : Equiv (row (a :: w)) (row (a :: List.replicate n b)) :=
      .seq (.refl _) he
    cases n with
    | zero => exact ⟨a, 1, by simpa using ht, hr⟩
    | succ n =>
      by_cases h : a = b
      · subst a
        refine ⟨b, n + 2, ?_, ?_⟩
        · rw [ht]; push_cast; ring
        · rw [List.replicate_succ]; exact hr
      · have h' : b = (!a) := by
          cases a <;> cases b <;> first | rfl | exact (h rfl).elim
        subst b
        refine ⟨!a, n, ?_, ?_⟩
        · rw [ht]
          cases a <;> simp [sign]
        · rw [List.replicate_succ] at hr
          exact .trans hr (row_cancel_head a _)

/-- The length of the reduced row is the absolute signed exponent. -/
theorem row_normal_form (w : List Bool) :
    ∃ b : Bool, Equiv (row w) (row (List.replicate (total w).natAbs b)) := by
  obtain ⟨b,n,hn,he⟩ := row_signed_normal_form w
  have len : (total w).natAbs = n := by rw [hn]; cases b <;> simp [sign]
  rw [len]
  exact ⟨b,he⟩

/-- With exponent ±1 the last crossing is removed by a single clasp move. -/
theorem clasp_row_unknot (w : List Bool) (h : (total w).natAbs = 1) :
    Equiv (clasp (row w)) wire := by
  obtain ⟨b,hr⟩ := row_normal_form w
  rw [h] at hr
  have one : Equiv (row w) (cross b) := .trans hr (.trivRight b)
  have hc : Equiv (clasp (row w)) (clasp (cross b)) :=
    .seq (.refl _) (.seq (.par one (.refl _)) (.refl _))
  exact .trans hc (.r1clasp b)

#print axioms row_signed_normal_form
#print axioms row_normal_form
#print axioms clasp_row_unknot
end Shadow
