import Mathlib.Data.Int.Order.Basic

/-!
# Missing partners at the ends of a four-row table

Rows A, B, C, D have diagonal indices −3, −2, −1, 0 and supports
{w}, {b,c}, {k,l,x,y}, {p,q,x,y}. All coordinates are quantum
indices a. A Bar-Natan arrow raises height by one, hence raises a
by one more than the increase in diagonal. The predicates below list
the possible partners in either direction. The comparison with knot
Floer homology and the production of the input inequalities are
separate arguments.
-/

namespace Jones.EndpointCuts

def four (u v x y z : ℤ) : Prop := z = u ∨ z = v ∨ z = x ∨ z = y

/-- A possible partner for the slot of index z in B. -/
def partnerB (w b c k l p q x y z : ℤ) : Prop :=
  z - 2 = w ∨ z - 1 = b ∨ z - 1 = c ∨ z + 1 = b ∨ z + 1 = c ∨
    four k l x y (z + 2) ∨ four p q x y (z + 3)

/-- A possible partner for the slot of index z in C. -/
def partnerC (w b c k l p q x y z : ℤ) : Prop :=
  z - 3 = w ∨ z - 2 = b ∨ z - 2 = c ∨
    four k l x y (z - 1) ∨ four k l x y (z + 1) ∨ four p q x y (z + 2)

/-- A possible partner for the slot of index z in D. -/
def partnerD (w b c k l p q x y z : ℤ) : Prop :=
  z - 4 = w ∨ z - 3 = b ∨ z - 3 = c ∨
    four k l x y (z - 2) ∨ four p q x y (z - 1) ∨ four p q x y (z + 1)

/-- The smallest odd index in the top row must receive from B. -/
theorem bottom {w b c k l p q x y : ℤ}
    (hw : w % 2 = 0) (hx : x % 2 = 1) (hy : y % 2 = 1)
    (hxy : x ≤ y) (hkl : k ≤ l) (hpq : p ≤ q)
    (hk : x + 3 ≤ k) (hp : x + 3 ≤ p)
    (hbw : b < w) (hwc : w + 4 ≤ c)
    (supports : ∀ z, four b c p q z ↔ four k l w 0 z)
    (paired : partnerD w b c k l p q x y x) :
    b = 0 ∧ x = 3 ∧ p ≤ w := by
  have hw' := (supports w).mpr (Or.inr (Or.inr (Or.inl rfl)))
  unfold four at hw'
  have hpw : p ≤ w := by omega
  have eq : x - 3 = b := by
    unfold partnerD four at paired
    omega
  have low := (supports b).mp (Or.inl rfl)
  unfold four at low
  omega

/-- After B(0) and one top odd slot at 3 have been spent, every
possible survivor has nominal height at least four. -/
theorem survivor {w c k l p q y s : ℤ}
    (hy : 3 ≤ y) (hk : 6 ≤ k) (hkl : k ≤ l)
    (hp : 6 ≤ p) (hpq : p ≤ q) (hpw : p ≤ w)
    (hwc : w + 4 ≤ c) (hs : s % 2 = 0)
    (slot : s = w + 3 ∨ s = c + 2 ∨ s = k + 1 ∨ s = l + 1 ∨
      s = 4 ∨ s = y + 1 ∨ s = p ∨ s = q ∨ s = y) : 4 ≤ s := by
  omega

/-- When A supplies the only even target, the last slot of the
top row must survive, send, or receive from A. The other condition
records that B(c) must also survive or have a partner. -/
theorem ceiling {w c k l p q y s be : ℤ}
    (hkl : k ≤ l) (hpq : p ≤ q) (hp : 6 ≤ p)
    (hpw : p ≤ w) (hy : 3 ≤ y) (hq : y + 3 ≤ q)
    (hwc : w + 4 ≤ c)
    (supports : ∀ z, four 0 c p q z ↔ four k l w 0 z)
    (hs : 4 ≤ s) (cnt : s = 6 - 2 * be) (src : 1 ≤ be)
    (last : q = s ∨ q < y ∨ q < p ∨ q = w + 4)
    (other : c + 2 = s ∨ partnerB w 0 c k l p q 3 y c) : False := by
  have mem := (supports l).mpr (Or.inr (Or.inl rfl))
  unfold four at mem
  have endpt : q = w + 4 := by omega
  have upper : l ≤ c := by omega
  unfold partnerB four at other
  omega

#print axioms bottom
#print axioms survivor
#print axioms ceiling

end Jones.EndpointCuts
