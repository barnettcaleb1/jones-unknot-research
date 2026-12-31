import Mathlib.Algebra.Group.Hom.End
import Mathlib.Tactic.Abel
import Mathlib.Data.Int.Order.Basic

/-! Removing the positive parameter coefficients in a comparison of
two double complexes equipped with additive connections. -/
namespace Jones.ColorSplitting

section Gauge
variable {M : Type*} [AddCommGroup M] (two : ∀ x : M, x+x=0)
include two

/-- r is the reverse saddle, e the sum of the two dots.
The h z² r term on each side is needed. -/
theorem switch (p r e z h : M →+ M)
    (pr : ∀ x, p (r x) = r (p x) + (e x + h x))
    (er : ∀ x, e (r x) = 0) (ez : ∀ x, e (z x) = z (e x))
    (zr : ∀ x, r (z x) = z (r x)) (hr : ∀ x, r (h x) = h (r x))
    (zh : ∀ x, z (h x) = h (z x))
    (pz : ∀ x, p (z x) = z (p x) + h (z (z x))) (x : M) :
    p (x+z (r x)) + z (e (x+z (r x))) =
        (p x+h (z x)) + z (r (p x+h (z x))) := by
  simp only [map_add, pr, er, ez, zr, hr, zh, pz, map_zero, add_zero]
  have he := two (z (e x))
  calc
    _ = (p x + h (z x) + (z (r (p x)) + h (z (z (r x))))) +
          (z (e x) + z (e x)) := by abel
    _ = _ := by rw [he, add_zero]

omit two in
/-- Changing a chain map by a homotopy preserves commutation. -/
theorem correction (a b f k : M →+ M)
    (a2 : ∀ x, a (a x)=0) (b2 : ∀ x, b (b x)=0)
    (chain : ∀ x, a (f x)=f (b x)) (x : M) :
    a (f x + (a (k x)+k (b x))) =
       f (b x) + (a (k (b x)) + k (b (b x))) := by
  simp only [map_add, a2, b2, chain, map_zero, zero_add, add_zero]

theorem topRemoved (a b f k : M →+ M)
    (null : ∀ x, a (k x)+k (b x) = f x) (x : M) :
    f x + (a (k x)+k (b x)) = 0 := by rw [null, two]
end Gauge

section Vertical
variable {M N : Type*} [AddCommGroup M] [AddCommGroup N]
    (u : M →+ M) (v : N →+ N) (f : M →+ N)

theorem source (k : M →+ M)
    (comm : ∀ x, v (f x)= f (u x)) (contract : ∀ x, u (k x)+k (u x)=x)
    (x : M) : v (f (k x)) + f (k (u x)) = f x := by
  rw [comm, ← map_add, contract]

theorem target (k : N →+ N)
    (comm : ∀ x, v (f x)= f (u x)) (contract : ∀ y, v (k y)+k (v y)=y)
    (x : M) : v (k (f x)) + k (f (u x)) = f x := by
  rw [← comm, contract]

end Vertical

section Split
variable {M R : Type*} [AddCommGroup M] [AddCommGroup R]
    (d u : M →+ M) (g : R →+ R) (p : M →+ R)

theorem dualPair (x y : M) (unit : R) (dx : d x = y)
    (dy : d y = 0) (px : p x = 0) (py : p y = unit) :
    (p (d x),p x)=(unit,0) ∧ (p (d y),p y)=(0,unit) := by
  simp [dx, dy, px, py]

theorem horizontal (d2 : ∀ z, d (d z) = 0) (x : M) :
    (p (d (d x)),p (d x)) = (0,p (d x)) := by
  simp [d2]

theorem vertical (comm : ∀ z, d (u z) = u (d z))
    (intertwine : ∀ z, p (u z) = g (p z)) (x : M) :
    (p (d (u x)),p (u x))=(g (p (d x)),g (p x)) := by
  rw [comm, intertwine, intertwine]

/-- The derivative term disappears on the kernel of a contraction. -/
theorem scalarDefect (r s t h : M →+ M)
    (der : ∀ x, t (r x) = r (t x) + s x)
    (rs : ∀ x, h (r x) = r (h x)) (ss : ∀ x, h (s x) = s (h x))
    {x : M} (kerx : h x=0) :
    h (t (r x)) = r (h (t x)) := by
  rw [der, map_add, rs, ss, kerx, map_zero, add_zero]

end Split

theorem levelShift (delta d d' i a m : ℤ)
    (source : a-i=delta-d) (target : (a+m)-i=delta-d') :
    d'=d-m := by omega

theorem disjoint (o d d' m : ℤ)
    (level : d'=d-m) (pos : 0 < m) : d≠o ∨ d'≠o := by omega

end Jones.ColorSplitting

#print axioms Jones.ColorSplitting.switch
#print axioms Jones.ColorSplitting.correction
#print axioms Jones.ColorSplitting.topRemoved
#print axioms Jones.ColorSplitting.source
#print axioms Jones.ColorSplitting.target
#print axioms Jones.ColorSplitting.dualPair
#print axioms Jones.ColorSplitting.horizontal
#print axioms Jones.ColorSplitting.vertical
#print axioms Jones.ColorSplitting.scalarDefect
#print axioms Jones.ColorSplitting.levelShift
#print axioms Jones.ColorSplitting.disjoint
