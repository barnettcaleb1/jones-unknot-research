import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

/-!
# Centered moves on a six-point state

The inputs from the skein calculation are a centered pair and the two
Laurent rows of the pass. Second and third derivatives are with respect
to h at u = exp(h). The last derivative is in u at −1. The integral
translations below count two-pass words, using inverses for negative
multiplicities. This file does not identify a tangle with its state.
-/

namespace Jones.CenterPass

/-- Two rows applied to a linear functional on monomial shifts of B,C. -/
def rows (n : ℤ) (b c : ℤ → ℤ) : ℤ × ℤ :=
  (-(b (4*n+1) + b (4*n+2) + b (4*n+3))
    + c (3*n) + c (3*n+1) + c (3*n+2) + c (3*n+3),
   -(b (3*n+1) + b (3*n+2))
    + c (2*n) + c (2*n+1) + c (2*n+2))

def second (p j : ℤ) : ℤ := j^2 + 2*p
def third (p r j : ℤ) : ℤ := j^3 + 6*j*p + 6*r

theorem derivatives (n x s r v : ℤ) :
    rows n id id = (0,0) ∧
    (rows n (second (12*x)) (second (6*(x+s)))).1 =
      24*(-x + 2*s) - 12*n*(n+1) ∧
    (let z := rows n (third (12*x) r) (third (6*(x+s)) v)
     2*z.2-z.1 = 6*(2*v-r + 2*n*(n+1)*(2*n+1))) := by
  dsimp [rows, second, third]
  refine ⟨?_, ?_, ?_⟩
  · apply Prod.ext <;> dsimp <;> ring
  · ring
  · ring

/-- At −1 the four C-shifts in the first row alternate, with
first sign e. The three B-shifts have signs −,+,−. -/
theorem minus (n y a e : ℤ) :
    -(-(8*y-(4*n+1)) + (8*y-(4*n+2)) - (8*y-(4*n+3)))
      + e*((a-3*n) - (a-(3*n+1)) + (a-(3*n+2)) - (a-(3*n+3))) =
    8*y - 4*n - 2 + 2*e := by ring

/-- In the zero quadratic sector only the two indices fixing
the reference pair can be used without changing that sector. -/
theorem stay (n : ℤ) (h : 12*n*(n+1) = 0) : n = 0 ∨ n = -1 := by
  rcases mul_eq_zero.mp h with h|h
  · omega
  · omega

/-- The shifts of x, y and the unscaled third coefficient Z from
a pass followed by the index-zero pass on the same coordinate. -/
def shift (n : ℤ) : ℤ × ℤ × ℤ :=
  (n*(n+1)/2, -((n+1)/2), 2*n*(n+1)*(2*n+1))

theorem generators :
    shift 1 = (1,-1,12) ∧ shift (-2) = (1,1,-12) ∧
    shift 2 = (3,-1,60) := by decide

def atCount (x y z a b c : ℤ) : ℤ × ℤ × ℤ :=
  (x+a+b+3*c, y-a+b-c, z+12*a-12*b+60*c)

/-- First clear x,y. The value of Z is allowed to move. -/
theorem clearPair (x y z : ℤ) (parity : 2 ∣ x-y) :
    ∃ a b : ℤ, atCount x y z a b 0 = (0,0,z+12*y) := by
  obtain ⟨t,ht⟩ := parity
  refine ⟨-t, -t-y, ?_⟩
  simp only [atCount, Prod.mk.injEq]
  omega

/-- The fourth coefficient of the norm gives the exact divisibility
needed by the final translation without division in the Laurent ring. -/
theorem clearLast (g c dg dc z : ℤ)
    (norm4 : 9*g + 2*dg = 7*c + 2*dc) (cubic : z = 24*(c-g)) :
    ∃ k : ℤ, atCount 0 0 z (-2*k) (-k) k = (0,0,0) := by
  refine ⟨dc-dg-4*g+3*c, ?_⟩
  simp only [atCount, Prod.mk.injEq]
  omega

end Jones.CenterPass

#print axioms Jones.CenterPass.derivatives
#print axioms Jones.CenterPass.minus
#print axioms Jones.CenterPass.stay
#print axioms Jones.CenterPass.generators
#print axioms Jones.CenterPass.clearPair
#print axioms Jones.CenterPass.clearLast
