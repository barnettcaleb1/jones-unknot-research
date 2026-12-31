import Mathlib.Algebra.CharP.Lemmas
import Mathlib.Algebra.Group.Hom.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Abel

/-!
Truncation, line correction, and passage to the two leading lifts.
The cube, the homogeneous comparison on all vertices, and the
nonvanishing example are mathematical inputs from the paper.
-/
namespace Jones.FourthTransfer

section Truncation
variable {R : Type*} [CommRing R] [CharP R 2]

def f (s h x : R) := x + s*x^2 + s^2*h*x + s^4*(x^5+h*x^3)
def param (s h : R) := h + s^2*h^2 + s^4*h^3
def delta (h x : R) := x^4 + h*x^2

theorem frob (x y : R) : (x+y)^2 = x^2+y^2 :=
  map_add (frobenius R 2) x y

theorem vanish (x : R) : x + x = 0 := by
  have hz : (2:R) = 0 := by simpa using (CharP.cast_eq_zero R 2)
  rw [← two_mul, hz, zero_mul]

theorem substitution (s h x : R) (small : s^5 = 0) :
    (1+s^2*h+s^4*(x^4+h*x^2)) * delta h x = delta (param s h) (f s h x) := by
  unfold delta f param
  have sq (y : R) : y^4 = (y^2)^2 := by ring
  rw [sq (x+_+_+_)]
  simp only [frob, mul_pow, ← pow_mul]
  have drop : s^8 = 0 := by rw [show 8=5+3 by rfl, pow_add, small, zero_mul]
  have drop' : s^6 = 0 := by rw [show 6=5+1 by rfl, pow_add, small, zero_mul]
  have top : s^16 = 0 := by rw [show 16=8+8 by rfl, pow_add, drop, zero_mul]
  simp only [drop, top, zero_mul, add_zero]
  have hz : (2:R) = 0 := by simpa using (CharP.cast_eq_zero R 2)
  symm
  calc
    _ = (1+s^2*h+s^4*(x^4+h*x^2)) * (x^4+h*x^2) +
          2*(s^4*h^3*x^2-s^4*h*x^6) +
          s^6*(h^4*x^2+h^3*x^4) + s^8*(h^5*x^2) := by ring
    _ = _ := by rw [hz, drop', drop]; simp

/-- Adding a coordinate to the sum in a noncoordinate line. -/
theorem compensate (h a b : R) :
    (a+b)*delta h (a+b) - a*delta h a - b*delta h b =
    a*delta h b + b*delta h a := by
  have add : delta h (a+b) = delta h a + delta h b := by
    unfold delta
    rw [show (a+b)^4 = ((a+b)^2)^2 by ring, frob, frob]
    ring
  rw [add]
  ring

/-- Only the linear part of the cubic contributes at order four. -/
theorem change (h x z : R) (hz : z^2=0) :
    (x+z)^3 + h*(x+z) = x^3+h*x + (x^2+h)*z := by
  rw [pow_succ, frob, hz]
  ring

end Truncation
section Normalize

/-- One term in the integer line-count comparison.
p denotes the bit of P times the all-ones vector. -/
theorem difference (d p z y : ℤ)
    (hd : d=0 ∨ d=1) (hp : p=0 ∨ p=1)
    (hz : z=0 ∨ z=1) (hy : y=0 ∨ y=1) (disj : y*z=y) :
    let neg := d+p-2*d*p
    let j := if z=1 then d+y-2*d*y else neg
    (1+2*d)*((p+y-2*p*y)-p) + (4-3*d-j)*(1-z) -
      (4-3*d-neg) + j - neg =
        2*(1-p-2*d*p)*y + 4*(d-1)*z := by
  rcases hd with rfl|rfl <;> rcases hp with rfl|rfl <;>
    rcases hz with rfl|rfl <;> rcases hy with rfl|rfl <;>
    first | decide | contradiction

def chooseTwo (a : ℤ) := a * (a-1) / 2

theorem digit (n : ℤ) :
    2 * chooseTwo n = n * (n-1) := by
  have even : 2 ∣ n * (n-1) := by
    rcases (show n % 2 = 0 ∨ n % 2 = 1 by omega) with h|h
    · exact dvd_mul_of_dvd_left (by omega) _
    · exact dvd_mul_of_dvd_right (by omega) _
  exact Int.mul_ediv_cancel' even

theorem normalized (a : ℤ) :
    (chooseTwo (-a) - a) = chooseTwo a := by
  have h := digit (-a)
  have k := digit a
  have t : (-a) * (-a-1) = a * (a-1) + 2*a := by ring
  omega

theorem parameterShift (a : ℤ) :
    chooseTwo (a-3) - chooseTwo a = -3*a+6 := by
  have h := digit (a-3)
  have k := digit a
  have t : (a-3)*(a-3-1) = a * (a-1) - 6*a + 12 := by ring
  omega

end Normalize

section Lift
variable {C : Type*} [AddCommGroup C]

/-- A two-step obstruction on a cycle, before the horizontal quotient. -/
theorem liftClosed (Q D A : C →+ C) (x₁ x₂ y₀ y₁ : C)
    (x : Q x₂ = D x₁) (y : Q y₁ = A x₁ + D y₀)
    (dc : ∀ z, D (D z) = 0) (comm : ∀ z, Q (D z) = D (Q z))
    (pres : ∀ z, Q (A z) = A (Q z)) (edge : ∀ z, A (D z) = D (A z))
    (two : ∀ z : C, z+z=0) :
    Q (A x₂ + D y₁) = 0 := by
  rw [map_add, pres, comm, x, y, map_add, dc, add_zero, edge, two]

theorem comparison (p : C →+ C) (D X M N H : C →+ C)
    (d : ∀ x, p (D x) = D (p x)) (inj : Function.Injective p)
    (same : ∀ x, p (X (M x) - N (X x)) = D (p (H x)) + p (H (D x)))
    (x : C) (cycle : D x = 0) : X (M x) - N (X x) = D (H x) := by
  apply inj
  rw [same, cycle, map_zero, map_zero, add_zero, d]

theorem firstOrder (D M B C₁ : C →+ C)
    (rel : ∀ x, M (B x) + C₁ (D x) = B (M x) + D (C₁ x))
    (x : C) (cycle : D x = 0) :
    ∃ y, M (B x) - B (M x) = D y := by
  refine ⟨C₁ x, ?_⟩
  have h := rel x
  rw [cycle, map_zero, add_zero] at h
  rw [h, add_sub_cancel_left]
end Lift

end Jones.FourthTransfer

#print axioms Jones.FourthTransfer.frob
#print axioms Jones.FourthTransfer.vanish
#print axioms Jones.FourthTransfer.substitution
#print axioms Jones.FourthTransfer.compensate
#print axioms Jones.FourthTransfer.change
#print axioms Jones.FourthTransfer.difference
#print axioms Jones.FourthTransfer.digit
#print axioms Jones.FourthTransfer.normalized
#print axioms Jones.FourthTransfer.parameterShift
#print axioms Jones.FourthTransfer.liftClosed
#print axioms Jones.FourthTransfer.comparison
#print axioms Jones.FourthTransfer.firstOrder
