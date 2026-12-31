import Mathlib.Tactic.Ring
import Mathlib.Tactic.NoncommRing

/-!
The grading cone and normalization of two filtered matrix models.
The geometric complexes, comparison and ranks are external inputs.
-/
namespace Jones.EllipticTate

theorem degreeFormula (n r v i k l w a : ℤ)
    (hw : w = n + r - k + 2*l) (ha : 2*a = n + i - 2*v + k - 2*l) :
    2*a = 2*n + r - 2*v + i - w := by omega

theorem globalBound (l j a : ℤ) (hj : 0 ≤ j)
    (he : a = l+j-1) : l-1 ≤ a ∧ (a=l-1 ↔ j=0) := by omega

theorem localBound (l e g a dw : ℤ) (he : 0 ≤ e) (hg : 0 ≤ g)
    (hd : dw ≥ l+6*e-3*(l+e-1)+g)
    (ha : 2*a = l-dw) :
    2*a ≤ 3*(l-1) ∧ (2*a = 3*(l-1) → e=0 ∧ g=0) := by omega

theorem cone (l a : ℤ) (low : l-1 ≤ a) (high : 2*a ≤ 3*(l-1))
    (residue : 3 ∣ a) :
    ∃ p q : ℕ, l = 1+3*(p:ℤ)+2*q ∧ a = 3*(p:ℤ)+3*q := by
  refine ⟨(l-1-2*(a/3)).toNat,(a-l+1).toNat,?_⟩
  omega

theorem unique (p q u v : ℕ)
    (h : 3*p+2*q = 3*u+2*v) (k : p+q=u+v) : p=u ∧ q=v := by omega

theorem contraction (p q u v : ℤ) :
    (1+3*p+2*q)-1+(1+3*u+2*v) = 1+3*(p+u)+2*(q+v) := by ring

theorem preserveUpper (h a l b : ℤ) (hp : 0 < h)
    (lt : 4*a ≤ 5*h) (ub : 2*b ≤ 3*(l-1)) :
    2*(a+b) < 3*((h+l)-1) := by omega

theorem preserveLower (h a l b : ℤ) (hp : 0 < h)
    (lt : 5*h < 4*a) (lb : l-1 ≤ b) :
    (h+l)-1 < a+b := by omega

theorem chord (p q : ℕ) (l : 1+3*p+2*q=3) : p=0 ∧ q=1 := by omega

variable {R : Type*} [Ring R]

theorem factorStep (l r s t g : R) (il : l*r=1) (e : s+t=r*g) :
    l*s+l*t=g := by rw [← mul_add, e, ← mul_assoc, il,one_mul]

theorem align (G L U Li Ui D F : R)
    (ll : Li*L = 1) (uu : U*Ui = 1) (fac : G=L*U) (comparison : F*G=G*D) :
    Li*F*L = U*D*Ui := by
  subst G
  calc
    _ = Li*(F*(L*U))*Ui := by simp only [mul_assoc, uu, mul_one]
    _ = _ := by rw [comparison, ← mul_assoc, ← mul_assoc, ll, one_mul]

theorem traceContraction (s a b : R) (h : s*a=b*s) (tr : a+b=1)
    (inv : s*s=1) : (s-1)*(a*s) + a*s*(s-1) = 1-2*(a*s) := by
  calc
    _ = s*a*s + a*(s*s) - 2*(a*s) := by noncomm_ring
    _ = _ := by rw [h,mul_assoc,inv,mul_one,mul_one,add_comm,tr]

theorem commutator (N B beta b : R) (hb : B*N+N*B=b)
    (hn : N*beta=beta*N) :
    N*(beta*B+B*beta)+(beta*B+B*beta)*N=beta*b+b*beta := by
  rw [← hb, mul_add N, add_mul _ _ N, mul_assoc B beta, ← mul_assoc N beta, hn]
  noncomm_ring
  rw [hn]

end Jones.EllipticTate

#print axioms Jones.EllipticTate.degreeFormula
#print axioms Jones.EllipticTate.globalBound
#print axioms Jones.EllipticTate.localBound
#print axioms Jones.EllipticTate.cone
#print axioms Jones.EllipticTate.unique
#print axioms Jones.EllipticTate.contraction
#print axioms Jones.EllipticTate.preserveUpper
#print axioms Jones.EllipticTate.preserveLower
#print axioms Jones.EllipticTate.chord
#print axioms Jones.EllipticTate.factorStep
#print axioms Jones.EllipticTate.align
#print axioms Jones.EllipticTate.traceContraction
#print axioms Jones.EllipticTate.commutator
