import DiagonalLength
import Mathlib.Tactic.Linarith

/-!
# Discrete change of slope of the concordance function

Sample a symmetric profile at j/n, multiplying its values by n.
The second difference gives left slope minus right slope if the grid
contains every breakpoint. The inequality holds on arbitrary grids.
-/
namespace Jones.SlopeBudget
open Finset

def bend (h : ℕ → ℤ) (j : ℕ) := 2*h (j+1) - h j - h (j+2)

def partialSum (h : ℕ → ℤ) (m : ℕ) :=
  ∑ j ∈ range m, ((j:ℤ) + 1)*bend h j

theorem telescope (h : ℕ → ℤ) (m : ℕ) :
    partialSum h m = ((m:ℤ)+1)*h m - m*h (m+1) - h 0 := by
  induction m with
  | zero => simp [partialSum]
  | succ m ih =>
    unfold partialSum at *
    rw [sum_range_succ, ih, bend, Nat.cast_succ]
    ring

theorem center (h : ℕ → ℤ) (m : ℕ) (zero : h 0 = 0)
    (sym : h (m+2) = h m) :
    2 * partialSum h m + ((m:ℤ)+1) * bend h m = 2 * h (m+1) := by
  rw [telescope, bend, zero, sym]
  ring

def variation (u : ℕ → ℤ) (m : ℕ) :=
  2 * (∑ j ∈ range m, ((j:ℤ)+1)*|bend u j|) + ((m:ℤ)+1)*|bend u m|

theorem le_cost (h g : ℕ → ℤ) (m : ℕ) (zh : h 0 = 0) (zg : g 0 = 0)
    (sh : h (m+2) = h m) (sg : g (m+2) = g m)
    (ch : ∀ j ≤ m, 0 ≤ bend h j) (cg : ∀ j ≤ m, 0 ≤ bend g j) :
    variation (fun i => h i - g i) m ≤ 2 * (h (m+1) + g (m+1)) := by
  have pt (j : ℕ) (hj : j ≤ m) :
      ((j:ℤ)+1)*|bend (fun i => h i - g i) j| ≤
      ((j:ℤ)+1)*bend h j + ((j:ℤ)+1)*bend g j := by
    rw [← mul_add]
    apply mul_le_mul_of_nonneg_left _ (by omega)
    have a := ch j hj
    have b := cg j hj
    simp only [bend] at a b ⊢
    exact abs_le.mpr (by constructor <;> omega)
  have u := Finset.sum_le_sum (s := range m) fun j hj =>
    pt j (le_of_lt (mem_range.mp hj))
  rw [sum_add_distrib] at u
  have v := center h m zh sh
  have w := center g m zg sg
  unfold partialSum at v w
  unfold variation
  linarith only [u, v, w, pt m le_rfl]

theorem mirror_bound (h g : ℕ → ℤ) (m : ℕ) (T v : ℤ)
    (zh : h 0 = 0) (zg : g 0 = 0) (sh : h (m+2) = h m) (sg : g (m+2) = g m)
    (ch : ∀ j ≤ m, 0 ≤ bend h j) (cg : ∀ j ≤ m, 0 ≤ bend g j)
    (k : ((m:ℤ)+1)*T + v = 2*h (m+1))
    (mk : ((m:ℤ)+1)*T - v = 2*g (m+1)) :
    variation (fun i => h i - g i) m ≤ 2 * (((m:ℤ)+1)*T) := by
  rw [(DiagonalLength.mirror k mk).1]
  exact le_cost h g m zh zg sh sg ch cg

#print axioms telescope
#print axioms center
#print axioms le_cost
#print axioms mirror_bound
end Jones.SlopeBudget
