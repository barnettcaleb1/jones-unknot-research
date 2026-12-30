import Mathlib.LinearAlgebra.Pi
import Mathlib.Algebra.BigOperators.Module
import Mathlib.Algebra.CharP.Basic
import Mathlib.Data.Fintype.Prod

/-!
# Two-colour saddles with a marked circle

After separating the roots, let I index colourings on the one-circle side,
including all unchanged circles. The two-circle side gains a free Bool.
If the saddle meets the mark, take the continuing colour to be fixed.
The assumption on support is a statement about *matrix coefficients*
between the point masses. It is an input from geometry.
-/
namespace Jones.ColourEdge

variable {K I J : Type*} [Field K] [Fintype I] [DecidableEq I]

/-- Recover a coordinate of a linear map from its point-mass coefficients. -/
theorem project (L : (I → K) →ₗ[K] (J → K)) (f : I → K) (j : J) :
    L f j = ∑ i, f i * L (Pi.single i 1) j := by
  have h : f = ∑ i, f i • Pi.single i (1 : K) := by
    funext x
    simp [Finset.sum_apply, Pi.single_apply]
  conv => lhs; rw [h]
  simp [map_sum, Finset.sum_apply]

/-- At most one input colouring contributes to this output. -/
theorem one_input (L : (I → K) →ₗ[K] (J → K)) (j : J) (i : I)
    (h : ∀ x, x ≠ i → L (Pi.single x 1) j = 0) (f : I → K) :
    L f j = f i * L 1 j := by
  have step (u : I → K) : L u j = u i * L (Pi.single i 1) j := by
    rw [project, Finset.sum_eq_single_of_mem i (Finset.mem_univ i)]
    intro x _ hx
    rw [h x hx, mul_zero]
  rw [step f, step 1, Pi.one_apply, one_mul]

/-- The new label must copy the continuing one. This includes constant
colour functions, as at the marked circle. -/
def paired (col : I → Bool) (i : I) := (i, col i)

omit [Fintype I] [DecidableEq I] in
theorem matching (col : I → Bool) (i : I) :
    (∃! j : I × Bool, j.1 = i ∧ j.2 = col i) ∧
    (∃ j : I × Bool, j.1 = i ∧ j.2 ≠ col i) := by
  exact ⟨⟨paired col i, ⟨rfl,rfl⟩, fun _ h => Prod.ext h.1 h.2⟩,
    ⟨(i, !(col i)), rfl, by simp⟩⟩

theorem merge (col : I → Bool) (L : (I × Bool → K) →ₗ[K] (I → K))
    (support : ∀ i j, j ≠ paired col i → L (Pi.single j 1) i = 0)
    (unit : L 1 = 1) (f : I × Bool → K) (i : I) :
    L f i = f (paired col i) := by
  rw [one_input L i (paired col i) (support i), unit, Pi.one_apply, mul_one]

/-- The roots can have an arbitrary common translate u. -/
def root (u T : K) (b : Bool) := if b then u + T else u

variable [CharP K 2]

theorem twice (x : K) : x + x = 0 := by
  rw [← two_mul, CharP.ofNat_eq_zero K 2, zero_mul]

theorem other (u T : K) (b : Bool) :
    root u T b + root u T (!b) = T := by
  cases b <;> simp [root, ← add_assoc, twice, add_right_comm u T u]

/-- Support alone forces the missing coefficient in the split of 1.
Only one colouring on the single-circle side is needed. -/
theorem split (col : I → Bool) (L : (I → K) →ₗ[K] (I × Bool → K))
    (support : ∀ i j, j ≠ paired col i → L (Pi.single i 1) j = 0)
    (u T c : K) (ht : T ≠ 0) (i₀ : I)
    (unit : ∀ i b, L 1 (i,b) = root u T (col i) + root u T b + c*T) :
    c = 1 ∧ ∀ (f : I → K) i b,
      L f (i,b) = if b = col i then T * f i else 0 := by
  have off (f : I → K) (i : I) (b : Bool) (h : b ≠ col i) :
      L f (i,b) = 0 := by
    rw [project]
    apply Finset.sum_eq_zero
    intro x _
    rw [support x _ (by
      intro eq
      have hx : i = x := congrArg Prod.fst eq
      subst x
      exact h (congrArg Prod.snd eq)), mul_zero]
  have eq := off 1 i₀ (!(col i₀)) (by simp)
  rw [unit, other] at eq
  have hc : c = 1 := by
    apply mul_right_cancel₀ ht
    rw [one_mul]
    exact add_left_cancel (eq.trans (twice T).symm)
  refine ⟨hc, ?_⟩
  intro f i b
  split
  · next hb =>
      subst b
      rw [one_input L _ i (fun x hx => support x _ (by
        intro eq'
        exact hx (congrArg Prod.fst eq').symm)), unit, twice, zero_add,
        hc, one_mul, mul_comm]
  · next hb => exact off f i b hb

#print axioms project
#print axioms one_input
#print axioms matching
#print axioms merge
#print axioms twice
#print axioms other
#print axioms split
end Jones.ColourEdge
