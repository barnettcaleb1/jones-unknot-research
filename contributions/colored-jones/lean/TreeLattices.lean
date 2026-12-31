import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring

/-!
The local modification at a single linear factor. In the pole case
keep the numerator over a common denominator w. The signs work
over any domain. The geometric application uses characteristic two.
-/
namespace Jones.TreeLattices
variable {R A : Type*} [CommRing R]

def numerator (w r : R) (x : A → R) : A → R := fun i => w * x i - r

theorem poleBoundary (w r t : R) (x : A → R) :
    numerator w (r+w*t) (fun i => x i + t) = numerator w r x := by
  funext i
  unfold numerator
  ring

theorem poleKernel [IsDomain R] [Nonempty A] (w r : R) (x : A → R) (hw : w ≠ 0) :
    numerator w r x = 0 ↔ ∃ t, r = w*t ∧ ∀ i, x i = t := by
  constructor
  · intro h
    have a : ∀ i, w*x i = r := fun i => sub_eq_zero.mp (congrFun h i)
    obtain ⟨j⟩ := (inferInstance : Nonempty A)
    exact ⟨x j, (a j).symm, fun i => mul_left_cancel₀ hw ((a i).trans (a j).symm)⟩
  · rintro ⟨t, rfl, ht⟩
    funext i
    simp [numerator, ht]

theorem commonResidue [Nonempty A] (w : R) (y : A → R) :
    (∃ (r : R) (x : A → R), numerator w r x = y) ↔
    ∀ i j, w ∣ y i - y j := by
  constructor
  · rintro ⟨r,x,rfl⟩ i j
    refine ⟨x i - x j, ?_⟩
    unfold numerator
    ring
  · intro h
    obtain ⟨j⟩ := (inferInstance : Nonempty A)
    choose x hx using (fun i => h i j)
    refine ⟨-y j, x, ?_⟩
    funext i
    rw [numerator, ← hx i]
    ring

theorem congruence [IsDomain R] [Fintype A] (w : R) (x : A → R) (hw : w ≠ 0) :
    (∃! r : R, (∑ i, x i) - w*r = 0) ↔ w ∣ ∑ i, x i := by
  constructor
  · rintro ⟨r,hr,_⟩
    exact ⟨r,sub_eq_zero.mp hr⟩
  · rintro ⟨r,hr⟩
    refine ⟨r, sub_eq_zero.mpr hr, ?_⟩
    intro s hs
    exact mul_left_cancel₀ hw ((sub_eq_zero.mp hs).symm.trans hr)

/-- With the ordinary tree pairing, the dual of the pole
modification imposes one congruence. -/
theorem residuePair [Fintype A] (w : R) (y : A → R) :
    (∀ (r : R) (x : A → R), w ∣ ∑ i, numerator w r x i * y i) ↔
      w ∣ ∑ i, y i := by
  constructor
  · intro h
    simpa [numerator] using h (-1) 0
  · rintro ⟨t, ht⟩ r x
    refine ⟨(∑ i, x i * y i) - r*t, ?_⟩
    simp only [numerator, sub_mul, mul_assoc, Finset.sum_sub_distrib,
      ← Finset.mul_sum, ht]
    ring

/-- On an edge the exterior change and the change in special pivot
count determine the jump in the level attached to the activity tree. -/
theorem edge (i d k m i' d' k' m' a : Int)
    (start : i = a + 2*d + 2*m-k)
    (finish : i' = a + 2*d' + 2*m'-k')
    (step : i' = i+1)
    (piv : (k' = k+1 ∧ (m'=m ∨ m'=m+1)) ∨
           (k' = k-1 ∧ (m'=m ∨ m'=m-1))) :
    (d'=d ∨ d'=d+1) ∧
    (m' - max (k'-k) 0) - m = -(d'-d) := by
  omega

/-- A jump has only two possible displacements. -/
theorem twoDirections (p q p' q' : Int) (c : p'+q'+1 = p+q)
    (one : p'=p ∨ q'=q) :
    (p'=p-1 ∧ q'=q) ∨ (p'=p ∧ q'=q-1) := by
  omega

end Jones.TreeLattices

#print axioms Jones.TreeLattices.poleBoundary
#print axioms Jones.TreeLattices.poleKernel
#print axioms Jones.TreeLattices.commonResidue
#print axioms Jones.TreeLattices.congruence
#print axioms Jones.TreeLattices.residuePair
#print axioms Jones.TreeLattices.edge
#print axioms Jones.TreeLattices.twoDirections
