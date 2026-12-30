import Mathlib.Tactic.Ring

/-!
# A step of the integral two-point correction

The inputs are signed evaluations of leading errors and the operators
from the paper. The passage from cup moves to these inputs is on paper.
-/

namespace Jones.PairedLift

def scale (p : ℤ × ℤ) : ℤ × ℤ := (2*p.1,p.2)
def shift (b : ℤ) (p : ℤ × ℤ) : ℤ × ℤ := (-2*p.2,b*p.1)

theorem raiseOrder (b : ℤ) (p : ℤ × ℤ) :
    scale (shift b p) - shift b (scale p) = shift (-b) p := by
  ext <;> simp [scale,shift] <;> ring

def first (p : ℤ × ℤ) : ℤ × ℤ := (2*p.1-2*p.2, -p.1+p.2)
def plus (p : ℤ × ℤ) : ℤ × ℤ := (-3*p.1+4*p.2, -2*p.1+3*p.2)
def minus (p : ℤ × ℤ) : ℤ × ℤ := (p.1,-p.2)

/-- Cancellation at order k−1 for the exceptional word. -/
theorem cancelLeading (p : ℤ × ℤ) :
    plus (shift (-1) (plus p)) + shift (-1) p = 0 ∧
    shift 1 p + minus (shift 1 (minus p)) = 0 := by
  constructor <;> ext <;> simp [plus,minus,shift] <;> ring

/-- Contribution from both changes of frame at the negative sign. -/
theorem correction (p : ℤ × ℤ) :
    first (shift 1 p) - shift 1 (first p) -
    (scale (shift 1 p) - shift 1 (scale p)) = (-4*p.1,4*p.2) := by
  ext <;> simp [scale,first,shift] <;> ring

/-- Parity for both possible diagonals. -/
theorem exceptional (m : ℤ) (hm : m = 0 ∨ m = -4) :
    ∃ g b : ℤ, m - 2 = 2*g ∧ 2 - m - g = b ∧ b % 2 = 1 := by
  rcases hm with h|h <;> subst m
  · exact ⟨-1,3,rfl,rfl,rfl⟩
  · exact ⟨-3,9,rfl,rfl,rfl⟩

/-- Exponents of one correction and its conjugate. -/
theorem bothSigns (x y : ℤ) (parity : x % 2 = y % 2) :
    ∃ a b : ℤ, a+b = x ∧ a-b = y := by
  exact ⟨(x+y)/2,(x-y)/2,by omega,by omega⟩

/-- Write c(u)=c(1)+(u-1)d(u). The differentiated norm gives c'(1) even. -/
theorem normParity (k c d g x y : ℤ) (odd : k % 2 = 1)
    (value : y = x - 2*d) (integral : d % 2 = c % 2)
    (norm : c = 2*g - (k+1)*x) : x % 4 = y % 4 := by
  have h : ((k+1)*x) % 2 = 0 := by
    rw [Int.mul_emod]
    have he : (k+1)%2 = 0 := by omega
    rw [he,zero_mul]
    rfl
  omega

/-- Integer multiplicities for (4,0), (6,2), (6,−2) and (a,b). -/
theorem radial (a b x y : ℤ) (odd : b % 2 = 1) (ab : a % 4 = b % 4)
    (xy : x % 4 = y % 4) :
    ∃ i j k m : ℤ, 4*i + 6*j + 6*k + m*a = x ∧ 2*j - 2*k + m*b = y := by
  have inv : b*b % 4 = 1 := by
    rw [Int.mul_emod]
    have hb : b % 4 = 1 ∨ b % 4 = 3 := by omega
    rcases hb with e|e <;> rw [e] <;> rfl
  have h1 : y*b*b % 4 = y % 4 := by
    rw [mul_assoc,Int.mul_emod,inv,mul_one,Int.emod_emod]
  have h2 : y*b*a % 4 = x % 4 := by
    rw [Int.mul_emod,ab,← Int.mul_emod, h1,xy]
  obtain ⟨s,hs⟩ : ∃ s : ℤ, x = 4*s + y*b*a := ⟨(x-y*b*a)/4,by omega⟩
  obtain ⟨t,ht⟩ : ∃ t : ℤ, y = 4*t + y*b*b := ⟨(y-y*b*b)/4,by omega⟩
  exact ⟨s,t,-t,y*b,by omega,by omega⟩

/-- After the individual corrections, the differentiated norm supplies
the congruence and the exceptional word supplies the odd increment. -/
theorem radialFromNorm (k c d g x y m a b : ℤ) (odd : k % 2 = 1)
    (value : y = x - 2*d) (integral : d % 2 = c % 2)
    (norm : c = 2*g - (k+1)*x) (hm : m = 0 ∨ m = -4)
    (neg : 2*b = 2*(2-m)-(m-2)) (ab : a % 4 = b % 4) :
    ∃ i j l n : ℤ, 4*i + 6*j + 6*l + n*a = x ∧ 2*j - 2*l + n*b = y := by
  obtain ⟨u,v,hu,hv,hpar⟩ := exceptional m hm
  exact radial a b x y (by omega) ab (normParity k c d g x y odd value integral norm)

#print axioms radialFromNorm
#print axioms raiseOrder
#print axioms cancelLeading
#print axioms correction
#print axioms exceptional
#print axioms bothSigns
#print axioms normParity
#print axioms radial

end Jones.PairedLift
