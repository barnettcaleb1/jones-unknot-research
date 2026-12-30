import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Distant extra pairs at reduced rank eleven

All rows are offsets from the top quartet. When one pair is at
a distant offset e, capacity allows the other centers only at
neighbors of 0 and e. The hypotheses encode necessary conditions
on vertical partners after eliminating the bottom pivot. In
particular the caller excludes the long arrow from X using the
square of the differential.
-/
namespace Jones.DistantPair

def near (e r : ℤ) : Prop := r = 1 ∨ r = -1 ∨ r = e+1 ∨ r = e-1

/-- In a putative second path from Y, the first U exponent is
zero or one. The two corresponding central rows are absent. -/
theorem middle {g z e u v r : ℤ} (hg : 5 ≤ g) (hz : 3 ≤ z)
    (target : e = g-z-1 ∨ e = g+z-1)
    (a : 0 ≤ u) (b : u ≤ 1) (center : g-1+u-v = 0)
    (row : r = u+v-1) (allowed : near e r) : False := by
  unfold near at allowed
  omega

/-- The one additional positive index b has no distant placement.
At most one of the four candidate offsets may be missing. -/
theorem one {b g e : ℤ} (hb : 3 ≤ b) (hg : b^2 = 2*g-1)
    (top : near e (g-1) ∨ near e (g-2))
    (inner : near e (e+b-1) ∨ near e (e-b+1))
    (joint : near e (g-2) ∨ near e (e+b-1)) : False := by
  have bound : b = 3 ∨ b+3 < g := by
    by_cases base : b = 3
    · exact Or.inl base
    · right
      have pos := mul_nonneg (show 0 ≤ b-4 by omega) (show 0 ≤ b+2 by omega)
      linarith
  unfold near at top inner joint
  rcases bound with rfl | bound
  · have h : g = 5 := by norm_num at hg; omega
    omega
  · omega

/-- Spacing for two extra positive indices x and y. -/
theorem spacing {g x y : ℤ} (hy : 1 ≤ y) (gap : 3 ≤ x-y)
    (moment : x^2-y^2 = 2*g-1) :
    x+y+3 ≤ g ∧ x+y ≤ g-y-2 := by
  have pos := mul_nonneg (show 0 ≤ x-y-3 by omega) (show 0 ≤ x+y+1 by omega)
  constructor
  · linarith
  · linarith

/-- If the larger extra pair is distant, neither of its two
positions can use a center. At most one can meet the near pair. -/
theorem larger {g x y e u : ℤ} (hy : 1 ≤ y) (gap : 3 ≤ x-y)
    (moment : x^2-y^2 = 2*g-1) (hu : u = 1 ∨ u = -1)
    (top : near e (g-1) ∨ near e (g-2))
    (inner : near e (e+x-1) ∨ near e (e-x+1) ∨ e-u+1 ≤ x+y)
    (joint : near e (e+x-1) ∨ e < x+y ∨ near e (g-1)) : False := by
  have h := (spacing hy gap moment).1
  unfold near at top inner joint
  omega

/-- If the smaller pair is distant, only Y can land on it. The
negative member of the near pair has no way out, so X and the
positive member would both need partners. -/
theorem smaller {g x y e u : ℤ} (hy : 1 ≤ y) (gap : 3 ≤ x-y)
    (moment : x^2-y^2 = 2*g-1) (hu : u = 1 ∨ u = -1)
    (top : near e (g-1) ∨ near e (g-2) ∨ e = g-y-2 ∨ e = g+y-2)
    (joint : near e (u-x+1) ∨ e-u+1 < x+y ∨ near e (g-1))
    (inner : near e (u-x+1) ∨ near e (u+x-1) ∨ e-u+1 ≤ x+y) : False := by
  obtain ⟨h,h'⟩ := spacing hy gap moment
  unfold near at top joint inner
  omega

#print axioms middle
#print axioms one
#print axioms spacing
#print axioms larger
#print axioms smaller
end Jones.DistantPair
