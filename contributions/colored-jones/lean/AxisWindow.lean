import Std

/-!
# Levels crossed by a finite walk and reflection of a bar

The step with index i goes from d i to d (i+1) and has length budget l i.
Only upward movement needs a bound. The application supplies this walk,
the bars and their grading conventions.
-/
namespace Jones.AxisWindow

/-- The first step strictly above r. This also covers a walk which drops
below its initial height before rising. -/
theorem first_crossing (d : Nat → Int) (n : Nat) {r : Int}
    (start : d 0 ≤ r) (finish : r < d n) :
    ∃ i < n, (∀ j ≤ i, d j ≤ r) ∧ r < d (i+1) := by
  induction n using Nat.strongRecOn with
  | ind n go =>
    cases n with
    | zero => omega
    | succ m =>
      by_cases earlier : ∃ a ≤ m, r < d a
      · obtain ⟨a,ha,t⟩ := earlier
        obtain ⟨b,hb,w,z⟩ := go a (by omega) t
        exact ⟨b,by omega,w,z⟩
      · refine ⟨m,by omega,?_,finish⟩
        intro j hj
        have no : ¬ r < d j := fun h => earlier ⟨j,hj,h⟩
        omega

/-- The overshoot index and its complementary exponent both belong
to the bar. The displayed degree uses the complementary exponent. -/
theorem axis_window (d : Nat → Int) (l : Nat → Nat) (n : Nat) (s k r : Int)
    (start : d 0 = 0) (finish : k ≤ d n)
    (step : ∀ i < n, d (i+1) - d i ≤ (l i : Int))
    (low : 0 ≤ r) (high : r < k) :
    ∃ i < n, (∀ a ≤ i, d a ≤ r) ∧ r < d (i+1) ∧
      ∃ j : Nat, (j : Int) = d (i+1) - r - 1 ∧ j < l i ∧
        l i - 1 - j < l i ∧
        (-s - d (i+1) + (l i : Int) - 1) - ((l i - 1 - j : Nat) : Int) =
          -s - r - 1 := by
  obtain ⟨i,hi,prev,up⟩ := first_crossing d n (r := r) (by omega) (by omega)
  have a := prev i (Nat.le_refl _)
  have b := step i hi
  refine ⟨i,hi,prev,up,(d (i+1) - r - 1).toNat,?_⟩
  omega

/-- For a bar u → H^l v, the reversed target has degree -D(u).
Its complementary slot is the negative of the original slot degree. -/
theorem reverse_bar {u v : Int} {l j : Nat}
    (degree : v = u + (l : Int) - 1) (hj : j < l) :
    l - 1 - j < l ∧ l - 1 - (l - 1 - j) = j ∧
    -u - ((l - 1 - j : Nat) : Int) = -(v - (j : Int)) := by
  omega

#print axioms first_crossing
#print axioms axis_window
#print axioms reverse_bar
end Jones.AxisWindow
