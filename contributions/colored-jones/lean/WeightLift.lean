import Mathlib.Algebra.Group.Hom.Basic
import Mathlib.Algebra.Module.Basic

/-!
# Finite lifting in one homogeneous degree

The target group is the obstruction group before taking homology.
Its subgroups of terms divisible by a given power are modelled by
predicates. The application supplies the polygon obstruction and
the upper grading bound. The second lemma lifts exactness of a
comparison cone across the parameter.
-/
namespace Jones.WeightLift
variable {A B : Type*} [AddCommGroup A] [AddCommGroup B]

theorem finite_lift (d : A →+ B) (deep : ℕ → B → Prop) (same : A → Prop)
    (N : ℕ) (start : ∃ x, same x ∧ deep 1 (d x))
    (edge : ∀ x, same x → deep 1 (d x) → ∃ y, same y ∧ deep 2 (d y))
    (later : ∀ j, 2 ≤ j → ∀ x, same x → deep j (d x) →
      ∃ h, same (x+h) ∧ deep (j+1) (d x + d h))
    (bound : ∀ z, deep (N+2) z → z = 0) :
    ∃ x, same x ∧ d x = 0 := by
  have go : ∀ n : ℕ, ∃ x, same x ∧ deep (n+2) (d x) := by
    intro n
    induction n with
    | zero =>
      obtain ⟨x, hx, he⟩ := start
      exact edge x hx he
    | succ n ih =>
      obtain ⟨x,hx,he⟩ := ih
      obtain ⟨h,h₁,h₂⟩ := later (n+2) (by omega) x hx he
      exact ⟨x+h,h₁,by rw [map_add]; exact h₂⟩
  obtain ⟨x,hx,he⟩ := go N
  exact ⟨x,hx,bound _ he⟩

/-- At each step a cycle is a boundary modulo the parameter.
Injectivity makes its remainder a cycle of higher degree. -/
theorem cone (D T : A →+ A) (sq : ∀ x, D (D x) = 0)
    (dt : ∀ x, D (T x) = T (D x)) (inj : Function.Injective T)
    (row : ℕ → A → Prop)
    (lift : ∀ n x, row (n+1) x → D x = 0 →
        ∃ y z, row n z ∧ x = D y + T z)
    (above : ∀ x, row 0 x → x = 0)
    (n : ℕ) (x : A) (hx : row n x) (cyc : D x = 0) : ∃ y, x = D y := by
  induction n generalizing x with
  | zero => exact ⟨0, (above x hx).trans D.map_zero.symm⟩
  | succ n ih =>
    obtain ⟨y,z,hz,rfl⟩ := lift n x hx cyc
    rw [map_add, sq, zero_add, dt] at cyc
    obtain ⟨w,rfl⟩ := ih z hz (inj (cyc.trans T.map_zero.symm))
    exact ⟨y + T w, by rw [map_add, dt]⟩

#print axioms finite_lift
#print axioms cone
end Jones.WeightLift
