import Mathlib.Algebra.CharP.Lemmas
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.MvPolynomial.Division
import Mathlib.Algebra.Prime.Lemmas
import Mathlib.RingTheory.MvPolynomial.Basic

/-!
# A formal complex supported at both points

The four coordinates are z, x, b, c. The transpose in the order
c*, b*, x*, z* has the same formula. We verify the quotient calculation
for the homogenized polynomial complex and the two polynomial charts.
The chart at Q uses the rescaled generators after removing the unit.
Localization, the dimension counts from monomial bases and the formal
Euler cancellations are explained in the paper.
-/

noncomputable section
namespace Jones.PlaneKoszul

variable {R : Type*} [CommRing R]

abbrev Slots (R : Type*) := R × R × R × R

def D (f g : R) : Slots R → Slots R
  | (z,x,b,_) => (0, f*z, g*z, g*x + f*b)

def last (s : R) : Slots R := (0,0,0,s)

/-- Cycles are represented on the last coordinate, with precisely
the two displayed relations, and that coordinate gives a nonzero class. -/
def Computes (f g : R) : Prop :=
  (∀ w, D f g (D f g w) = 0) ∧
  (∀ s, D f g (last s) = 0) ∧
  (∀ w, D f g w = 0 → ∃ y s, w = D f g y + last s) ∧
  (∀ s, (∃ y, D f g y = last s) ↔ ∃ a b, s = f*a + g*b) ∧
  ¬ ∃ y, D f g y = last 1

theorem regularComputes [IsDomain R] [CharP R 2] (f g : R)
    (hf : f ≠ 0) (reg : ∀ x, f ∣ g*x → f ∣ x)
    (proper : ∀ a b, f*a + g*b ≠ 1) : Computes f g := by
  have rel : ∀ s, (∃ y, D f g y = last s) ↔ ∃ a b, s = f*a + g*b := by
    intro s
    constructor
    · rintro ⟨⟨z,x,b,c⟩, h⟩
      simp only [D, last, Prod.mk.injEq] at h
      exact ⟨b,x,h.2.2.2.symm.trans (add_comm _ _)⟩
    · rintro ⟨a,b,rfl⟩
      exact ⟨(0,b,a,0), by simp [D,last,add_comm]⟩
  refine ⟨?_, ?_, ?_, rel, ?_⟩
  · rintro ⟨z,x,b,c⟩
    simp [D, CharTwo.add_eq_zero, mul_left_comm g f]
  · intro s
    simp [D,last]
  · rintro ⟨z,x,b,c⟩ h
    change ((0:R),f*z,g*z,g*x+f*b) = (0,0,0,0) at h
    simp only [Prod.mk.injEq, CharTwo.add_eq_zero] at h
    obtain rfl := (mul_eq_zero.mp h.2.1).resolve_left hf
    have hxb := h.2.2.2
    obtain ⟨t,rfl⟩ := reg x ⟨b,hxb⟩
    rw [mul_left_comm g f] at hxb
    obtain rfl := (mul_left_cancel₀ hf hxb).symm
    exact ⟨(t,0,0,0),c,by simp [D,last]⟩
  · intro h
    obtain ⟨a,b,e⟩ := (rel 1).mp h
    exact proper a b e.symm

/-- Equality of the two coefficients after writing b=x+y. -/
theorem frobeniusChange [CharP R 2] (u v x y : R) (n : ℕ) :
    u^(2^n)*x + v^(2^n)*y = (u+v)^(2^n)*x + v^(2^n)*(x+y) := by
  rw [add_pow_char_pow, add_mul, mul_add]
  rw [add_assoc, ← add_assoc (v^(2^n)*x), CharTwo.add_self_eq_zero, zero_add]

open MvPolynomial

abbrev Poly (ι : Type) := MvPolynomial ι (ZMod 2)

private theorem variablePow (ι : Type) (i : ι) (g : Poly ι)
    (d : ℕ) (hd : d ≠ 0) (nd : ¬ X i ∣ g)
    (eg : eval (fun _ => (0 : ZMod 2)) g = 0) :
    Computes ((X i : Poly ι)^d) g := by
  have hp : Prime (X i : Poly ι) := X_prime
  apply regularComputes _ _ (pow_ne_zero d hp.ne_zero)
  · exact fun _ h => hp.pow_dvd_of_dvd_mul_left d nd h
  · intro a b h
    have e := congrArg (eval (fun _ : ι => (0 : ZMod 2))) h
    simp only [map_add, map_mul, map_pow, map_one, eval_X, eg, zero_pow hd,
      zero_mul, zero_add] at e
    exact zero_ne_one e

/-- Coordinates H, V, Y. The conjugate block uses H, U, Y. -/
theorem cone (d r : ℕ) (hd : d ≠ 0) :
    Computes ((X (0 : Fin 3) : Poly (Fin 3))^d) (X 1 ^ d * X 2 ^ r) := by
  apply variablePow _ _ _ _ hd
  · have hp : Prime (X (0 : Fin 3) : Poly (Fin 3)) := X_prime
    apply hp.not_dvd_mul
    · exact fun h => (show (0 : Fin 3) ≠ 1 by decide) (X_dvd_X.mp (hp.dvd_of_dvd_pow h))
    · exact fun h => (show (0 : Fin 3) ≠ 2 by decide) (X_dvd_X.mp (hp.dvd_of_dvd_pow h))
  · simp [zero_pow hd]

/-- Use m=d at P, m=r at Q. -/
theorem chart (d m : ℕ) (hd : d ≠ 0) (hm : m ≠ 0) :
    Computes ((X false : Poly Bool)^d) (X true ^ m) := by
  apply variablePow _ _ _ _ hd
  · have hp : Prime (X false : Poly Bool) := X_prime
    exact fun h => Bool.false_ne_true (X_dvd_X.mp (hp.dvd_of_dvd_pow h))
  · simp [zero_pow hm]

def cost (h : ℤ) := if h % 2 = 0 then h / 2 else -(h / 2)

/-- Two targets separated by an odd gap and their height-one translates.
The same identity covers negative heights in the mirror. -/
theorem signedCost (h r d : ℤ) :
    (cost h + cost (h+1) + cost (h+2*r+1) + cost (h+2*r+2))*d = d := by
  have coeff : cost h + cost (h+1) + cost (h+2*r+1) + cost (h+2*r+2) = 1 := by
    unfold cost
    split_ifs <;> omega
  rw [coeff, one_mul]

#print axioms regularComputes
#print axioms frobeniusChange
#print axioms cone
#print axioms chart
#print axioms signedCost
end Jones.PlaneKoszul
