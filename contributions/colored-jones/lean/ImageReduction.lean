import Mathlib.Algebra.Group.Subgroup.Ker
import Mathlib.Algebra.Group.Hom.End
import Mathlib.Tactic.Abel
import Mathlib.Data.Int.Order.Basic

/-! The vertical image in a double complex. Heights are integers so that
both deletion and contraction can be compared without truncated differences. -/
namespace Jones.ImageReduction

theorem transfer (i a d k j : ℤ) (src : a-i = -d)
    (tgt : a+k-(i+1) = -(d+j)) (kp : 0 ≤ k) (jp : 0 ≤ j) :
    (k = 0 ∧ j = 1) ∨ (k = 1 ∧ j = 0) := by omega

theorem contraction (m n r j s : ℤ) (pos : m=1)
    (smaller : s = (r-n)+(j-(m-n))) : s+1 = r+j := by omega

theorem deletion (r n j s : ℤ) (nonColoop : n=r)
    (smaller : s=n+j) : s = r+j := by omega

theorem firstPage (j t i i' u jump : ℤ)
    (source : i=u+j) (target : i'=u+t)
    (vertical : i'=i+1) (filtered : t=j+jump) : jump=1 := by omega

section Linear
variable {M : Type*} [AddCommGroup M]
variable (d u : M →+ M)

theorem imageComplex (anti : ∀ x, d (u x) = -u (d x)) {x : M}
    (hx : x ∈ u.range) : d x ∈ u.range := by
  obtain ⟨y,rfl⟩ := hx
  exact ⟨-d y, by rw [map_neg, anti]⟩

theorem cycleOnImage (sq : ∀ x, u (u x) = 0) {x : M}
    (hx : x ∈ u.range) : (d+u) x = d x := by
  obtain ⟨y,rfl⟩ := hx
  simp [sq]

/-- In the cutoff quotient by the image, a cycle maps to a
boundary precisely when represented by an image cycle. -/
theorem imageKernel (sq : ∀ x, d (d x) = 0) {x : M} (hx : d x = 0) :
    (∃ y, x - d y ∈ u.range) ↔
      ∃ z, z ∈ u.range ∧ d z = 0 ∧ ∃ y, x = z + d y := by
  constructor
  · rintro ⟨y, hy⟩
    exact ⟨_, hy, by rw [map_sub, hx, sq, sub_zero], y, by abel⟩
  · rintro ⟨z, hz, _, y, rfl⟩
    exact ⟨y, by rwa [add_sub_cancel_right]⟩

end Linear

def one (a c : ℤ) : ℤ := if a ≤ c then 1 else 0

theorem connectingRank (a c r : ℤ) :
    one a c - one a (min r c) =
      if r < a ∧ a ≤ c then 1 else 0 := by
  unfold one
  split_ifs <;> omega

theorem kernelRank (a c r : ℤ) :
    one a r - one a (min r c) =
      if c < a ∧ a ≤ r then 1 else 0 := by
  unfold one
  split_ifs <;> omega

theorem correctionSize (c r : ℤ) :
    max 0 (r-c) + max 0 (c-r) = max (r-c) (c-r) := by omega

theorem partialEuler (a c : ℤ) :
    (one a 0 - one a c) - (one (a+1) 0 - one (a+1) c) =
    (if a=0 then 1 else 0) - (if a=c then 1 else 0) := by
  unfold one
  split_ifs <;> omega

theorem saturation (p m r c : ℤ) (hp : 0 ≤ p) (hm : 0 ≤ m)
    (moment : p-m=r)
    (eq : p+m+max (r-c) (c-r) = max c (-c)) :
    p=0 ∨ m=0 := by omega

theorem calibrated (p m r : ℤ) (hp : 0 ≤ p) (hm : 0 ≤ m) :
    p+m+max r (-r) = 0 ↔ p=0 ∧ m=0 ∧ r=0 := by omega

end Jones.ImageReduction

#print axioms Jones.ImageReduction.transfer
#print axioms Jones.ImageReduction.contraction
#print axioms Jones.ImageReduction.deletion
#print axioms Jones.ImageReduction.firstPage
#print axioms Jones.ImageReduction.imageComplex
#print axioms Jones.ImageReduction.cycleOnImage
#print axioms Jones.ImageReduction.imageKernel
#print axioms Jones.ImageReduction.connectingRank
#print axioms Jones.ImageReduction.kernelRank
#print axioms Jones.ImageReduction.correctionSize
#print axioms Jones.ImageReduction.partialEuler
#print axioms Jones.ImageReduction.saturation
#print axioms Jones.ImageReduction.calibrated
