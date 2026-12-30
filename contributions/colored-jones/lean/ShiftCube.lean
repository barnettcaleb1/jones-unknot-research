import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Group.Pi.Basic

/-!
# Formal cancellation under any finite list of bidegree shifts

Vertices are finite subsets. A coefficient moves from S to S ∪ {i}
if i is absent. Pull back at the target to define the map. Each
coordinate contracts the entire block and commutes with the marked
differential on the seed. This is an algebraic construction only.
-/
namespace Jones.ShiftCube

variable {ι A : Type*} [DecidableEq ι] [AddCommGroup A]
open Finset

def arrow (i : ι) (v : Finset ι → A) (s : Finset ι) : A :=
  if i ∈ s then v (s.erase i) else 0

def back (i : ι) (v : Finset ι → A) (s : Finset ι) : A :=
  if i ∈ s then 0 else v (insert i s)

theorem square (i : ι) (v : Finset ι → A) :
    arrow i (arrow i v) = 0 := by
  funext s
  simp [arrow]

theorem contracts (i : ι) (v : Finset ι → A) :
    arrow i (back i v) + back i (arrow i v) = v := by
  funext s
  by_cases h : i ∈ s
  · simp [arrow, back, h, insert_erase h]
  · simp [arrow, back, h]

theorem independent (i j : ι) (v : Finset ι → A) :
    arrow i (arrow j v) = arrow j (arrow i v) := by
  by_cases h : i = j
  · rw [h]
  funext s
  by_cases a : i ∈ s <;> by_cases b : j ∈ s <;>
    simp [arrow, h, Ne.symm h, a, b, erase_right_comm]

theorem marked (i : ι) (v : Finset ι → A) (d : A →+ A) :
    arrow i (d ∘ v) = d ∘ arrow i v := by
  funext s
  by_cases h : i ∈ s <;> simp [arrow,h]

def shift (w : ι → ℤ) (s : Finset ι) (a : ℤ) := a + ∑ i ∈ s, w i

theorem shift_step (w : ι → ℤ) (s : Finset ι) (i : ι) (h : i ∉ s) (a : ℤ) :
    shift w (insert i s) a = shift w s a + w i := by
  unfold shift
  rw [sum_insert h]
  omega

theorem euler_step (w q : ι → ℤ) (s : Finset ι) (i : ι) (h : i ∉ s)
    (hw : w i = 1) (hq : q i = 0) (a b : ℤ) :
    shift q (insert i s) b = shift q s b ∧
    shift w (insert i s) a = shift w s a + 1 := by
  rw [shift_step w s i h, shift_step q s i h, hw, hq, add_zero]
  exact ⟨rfl,rfl⟩

omit [DecidableEq ι] in
theorem translate (w q : ι → ℤ) (s : Finset ι)
    (a b h k l : ℤ) (height : k-h = 3) (length : b-a = 2+l) :
    shift w s k - shift w s h = 3 ∧
    (shift q s b - shift w s k) - (shift q s a - shift w s h) = l-1 := by
  unfold shift
  omega

/-- A reflected copy reverses the shift in Alexander grading.
Both choices have the required parity. The integer shift in D is
independent of the reflection. -/
theorem lifted_parity (A q d : ℤ) (eq : A%2 = q%2) :
    (A+d%2)%2 = (q+d)%2 ∧ (-A-d%2)%2 = (q+d)%2 := by omega

/-- The height assignment for an arbitrary reduced seed. For a
linear arrow the chosen labels (source 0, target 1) are required.
Longer arrows automatically have enough height. -/
def height (d b p : ℤ) := 8*d + 4*b + p%2

theorem place (d b p d' b' p' l : ℤ)
    (m : 0 ≤ b ∧ b ≤ 1) (n : 0 ≤ b' ∧ b' ≤ 1)
    (pos : 1 ≤ l) (delta : d'-d = l-1)
    (linear : l = 1 → b = 0 ∧ b' = 1) (odd : p'%2 ≠ p%2) :
    let h := height d b p
    let k := height d' b' p'
    3 ≤ k-h ∧ (k-h)%2 = 1 ∧ (d'+k)-(d+h) = k-h-1+l := by
  simp only [height]
  omega

/-- Identify the two additive spaces by the variable swap. The
correction in the square on the second copy is written in the
opposite order, up to the mixed-derivative homotopy. -/
def exchange (c : A → A) (x : A × A) : A × A := (x.2 + c x.2, x.1)

theorem exchange_square (c c' bd : A → A) (x : A × A)
    (mixed : ∀ z, c z = c' z + bd z) :
    exchange c (exchange c x) = (x.1 + c x.1, x.2 + c' x.2 + bd x.2) := by
  simp only [exchange, mixed x.2, add_assoc]

#print axioms place
#print axioms exchange_square
#print axioms square
#print axioms contracts
#print axioms independent
#print axioms marked
#print axioms shift_step
#print axioms euler_step
#print axioms translate
#print axioms lifted_parity
end Jones.ShiftCube
