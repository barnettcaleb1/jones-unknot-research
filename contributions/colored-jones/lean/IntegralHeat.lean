import Mathlib.Algebra.Field.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-! Polynomial lift and the algebra behind the determinant argument.
The derivatives of the short parameters here are cleared by 48 and 864. -/
namespace Jones.IntegralHeat
section
variable {R : Type} [CommRing R]

def ratio (a b t : R) := 3+a^2*t+3*a*b*t^2+3*b^2*t^3

theorem flow (a b t : R) :
    (a+3*b*t)^3-9*b*ratio a b t = a^3-27*b := by
  unfold ratio
  ring

theorem invariant (a b : R) : 3*a^2*(3*b)-9*(a^2*b)=0 := by ring

def u48 (a b : R) := 24*a*b-a^4
def v864 (a b : R) := 216*b^2-36*a^3*b+a^6

theorem shortU (a b : R) :
    3*(24*b-4*a^3)*(3*b)+24*a*(a^2*b)=v864 a b+a^2*u48 a b := by
  unfold u48 v864
  ring

theorem shortV (a b : R) :
    2*(3*(-108*a^2*b+6*a^5)*(3*b)+(432*b-36*a^3)*(a^2*b)) =
    3*(-(u48 a b)^2+a^2*v864 a b) := by
  unfold u48 v864
  ring

theorem taylorFactor (y u z v : R) (n : ℕ) :
    ((n:R)*y^(n-1)*(y*u)*z+y^n*v) -
        (n:R)*u*y^n*z = y^n*v := by
  cases n with
  | zero => simp
  | succ n => simp only [Nat.add_sub_cancel, pow_succ]; ring

theorem traceOnCohomology (b h c b' h' c' : R)
    (acyclic : b=c') (acyclic' : b'=c) :
    (b+h+c)-(b'+h'+c')=h-h' := by rw [acyclic, acyclic']; ring

theorem noScalarObstruction {K : Type} [Field K] (d c p older tr : K)
    (unitRank : d ≠ 0) (pole : p = 0)
    (expansion : tr = d*c+p*older) (regular : tr = 0) : c=0 := by
  rw [pole, zero_mul, add_zero] at expansion
  exact (mul_eq_zero.mp (expansion.symm.trans regular)).resolve_left unitRank
end

theorem jetFour (e o der : ℤ) (h : 2*e+o=0) (atNeg : der = -2*e+o) :
    der = 4*(-e) := by omega

theorem characteristicTwo {R : Type} [Ring R] (a H u T : R)
    (ch : (2:R)=0) (u3 : 3*u=a^2)
    (rec2 : 2*T=(H-u)*H) : H^2=a^2*H := by
  have hu : u=a^2 := by
    rw [show (3:R)=2+1 by norm_num, ch, zero_add, one_mul] at u3
    exact u3
  rw [ch, zero_mul, sub_mul, hu] at rec2
  exact (pow_two _).trans (sub_eq_zero.mp rec2.symm)

end Jones.IntegralHeat

#print axioms Jones.IntegralHeat.flow
#print axioms Jones.IntegralHeat.invariant
#print axioms Jones.IntegralHeat.shortU
#print axioms Jones.IntegralHeat.shortV
#print axioms Jones.IntegralHeat.taylorFactor
#print axioms Jones.IntegralHeat.traceOnCohomology
#print axioms Jones.IntegralHeat.noScalarObstruction
#print axioms Jones.IntegralHeat.jetFour
#print axioms Jones.IntegralHeat.characteristicTwo
