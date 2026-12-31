import Mathlib.Algebra.CharP.Lemmas
import Mathlib.Tactic.Ring

/-! Identities in the strict stabilizer of the additive exchange. -/
namespace Jones.TreeSymmetry
variable {R : Type*} [CommRing R] [CharP R 2]

def F (r s x : R) := 1+r*x+s*x^3
def f (r s x : R) := x+r*x^2+s*x^4

theorem expand (r s x : R) (hr : r^4=0) (hs : s^2=0) :
    f r s x ^2=x^2+r^2*x^4 ∧ (f r s x)^4=x^4 := by
  have h (a b : R) : (a+b)^2=a^2+b^2 := map_add (frobenius R 2) a b
  have e : (f r s x)^2=x^2+r^2*x^4 := by
    unfold f
    rw [h,h,mul_pow,mul_pow,hs,zero_mul,add_zero]
    ring
  refine ⟨e, ?_⟩
  rw [show 4=2*2 by decide, pow_mul, e, h, mul_pow, ← pow_mul r, hr, zero_mul,
      add_zero, ← pow_mul]

theorem composition (r s r' s' x : R) (hr : r^4=0) (hs : s^2=0) :
    f r' s' (f r s x)=f (r+r') (s+r^2*r'+s') x := by
  obtain ⟨h2,h4⟩ := expand r s x hr hs
  unfold f at *
  rw [h2,h4]
  ring

theorem chi (r s a b : R) (hr : r^4=0) (hs : s^2=0) :
    F r s (a+b) * (1+r^2*a*b) *
      (1+(r^3+s)*(a^2*b+a*b^2)) * (1+r^2*s*(a^4*b+a*b^4)) =
    F r s a * F r s b := by
  have h : (2:R)=0 := by simpa using CharP.cast_eq_zero R 2
  unfold F
  grind

theorem diagonal (x y a b : R) :
    (x+y)^2*(a+b)+x^2*a+y^2*b = x^2*b+y^2*a := by
  have h : (2:R)=0 := by simpa using CharP.cast_eq_zero R 2
  grind

section Update
variable {V : Type*} [AddCommGroup V]
variable (N p : V →+ V)

theorem radical (two : ∀ x : V, x+x=0)
    (inj : Function.Injective N) (pr : ∀ x, p (p x)=p x)
    (block : ∀ x, p (N (p x))=p x) (x : V) :
    N x+N (p (N x))=0 ↔ p x=x := by
  constructor
  · intro he
    have h : p (N x)=x := by
      apply inj
      apply add_left_cancel (a:=N x)
      rw [he, two]
    calc
      p x = p (p (N x)) := congrArg p h.symm
      _ = x := (pr _).trans h
  · intro h
    have e := block x
    rw [h] at e
    rw [e, two]

theorem character (x one : V) (eq : N x=one) :
    N x+N (p (N x))=one+N (p one) := by rw [eq]
end Update

theorem shifts (n active neg j : ℤ) :
    (n-active+2*j)+(active-2*neg)=n+2*(j-neg) := by omega

end Jones.TreeSymmetry

#print axioms Jones.TreeSymmetry.expand
#print axioms Jones.TreeSymmetry.composition
#print axioms Jones.TreeSymmetry.chi
#print axioms Jones.TreeSymmetry.diagonal
#print axioms Jones.TreeSymmetry.radical
#print axioms Jones.TreeSymmetry.character
#print axioms Jones.TreeSymmetry.shifts
