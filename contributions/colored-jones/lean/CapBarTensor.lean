import Mathlib.Tactic.Ring
import Mathlib.Algebra.BigOperators.Ring.Finset

/-! Tensor two elementary arrows of lengths j ≤ k. Choose the sign
of the second target so that the first source has two positive entries.
Then r = v^j and m = v^(k-j). -/
namespace Jones.CapBarTensor
variable {R : Type*} [CommRing R]
abbrev Four (R : Type*) := R × R × R × R

def tensor (r m : R) (p : Four R) : Four R :=
  let (s,x,y,_) := p
  (0, r*s, r*m*s, r*y-r*m*x)

def pair (r : R) (p : Four R) : Four R :=
  let (s,_,y,_) := p
  (0, r*s, 0, r*y)

def shear (m : R) (p : Four R) : Four R :=
  let (s,x,y,t) := p
  (s,x,y-m*x,t)

theorem undo (m : R) (p : Four R) : shear (-m) (shear m p) = p := by
  rcases p with ⟨s,x,y,t⟩
  simp [shear]

theorem split (r m : R) (p : Four R) :
    shear m (tensor r m p) = pair r (shear m p) := by
  rcases p with ⟨s,x,y,t⟩
  ext <;> simp [tensor, shear, pair] <;> ring

def live (j k : ℕ) : ℕ := if j ≤ k then 1 else 0

theorem min_live (j k l : ℕ) :
    live j (min k l) = live j k * live j l := by
  unfold live
  simp only [le_min_iff]
  split_ifs <;> simp_all

/-- Include one free line in each factor, and two arrows per pair. -/
theorem product {α β : Type*} (x : Finset α) (y : Finset β)
    (j : ℕ) (r : α → ℕ) (s : β → ℕ) :
    1 + 2*((∑ a ∈ x, live j (r a)) + (∑ b ∈ y, live j (s b)) +
        2*(∑ a ∈ x, ∑ b ∈ y, live j (min (r a) (s b)))) =
    (1+2*(∑ a ∈ x, live j (r a))) * (1+2*(∑ b ∈ y, live j (s b))) := by
  simp_rw [min_live, ← Finset.mul_sum, ← Finset.sum_mul]
  ring

#print axioms undo
#print axioms split
#print axioms min_live
#print axioms product

end Jones.CapBarTensor
