import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Abel

/-! Integrate a family of face restrictions on possibly disconnected graphs. -/
namespace Jones.PlaneRigidity

variable {ι V E A : Type*} [AddCommGroup A]

structure Paths (V A : Type*) [AddCommGroup A] where
  rel : V → V → A → Prop
  nil : ∀ x, rel x x 0
  rev : ∀ {x y a}, rel x y a → rel y x (-a)
  join : ∀ {x y z a b}, rel x y a → rel y z b → rel x z (a + b)
  period : ∀ {x a}, rel x x a → a = 0

theorem path_integral (P : Paths V A) :
    ∃ g : V → A, ∀ x y a, P.rel x y a → g y = g x + a := by
  let s : Setoid V := {
    r := fun x y => ∃ a, P.rel x y a
    iseqv := {
      refl := fun x => ⟨0, P.nil x⟩
      symm := by
        rintro _ _ ⟨a, h⟩
        exact ⟨-a, P.rev h⟩
      trans := by
        rintro _ _ _ ⟨a, h⟩ ⟨b, h'⟩
        exact ⟨a + b, P.join h h'⟩
    }
  }
  let o (x : V) := (Quotient.mk s x).out
  have runs (x : V) : ∃ a, P.rel (o x) x a := by
    exact Quotient.exact (Quotient.out_eq (Quotient.mk s x))
  choose g hg using runs
  refine ⟨g, fun x y a h => ?_⟩
  have he : Quotient.mk s x = Quotient.mk s y := Quotient.sound ⟨a, h⟩
  have e : o x = o y := congrArg Quotient.out he
  have p := P.join (hg x) h
  rw [e] at p
  apply sub_eq_zero.mp
  rw [sub_eq_add_neg]
  exact P.period (P.join (hg y) (P.rev p))

/-- The sum is over the normalized face potential of a test flow.
Only edges avoiding the corresponding face need to be usable. -/
theorem face_integral {L : Type*}
    (P : ι → Paths V A) (w z : E → V)
    (test : E → L → Prop) (faces : L → Finset ι)
    (f : E → L → A) (row : E → ι → A)
    (expand : ∀ e v, test e v → f e v = ∑ i ∈ faces v, row e i)
    (usable : ∀ e v, test e v → ∀ i ∈ faces v, (P i).rel (w e) (z e) (row e i)) :
    ∃ g : V → ι → A, ∀ e v, test e v →
      f e v = (∑ i ∈ faces v, g (z e) i) - ∑ i ∈ faces v, g (w e) i := by
  choose h hh using fun i => path_integral (P i)
  refine ⟨fun x i => h i x, fun e v ev => ?_⟩
  rw [expand e v ev, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl (fun i hi => ?_)
  change row e i = h i (z e) - h i (w e)
  rw [hh i _ _ _ (usable e v ev i hi)]
  abel

end Jones.PlaneRigidity

#print axioms Jones.PlaneRigidity.path_integral
#print axioms Jones.PlaneRigidity.face_integral
