import Mathlib.Algebra.CharP.Lemmas
import Mathlib.Tactic.Ring

/-! Algebra and degree checks for the two eliminations of the polynomial cube. -/
namespace Jones.TreeKoszul

section Binary
variable {R : Type*} [CommRing R] [CharP R 2]

theorem vertexChange (x y m w : R) :
    (x+m)^2*(y+w)+w*(x+m)^2+w^2*(x+m)+w^2*x =
    x^2*y+m^2*y+w^2*m := by
  have h : (2:R)=0 := by simpa using CharP.cast_eq_zero R 2
  grind

theorem mixedBit (p q x y : R) :
    (x+p)^2*(y+q)+q*(x+p)^2+p^2*(y+q)=x^2*y+p^2*q := by
  have h : (2:R)=0 := by simpa using CharP.cast_eq_zero R 2
  grind

def mulVar (X : R) (p : R × R) := (X*p.2,p.1)
def deriv (p : R × R) := ((p.2,0) : R × R)

omit [CharP R 2] in
theorem squarefreeRelations (X : R) (p : R × R) :
    mulVar X (mulVar X p) = (X*p.1,X*p.2) ∧
    deriv (mulVar X p) + mulVar X (deriv p) = p := by
  simp [mulVar,deriv]

def update (h ν : R) (p : R × R) :=
  (h*ν*p.1, p.1+h*(ν+1)*p.2)

theorem bitSquare (h ν : R) (e : ν^2=ν) (p : R × R) :
    update h ν (update h ν p) = (h*(update h ν p).1,h*(update h ν p).2) := by
  have h2 : (2:R)=0 := by simpa using CharP.cast_eq_zero R 2
  simp only [Prod.mk.injEq,update]
  constructor <;> grind

theorem bitMonomial (X h ν : R) (e : ν^2=ν) (rel : X^2=h*X) (p : R × R) :
    X*(p.1+(X+h*ν)*p.2) =
    (update h ν p).1+(X+h*ν)*(update h ν p).2 := by
  have h2 : (2:R)=0 := by simpa using CharP.cast_eq_zero R 2
  simp only [update]
  grind
end Binary

theorem surviving (k l d i a i' a' bot : ℤ)
    (old : a-i=bot) (target : a'-i'=bot-d)
    (di : i'=i+1+2*l) (da : a'=a+k+3*l) : k+l+d=1 := by omega

theorem noSecond (k l d k' l' d' : ℕ)
    (first : 0<k+l+d) (second : 0<k'+l'+d') :
    1<(k+k')+(l+l')+(d+d') := by omega

theorem exteriorDrop (n after before final : ℕ)
    (top : before ≤ n) (low : after < before) (tail : final ≤ after) :
    final ≠ n := by omega

theorem faceWeight (n free fixed height : ℤ) :
    2*(fixed+height)-n+(n-free-fixed+height) = fixed-free+3*height := by omega

end Jones.TreeKoszul

#print axioms Jones.TreeKoszul.vertexChange
#print axioms Jones.TreeKoszul.mixedBit
#print axioms Jones.TreeKoszul.squarefreeRelations
#print axioms Jones.TreeKoszul.bitSquare
#print axioms Jones.TreeKoszul.bitMonomial
#print axioms Jones.TreeKoszul.surviving
#print axioms Jones.TreeKoszul.noSecond
#print axioms Jones.TreeKoszul.exteriorDrop
#print axioms Jones.TreeKoszul.faceWeight
