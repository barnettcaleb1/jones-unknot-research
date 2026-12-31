import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Finset.Card
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
Parts of the activity decomposition. The point model, grading, and block
ordering are supplied on paper. The two bounds compare different choices
of orders with the *same* homology.
-/
namespace Jones.ActivityBlocks
open Finset

def tag (s g : ℕ) : ℤ := if g=1 then 0 else 1-2*(s:ℤ)
def miss (s g : ℕ) : ℤ := if g=s then 1 else 0

/-- With the smoothing-dependent order the diagonal change in index
vanishes at a free toggle and has the activity sign otherwise. -/
theorem price (x g : ℕ) (a : x ≤ 1) (b : g ≤ 1) :
    1-(x:ℤ)-miss (1-x) g = if g=1 then 0 else 1-2*(x:ℤ) := by
  unfold miss
  split_ifs <;> omega

theorem leading (s g y : ℕ) (a : s ≤ 1) (b : g ≤ 1) (c : y ≤ 1)
    (ne : g ≠ y) :
    tag s g < tag s y ↔ miss s g = 0 := by
  unfold tag miss
  split_ifs <;> omega

/-- Signed corrections at the activity vertex. -/
theorem jump (a a' i i' r cost n : ℤ)
    (start : 2*a=n+i) (change : i'=i+r-2*cost)
    (corrected : 2*a'=n+i'+r-2*cost) :
    a'=a+r-2*cost := by omega

/-- A pivot k lost on going from R to its neighbor changes exactly
one other tree membership. -/
theorem xor_pair {E : Type*} (R R' B B' : E → Bool) (j k : E)
    (state : ∀ e, R e ≠ R' e ↔ e=j)
    (pivot : ∀ e, B e ≠ B' e ↔ e=k) (diff : j≠k) (e : E) :
    xor (R e) (B e) ≠ xor (R' e) (B' e) ↔ e=j ∨ e=k := by
  rw [← state, ← pivot]
  have h : ¬(R e ≠ R' e ∧ B e ≠ B' e) := by rw [state, pivot]; grind
  revert h
  generalize R e = r; generalize R' e = s; generalize B e = b; generalize B' e = c
  cases r <;> cases s <;> cases b <;> cases c <;> decide

theorem same_color (u v : ℕ) (p q a a' : ℤ)
    (exchange : q-p=(u:ℤ)-v)
    (score : a'-a=1+q-p) : a'=a+1 ↔ u=v := by omega

/-- Earliest nonzero coordinate of a linear combination.
No term with a strictly later pivot contributes at the first one. -/
theorem first_coord {J K : Type*} [LinearOrder J] [Field K] (f : J → J → K)
    (c : J → K) (s : Finset J) (i : J) (member : i ∈ s)
    (least : ∀ j ∈ s, i ≤ j) (upper : ∀ j, i < j → f j i = 0)
    (diag : f i i = 1) :
    ∑ j ∈ s, c j * f j i = c i := by
  rw [sum_eq_single_of_mem i member, diag, mul_one]
  intro j hj ne
  rw [upper j (lt_of_le_of_ne (least j hj) (Ne.symm ne)), mul_zero]

/-- Rank accounting for a split chain filtration.
A and B are the dimensions of the two sides of the quotient.
C and D are their bounds in the associated graded. -/
theorem quotient_bounds (A B C D r out acc : ℕ)
    (up : A ≤ C) (dn : D ≤ B)
    (old : out + B = A) (cap : acc+D=C) (d : r+D=B) :
    out ≤ acc ∧ acc-out=(C-A)+r := by omega

/-- Two neighbors can cover at most their combined size at this height. -/
theorem isolate (h prev next trueH prevH nextH incoming outgoing x y : ℕ)
    (slots : h=trueH+incoming+outgoing)
    (before : prev=prevH+x+incoming) (after : next=nextH+outgoing+y) :
    h-prev-next ≤ trueH ∧ trueH ≤ h := by omega

/-- An entire alternating prefix deficit has a fixed sign. -/
theorem prefix_sum (u v : ℤ → ℤ) (k : ℤ → ℤ)
    (sl : ∀ i, u i = v i + k (i-1)+k i)
    (lo : k (-1)=0) (n : ℕ) :
    ∑ j ∈ range n, (-1:ℤ)^j*(u j - v j) =
      -(-1:ℤ)^n*k ((n:ℤ)-1) := by
  induction n with
  | zero => simp [lo]
  | succ n ih =>
    rw [sum_range_succ, ih, sl, pow_succ]
    push_cast
    rw [add_sub_cancel_right]
    ring

theorem overlap {I : Type*} [Fintype I] (e o a b : I → ℕ)
    (p : ∀ i, e i ≤ a i) (q : ∀ i, o i ≤ b i)
    (fixed : ∀ i, e i ≤ o i) (length : 3 ≤ ∑ i, e i) :
    3 ≤ ∑ i, min (a i) (b i) := by
  apply length.trans
  apply Finset.sum_le_sum
  intro i _
  exact le_min (p i) ((fixed i).trans (q i))

end Jones.ActivityBlocks

#print axioms Jones.ActivityBlocks.price
#print axioms Jones.ActivityBlocks.leading
#print axioms Jones.ActivityBlocks.jump
#print axioms Jones.ActivityBlocks.xor_pair
#print axioms Jones.ActivityBlocks.same_color
#print axioms Jones.ActivityBlocks.first_coord
#print axioms Jones.ActivityBlocks.quotient_bounds
#print axioms Jones.ActivityBlocks.isolate
#print axioms Jones.ActivityBlocks.prefix_sum
#print axioms Jones.ActivityBlocks.overlap
