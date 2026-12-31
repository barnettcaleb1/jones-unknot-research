import Mathlib.Tactic.Ring

/-! Potential changes for the checkerboard moves. -/
namespace Jones.NodalFiltration

def cut (a b : ℤ) := a*(a-b)

theorem rootShift (h c d v : ℤ) (hc : h=c+2*d) (he : h^2=c^2) :
    cut (v+d) h = cut v c := by
  subst h
  unfold cut
  have hk : 4*((v+d)*(v+d-(c+2*d))-v*(v-c)) =
      c^2-(c+2*d)^2 := by ring
  omega

theorem star (w p q r W P Q R : ℤ) :
    cut (w-p) (W-P) + cut (w-q) (W-Q) - cut (w-r) (W-R) =
      cut (p-q) (P-Q) - cut (p-r) (P-R) - cut (q-r) (Q-R) +
      cut (w-p-q+r) (W-P-Q+R) := by
  unfold cut
  ring

theorem bitOffset (w p q r : ℤ)
    (hw : 0 ≤ w ∧ w ≤ 1) (hp : 0 ≤ p ∧ p ≤ 1)
    (hq : 0 ≤ q ∧ q ≤ 1) (hr : 0 ≤ r ∧ r ≤ 1)
    (odd : (w-p-q+r)%2=1) :
    w-p-q+r=1 ∨ w-p-q+r= -1 := by omega

theorem noSignReversal (a b x y z d : ℤ)
    (hx : d ≤ x ∧ x ≤ d+1) (hy : d ≤ y ∧ y ≤ d+1)
    (hz : d ≤ z ∧ z ≤ d+1) (hd : 0 ≤ d)
    (first : 0 < a) (jump : b-a=x+y-z) : 0 ≤ b := by omega

theorem gap (a h : ℤ) (hh : h=1 ∨ h= -1) :
    0 ≤ cut a h ∧ (cut a h=0 ↔ a=0 ∨ a=h) := by
  unfold cut
  constructor
  · by_cases ha : a ≤ 0
    · by_cases hz : a=0
      · simp [hz]
      · exact Int.mul_nonneg_of_nonpos_of_nonpos ha (by omega)
    · exact Int.mul_nonneg (by omega) (by omega)
  · rw [mul_eq_zero]
    omega

theorem attainingFace (x k h : ℤ) (hh : h=1 ∨ h= -1)
    (lo : k ≤ x) (hi : x ≤ k+1) :
    cut (k + (h+1)/2 - x) h = 0 := by
  apply (gap _ h hh).2.mpr
  omega

theorem splitOnWall (x p a b : ℤ) (hab : a=b) :
    cut (x-p) a - cut (x-p) b = 0 := by rw [hab, sub_self]

theorem dimensionChange (r c i s : ℤ) (hs : s=1 ∨ s= -1) :
    (r+1) - (c+(1-s)/2) - (i+(s+1)/2) = r-c-i ∧
    (r+2) - (c+1) - (i+1) = r-c-i := by omega

end Jones.NodalFiltration

#print axioms Jones.NodalFiltration.rootShift
#print axioms Jones.NodalFiltration.star
#print axioms Jones.NodalFiltration.bitOffset
#print axioms Jones.NodalFiltration.noSignReversal
#print axioms Jones.NodalFiltration.gap
#print axioms Jones.NodalFiltration.attainingFace
#print axioms Jones.NodalFiltration.splitOnWall
#print axioms Jones.NodalFiltration.dimensionChange
