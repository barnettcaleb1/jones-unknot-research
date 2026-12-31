import Mathlib.Algebra.Field.Basic
import Mathlib.Tactic.Ring

/-! Two-step collapse, the signed displacement and exchange coefficients.
All height variables are integers to allow normalized degree shifts. -/
namespace Jones.TranslatedTrees

theorem treeHeight (f p g r : ℤ) (tree : p+g=r) :
    f-p+g = f-r+2*g := by omega

theorem filtration (f r h h' g g' C page : ℤ)
    (src : h=f-r+2*g) (tgt : h'=f-r+2*g')
    (deg : (g'-C)-(g-C)=1) (jump : h'-h=page) :
    page=2 ∧ g'=g+1 := by omega

theorem oneExchange (p g p' g' r : ℤ)
    (src : p+g=r) (tgt : p'+g'=r)
    (jump : g'-g=1) : p-p'=1 ∧ g'-g=1 := by omega

theorem treeDegree (f r n v A C g : ℤ)
    (a : 2*A=n+r+f-3*v) (c : C=A-f+v) :
    2*(g-C) = (f-r+2*g-v)-(n-2*v) := by omega

theorem occupiedHeight (f r g g' d : ℤ)
    (h : f-r+2*g=f-r+2*g') (j : d=g'-g) : d=0 := by omega

section
variable {K : Type} [Field K]

theorem divergence (q p z c : K) (lift : q*c=z+p) :
    p+z-q*c = 0 := by rw [lift]; ring

theorem cuspGlue (p u : K) (hp : p≠0) (h : 1+p*u=0) :
    u= -(1/p) := by
  apply mul_left_cancel₀ hp
  rw [mul_neg, one_div, mul_inv_cancel₀ hp]
  exact eq_neg_of_add_eq_zero_left ((add_comm _ _).trans h)

theorem nodeGlue (p u : K) (hp : 1-p ≠0) (h : u-1=p*u) :
    u=1/(1-p) := by
  apply mul_left_cancel₀ hp
  rw [one_div, mul_inv_cancel₀ hp, sub_mul, one_mul, ← h]
  ring

theorem nodeExchange (x p u : K) (hp : 1-p ≠ 0) (h : u-1=p*u)
    (ch : ∀ z : K, -z=z) :
    1/(x-1)+u = 1/(1+x)+1/(1+p) := by
  rw [nodeGlue p u hp h, sub_eq_add_neg, sub_eq_add_neg, ch, ch, add_comm x]
end

end Jones.TranslatedTrees

#print axioms Jones.TranslatedTrees.treeHeight
#print axioms Jones.TranslatedTrees.filtration
#print axioms Jones.TranslatedTrees.oneExchange
#print axioms Jones.TranslatedTrees.treeDegree
#print axioms Jones.TranslatedTrees.occupiedHeight
#print axioms Jones.TranslatedTrees.divergence
#print axioms Jones.TranslatedTrees.cuspGlue
#print axioms Jones.TranslatedTrees.nodeGlue
#print axioms Jones.TranslatedTrees.nodeExchange
