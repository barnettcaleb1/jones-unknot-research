import Mathlib.Algebra.Ring.Basic
import Mathlib.Tactic.Ring

/-!
# Two channels at each of two disjoint disks

A table has four independent entries before imposing the unknot tests.
The first disk has inputs (1,z) and the second has (L,H). For twists
alone, (L,H) = (1,y). We work over a domain, without division.
The projector expansion, the topology of the single-axis closures,
and the crossing change rule for the Conway coefficient are paper inputs.
-/

namespace Jones.TwoDisks

/-- Signed contribution of two passages when the cut intervals have
algebraic intersections r and 1-r with the first disk. -/
def pair (n ε η r : ℤ) : ℤ := ε * η * (n * r * (1-r))

theorem twoPassages (n : ℤ) : pair n 1 (-1) (-1) = 2*n := by
  unfold pair
  ring

theorem threePassages (n : ℤ) :
    pair n 1 (-1) (-1) + pair n 1 1 0 + pair n (-1) 1 1 = 2*n := by
  unfold pair
  ring

structure Table (R : Type*) where
  ll : R
  hl : R
  lh : R
  hh : R

variable {R : Type*} [CommRing R]

def eval (C : Table R) (z L H : R) : R :=
  (C.ll + z * C.hl) * L + (C.lh + z * C.hh) * H

/-- One nontrivial twist on each axis suffices, in addition to the origin. -/
structure Axes (C : Table R) : Prop where
  origin : eval C 1 1 1 = 1
  first : ∃ x : R, x ≠ 1 ∧ eval C x 1 1 = 1
  second : ∃ y : R, y ≠ 1 ∧ eval C 1 1 y = 1

/-- A nonconstant mixed evaluation. For either geometric word this can
be checked by the Conway coefficient at twist indices (1,1). -/
def Mixed (C : Table R) : Prop := ∃ x y : R, eval C x 1 y ≠ 1

variable [IsDomain R] {C : Table R}

theorem normal (h : Axes C) (z L H : R) :
    eval C z L H = L + (z-1) * C.hh * (H-L) := by
  obtain ⟨x,hx,ex⟩ := h.first
  obtain ⟨y,hy,ey⟩ := h.second
  have h₁ : C.hl + C.hh = 0 := by
    refine (mul_eq_zero.mp (show (x-1)*(C.hl+C.hh) = 0 from ?_)).resolve_left
      (sub_ne_zero.mpr hx)
    calc
      _ = eval C x 1 1 - eval C 1 1 1 := by unfold eval; ring
      _ = 0 := by rw [ex, h.origin, sub_self]
  have h₂ : C.lh + C.hh = 0 := by
    refine (mul_eq_zero.mp (show (y-1)*(C.lh+C.hh) = 0 from ?_)).resolve_left
      (sub_ne_zero.mpr hy)
    calc
      _ = eval C 1 1 y - eval C 1 1 1 := by unfold eval; ring
      _ = 0 := by rw [ey, h.origin, sub_self]
  calc
    _ = L * eval C 1 1 1 + (z-1) * C.hh * (H-L) +
        (z-1)*L*(C.hl+C.hh) + (H-L)*(C.lh+C.hh) := by unfold eval; ring
    _ = _ := by rw [h.origin, h₁, h₂]; ring

theorem high_ne (h : Axes C) (hw : Mixed C) : C.hh ≠ 0 := by
  obtain ⟨x,y,hxy⟩ := hw
  intro hz
  apply hxy
  simp [normal h, hz]

/-- At one nonidentity twist the value returns to its intercept exactly
when the two colors agree. For the null slot use L = 1 and H = J₃. -/
theorem returns (h : Axes C) (hw : Mixed C) {z : R} (hz : z ≠ 1) (L H : R) :
    eval C z L H = L ↔ H = L := by
  rw [normal h, add_eq_left, mul_eq_zero]
  exact (or_iff_right (mul_ne_zero (sub_ne_zero.mpr hz) (high_ne h hw))).trans
    sub_eq_zero

/-- Any two distinct first-disk multipliers recover the low-color test. -/
theorem interpolate (h : Axes C) {z w : R} (hne : z ≠ w) (L H : R) :
    (w-1)*(eval C z L H - 1) = (z-1)*(eval C w L H - 1) ↔ L = 1 := by
  have e : (w-1)*(eval C z L H - 1) - (z-1)*(eval C w L H - 1) =
      (w-z)*(L-1) := by
    rw [normal h, normal h]
    ring
  rw [← sub_eq_zero, e, mul_eq_zero]
  exact (or_iff_right (sub_ne_zero.mpr hne.symm)).trans sub_eq_zero

/-- Take z = X^n. The low color for the winding-one slot is V_K.
This test needs no nonzero mixed coefficient. -/
theorem doubleIndex (h : Axes C) {z : R} (hz : z ≠ 0) (L H : R) :
    eval C (z^2) L H - 1 = (1+z)*(eval C z L H - 1) ↔ L = 1 := by
  have e : eval C (z^2) L H - 1 - (1+z)*(eval C z L H - 1) = -z*(L-1) := by
    rw [normal h, normal h]
    ring
  rw [← sub_eq_zero, e, mul_eq_zero]
  exact (or_iff_right (neg_ne_zero.mpr hz)).trans sub_eq_zero

theorem bothOne (h : Axes C) (hw : Mixed C) {z : R} (hz : z ≠ 0) (hz' : z ≠ 1)
    (L H : R) :
    eval C z L H = 1 ∧ eval C (z^2) L H = 1 ↔ L = 1 ∧ H = 1 := by
  constructor
  · rintro ⟨a,b⟩
    have l := (doubleIndex h hz L H).mp (by rw [a,b,sub_self,mul_zero])
    exact ⟨l, ((returns h hw hz' L H).mp (a.trans l.symm)).trans l⟩
  · rintro ⟨rfl,rfl⟩
    simp [normal h]

#print axioms twoPassages
#print axioms threePassages
#print axioms normal
#print axioms high_ne
#print axioms returns
#print axioms interpolate
#print axioms doubleIndex
#print axioms bothOne

end Jones.TwoDisks
