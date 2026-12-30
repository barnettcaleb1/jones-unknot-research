import QuantumCuts
import HiddenFloor

/-!
# A window bound without the unknown ranks in the two directions

The discrepancy argument uses the error on the entire window once.
The final theorem combines the long-window case with the common factor
lower bounds. Positive exponents count the lengths of the actual bars.
-/
namespace Jones.Windows
open QuantumCuts Finset

variable {ι α β : Type*} [Fintype ι] [Fintype α] [Fintype β]

def count (a : α → ℤ) (L z : ℤ) := below a z - below a (z-L)
def zeroSlot (L z : ℤ) : ℤ := if z-L < 0 ∧ 0 ≤ z then 1 else 0
def demand (o : β → ℤ) (s m l z : ℤ) :=
  max (2 * count o (l+2) z + zeroSlot (l+2) z - s - 1 - m) 0

theorem bound (a : α → ℤ) (o : β → ℤ) (src dst : ι ↪ α) (e : ι → ℤ)
    (lower : LowerSums (fun i => a (dst i) - a (src i)) e)
    (size : Fintype.card α = 2 * Fintype.card ι + 1)
    (l m : ℤ) (Z : Finset ℤ)
    (error : ∀ z ∈ Z, 2*count o (l+2) z + zeroSlot (l+2) z - m ≤ count a (l+2) z) :
    (∑ z ∈ Z, demand o (Fintype.card ι) m l z) + ∑ i, min l (e i) ≤
      (Fintype.card ι : ℤ) * l := by
  apply add_le_of_le_sub_right
  refine le_trans ?_ (quantum_cuts a a src dst e lower l Z)
  apply sum_le_sum
  intro z hz
  have q := error z hz
  have h := partition a z
  unfold demand need count at *
  omega

/-- Use a window length l+2 above every exponent to pay the full cost. -/
theorem forced (a : α → ℤ) (o : β → ℤ) (src dst : ι ↪ α) (e : ι → ℤ)
    (lower : LowerSums (fun i => a (dst i) - a (src i)) e)
    (size : Fintype.card α = 2 * Fintype.card ι + 1)
    (l : ℤ) (Z : Finset ℤ)
    (unit : ∀ z ∈ Z, count a (l+2) z = 2*count o (l+2) z + zeroSlot (l+2) z)
    (cap : ∀ i, e i ≤ l) (L : HiddenFloor.Lengths) (v : ℤ)
    (mass : (∑ i, e i) = 2*(L.e:ℤ) + L.o + L.p)
    (bias : v = (L.o:ℤ) - L.p) :
    (∑ z ∈ Z, demand o (Fintype.card ι) 0 l z) + max (8 - |v|) (4 + |v|) ≤
      (Fintype.card ι : ℤ) * l := by
  have h := bound a o src dst e lower size l 0 Z (by
    intro z hz
    rw [unit z hz, sub_zero])
  have r : (∑ i, min l (e i)) = ∑ i, e i :=
    sum_congr rfl fun i _ => min_eq_right (cap i)
  obtain ⟨_, h₁, h₂⟩ := HiddenFloor.bounds L _ _ mass bias
  omega

#print axioms bound
#print axioms forced
end Jones.Windows
