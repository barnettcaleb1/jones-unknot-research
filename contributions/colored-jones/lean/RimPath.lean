import Mathlib.Tactic.Ring

/-!
# Specialized edge counts and products of reflections

All generator variables specialize to -1. The word is read from left to
right along the path. In the product of functions the leftmost letter
acts last. No reduction of the list of letters is required.
-/

namespace Jones.RimPath

structure Step (m : ℕ) where
  gen : Fin m
  reverse : Bool

variable {m : ℕ}

/-- The vertex after either traversal has value -s. A reverse traversal
uses the negative of the value at the origin of the positively directed
edge, which is the arrival vertex of the traversal. -/
def edge (i : Fin m) (e : Step m) (s : ℤ) : ℤ :=
  if e.gen = i then (if e.reverse then -(-s) else s) else 0

def path (i : Fin m) : List (Step m) → ℤ → ℤ
  | [], _ => 0
  | e :: w, s => edge i e s + path i w (-s)

def reflect (a x : ℤ) := a - x

theorem involution (a x : ℤ) : reflect a (reflect a x) = x := by
  unfold reflect
  ring

/-- Each generator and its inverse act by the same involution. -/
def act (a : Fin m → ℤ) : List (Step m) → ℤ → ℤ
  | [], x => x
  | e :: w, x => reflect (a e.gen) (act a w x)

def probe (i j : Fin m) : ℤ := if j = i then 1 else 0

theorem coordinate (i : Fin m) (w : List (Step m)) (s : ℤ) :
    path i w s = s * act (probe i) w 0 := by
  induction w generalizing s with
  | nil => simp [path, act]
  | cons e w ih =>
    rw [path, act, ih]
    by_cases h : e.gen = i <;> simp [edge, reflect, probe, h, mul_sub]
    ring

/-- Testing the identity at zero on the m coordinate assignments suffices. -/
theorem vanishing (w : List (Step m)) (h : ∀ a x, act a w x = x) :
    ∀ i, path i w 1 = 0 := by
  intro i
  rw [coordinate, h, mul_zero]

end Jones.RimPath

#print axioms Jones.RimPath.involution
#print axioms Jones.RimPath.coordinate
#print axioms Jones.RimPath.vanishing
