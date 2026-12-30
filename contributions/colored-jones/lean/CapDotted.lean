import Mathlib.Algebra.Module.LinearMap.Prod
import Mathlib.Algebra.Module.Pi
import Mathlib.Tactic.Ring

/-!
# Contracting a single cap of a formal dotted block

The two copies of Fin (n+1) record the source and target of each pivot.
The first array contains the initial through label and the n ground labels.
The second array contains the n dotted labels and the final through label.
Here n = 2m. The same coordinates handle the upper and lower caps.

The input is a matrix formula after circle delooping. No diagram
realization or geometric identification of the matrix is assumed.
-/

namespace Jones.CapDotted

variable {R : Type*} [CommRing R]

section General
variable {U : Type*} [AddCommGroup U] [Module R U]
    (q s : U →ₗ[R] U)

def d (x : U × U) : U × U :=
  let y := s (x.1 + q x.2)
  (-q y, y)

def h (x : U × U) : U × U := (s x.2, 0)

theorem square (x : U × U) : d q s (d q s x) = 0 := by
  simp [d]

theorem contract (invol : ∀ x, s (s x) = x) (x : U × U) :
    d q s (h s x) + h s (d q s x) = x := by
  ext <;> simp [d, h, invol]

end General

abbrev Slots (n : ℕ) (R : Type*) := Fin (n+1) → R

variable {n : ℕ}

/-- At internal position j, add (−1)^j x times the dotted label
to the ground label. At position zero there is no dotted label. -/
def adjust (x : R) : Slots n R →ₗ[R] Slots n R where
  toFun b := Fin.cases 0 fun j => (-1 : R) ^ (j.val + 1) * x * b j.castSucc
  map_add' := by
    intro b c
    funext i
    cases i using Fin.cases <;> simp [mul_add]
  map_smul' := by
    intro r b
    funext i
    cases i using Fin.cases <;> simp [mul_left_comm]

/-- The pivot signs are alternating above and constant below. -/
def signs (top : Bool) : Slots n R →ₗ[R] Slots n R where
  toFun b i := if top then (-1:R)^i.val * b i else b i
  map_add' := by
    intro b c
    ext i
    cases top <;> simp [mul_add]
  map_smul' := by
    intro r b
    ext i
    cases top <;> simp [mul_left_comm]

theorem parity (j : ℕ) : (-1:R)^j * (-1:R)^j = 1 := by
  rw [← mul_pow]
  simp

theorem signs_invol (top : Bool) (b : Slots n R) :
    signs top (signs top b) = b := by
  ext i
  cases top <;> simp [signs, ← mul_assoc, parity]

theorem cap_contract (x : R) (top : Bool) (p : Slots n R × Slots n R) :
    d (adjust x) (signs top) (h (signs top) p) +
      h (signs top) (d (adjust x) (signs top) p) = p :=
  contract (adjust x) (signs top) (signs_invol top) p

theorem adjust_succ (x : R) (b : Slots n R) (j : Fin n) :
    adjust x b j.succ = (-1:R)^(j.val+1) * x * b j.castSucc := by
  simp [adjust]

theorem out (x : R) (top : Bool) (p : Slots n R × Slots n R) (j : Fin n) :
    let y := d (adjust x) (signs top) p
    y.1 j.succ = (-1:R)^(j.val) * x * y.2 j.castSucc := by
  simp only [d, Pi.neg_apply, adjust_succ, pow_succ]
  ring

theorem entry (x : R) (top : Bool) (p : Slots n R × Slots n R) (j : Fin n) :
    (d (adjust x) (signs top) p).2 j.succ =
      (if top then (-1:R)^(j.val+1) else 1) *
        (p.1 j.succ + (-1:R)^(j.val+1)*x*p.2 j.castSucc) := by
  simp only [d, signs, LinearMap.coe_mk, AddHom.coe_mk, Fin.val_succ,
    Pi.add_apply, adjust_succ]
  cases top <;> simp

/-- The middle maps multiply by x + e·r above and r + e·x below
in coordinates 1,r with r² = x² and e = (−1)^height. -/
theorem middle (x : R) (top : Bool) (p : Slots (n+1) R × Slots (n+1) R)
    (j : Fin n) :
    let y := d (adjust x) (signs top) p
    let e := (-1:R)^(j.val+1)
    let a := p.1 j.castSucc.succ
    let b := p.2 j.castSucc.castSucc
    (y.1 j.succ.succ, y.2 j.castSucc.succ) =
      if top then (x*a + e*x^2*b, e*a + x*b)
      else (e*x*a + x^2*b, a + e*x*b) := by
  simp only
  have hf := out x top p j.succ
  simp only [Fin.val_succ, Fin.castSucc_succ] at hf
  rw [hf, entry]
  have he : ((-1:R)^(j.val+1))^2 = 1 := by rw [sq, parity]
  cases top <;> simp only [Fin.val_castSucc, Bool.false_eq_true, ↓reduceIte, one_mul]
  · congr 1
    calc
      _ = (-1:R)^(j.val+1) * x * p.1 j.castSucc.succ +
            ((-1:R)^(j.val+1))^2 * x^2 * p.2 j.castSucc.castSucc := by ring
      _ = _ := by rw [he, one_mul]
  · have h : (-1:R)^(j.val+1) * (p.1 j.castSucc.succ +
        (-1:R)^(j.val+1) * x * p.2 j.castSucc.castSucc) =
        (-1:R)^(j.val+1) * p.1 j.castSucc.succ + x * p.2 j.castSucc.castSucc := by
      rw [mul_add, ← mul_assoc, ← mul_assoc, parity, one_mul]
    rw [h]
    congr 1
    calc
      _ = ((-1:R)^(j.val+1))^2 * x * p.1 j.castSucc.succ +
            (-1:R)^(j.val+1) * x^2 * p.2 j.castSucc.castSucc := by ring
      _ = _ := by rw [he, one_mul]

theorem split (x : R) (top : Bool) (p : Slots (n+1) R × Slots (n+1) R) :
    let y := d (adjust x) (signs top) p
    (y.1 1, y.2 0) = (x * p.1 0, p.1 0) := by
  simp only
  rw [show (1 : Fin (n+2)) = Fin.succ 0 from rfl]
  have hz : (d (adjust x) (signs top) p).2 0 = p.1 0 := by
    cases top <;> simp [d, signs, adjust]
  have hf := out x top p 0
  simp only at hf
  rw [hf]
  simp [hz]

theorem merge (x : R) (top : Bool) (p : Slots (2*(n+1)) R × Slots (2*(n+1)) R) :
    let i := Fin.last (2*(n+1))
    let j := Fin.last (2*n+1)
    (d (adjust x) (signs top) p).2 i = p.1 i + x * p.2 j.castSucc := by
  simp only
  have hh : (-1:R)^(2*n+1+1) = 1 := by
    rw [show 2*n+1+1 = 2*(n+1) by omega, pow_mul]
    simp
  have he : (Fin.last (2*(n+1))) = (Fin.last (2*n+1)).succ := by rfl
  rw [he, entry]
  simp [hh]

/-- s is the inverse of the Laurent variable t and c collects the other
cyclotomic factors of the color-three difference divisor. -/
theorem euler_four (t s c : R) (inv : s*t=1) :
    -(s^10)*(t^2-1)^4*(1+t^2)*c =
      (1-s^2)*(1-t)*(1-t^4)*(-(s^8)*(t^2-1)*(1+t)*c) := by
  have hs : 1-s^2 = s^2*(t^2-1) := by
    rw [mul_sub, ← mul_pow, inv]
    simp
  rw [hs]
  ring

#print axioms square
#print axioms contract
#print axioms signs_invol
#print axioms cap_contract
#print axioms middle
#print axioms split
#print axioms merge
#print axioms euler_four

end Jones.CapDotted
