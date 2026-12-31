import Mathlib.Algebra.CharP.Lemmas
import Mathlib.Tactic.NoncommRing

/-! The graded interval blocks, folded resolution, and comparison of
    two additive differentials. The simultaneous choice of pivots and
    the geometric periodic lift are paper arguments. -/
namespace Jones.PlaneLift

theorem ends (source target m n k : ℕ) (degrees : source=target+k)
    (sendsHead : k=0) (sendsSocle : k+m=n) :
    source=target ∧ m=n := by omega

theorem oneEnd (m n k : ℕ) (valid : n ≤ m+k) :
    (k=0 → n≤m) ∧ (k+m=n → m≤n) := by omega

theorem minimalShape (a b p q : ℤ) (coeff : b=a+p+q) (u : 0 ≤ p)
    (v : 0 ≤ q) (nonconstant : 0 < p ∨ 0 < q) : a < b := by omega

section Fold
variable {F₀ F₁ F₂ : Type*} [AddCommGroup F₀] [AddCommGroup F₁] [AddCommGroup F₂]
  (u : F₁ →+ F₀) (w : F₂ →+ F₁) (z : F₂ →+ F₀)

def fold (a : F₀ × F₁ × F₂) : F₀ × F₁ × F₂ :=
  (u a.2.1 + z a.2.2, w a.2.2, 0)

theorem foldSquare (e : ∀ l, u (w l) = 0) (a : F₀ × F₁ × F₂) :
    fold u w z (fold u w z a) = 0 := by
  simp [fold, e]

theorem cycleReduce (ker : ∀ m, u m = 0 → ∃ l, w l = m)
    (inj : ∀ l, w l = 0 → l = 0)
    (a : F₀ × F₁ × F₂) (h : fold u w z a = 0) :
    ∃ t : F₀, ∃ b, a = (t, 0, 0) + fold u w z b := by
  rcases a with ⟨a,m,l⟩
  have hl : w l = 0 := congrArg (fun r => r.2.1) h
  obtain rfl := inj l hl
  have hm : u m = 0 := by
    simpa [fold] using congrArg (fun r => r.1) h
  obtain ⟨c,hc⟩ := ker m hm
  exact ⟨a-z c, (0,0,c), by simp [fold, hc]⟩

theorem boundaryReduce (inj : ∀ l, w l = 0 → l = 0) (t : F₀) :
    (∃ a, fold u w z a = (t,0,0)) ↔ ∃ m, u m = t := by
  constructor
  · rintro ⟨⟨_,m,l⟩,h⟩
    have hl : w l = 0 := congrArg (fun r => r.2.1) h
    obtain rfl := inj l hl
    exact ⟨m, by simpa [fold] using congrArg (fun r => r.1) h⟩
  · rintro ⟨m, rfl⟩
    exact ⟨(0,m,0), by simp [fold]⟩
end Fold

section Signed
variable {R : Type*} [Ring R]

theorem twistedSquare (d s : R) (a : d*d=0) (b : s*d= -(d*s)) :
    d*s*(d*s)=0 := by
  calc
    _ = d*(s*d)*s := by noncomm_ring
    _ = _ := by rw [b, mul_neg, ← mul_assoc, a]; simp

theorem divide (d r : R) (e : d*d=0) (f : (d+r+r)*(d+r+r)=0)
    (inj : ∀ z : R, z+z=0 → z=0) :
    d*r+r*d= -(r*r+r*r) := by
  have h : d*r+r*d+(r*r+r*r)=0 := by
    apply inj
    calc
      _ = (d+r+r)*(d+r+r)-d*d := by noncomm_ring
      _ = _ := by rw [f, e,sub_self]
  exact eq_neg_of_add_eq_zero_left h

theorem symbol (d r x y : R) (e : d*x+x*d=0)
    (f : (d+r+r)*x+x*(d+r+r)=y+y)
    (inj : ∀ z : R, z+z=0 → z=0) :
    r*x+x*r=y := by
  apply sub_eq_zero.mp
  apply inj
  calc
    _ = ((d+r+r)*x+x*(d+r+r))-(d*x+x*d)-(y+y) := by noncomm_ring
    _ = _ := by rw [e,f]; simp

theorem product (d r y : R) (e : d*y=y*d)
    (f : (d+r+r)*y=y*(d+r+r))
    (inj : ∀ z : R, z+z=0 → z=0) :
    r*y=y*r := by
  apply sub_eq_zero.mp
  apply inj
  calc
    _ = ((d+r+r)*y-y*(d+r+r))-(d*y-y*d) := by noncomm_ring
    _ = _ := by rw [e,f]; simp
end Signed
end Jones.PlaneLift

#print axioms Jones.PlaneLift.ends
#print axioms Jones.PlaneLift.oneEnd
#print axioms Jones.PlaneLift.minimalShape
#print axioms Jones.PlaneLift.foldSquare
#print axioms Jones.PlaneLift.cycleReduce
#print axioms Jones.PlaneLift.boundaryReduce
#print axioms Jones.PlaneLift.twistedSquare
#print axioms Jones.PlaneLift.divide
#print axioms Jones.PlaneLift.symbol
#print axioms Jones.PlaneLift.product
