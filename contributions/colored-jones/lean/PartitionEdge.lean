import Mathlib.Algebra.Field.Basic
import Mathlib.Tactic.Ring

/-! Indexing and interval checks for the extremal partition complex. -/
namespace Jones.PartitionEdge

def score (p g d : ℤ) := p-g+d

theorem grade (A C i d M : ℤ) (hd : d=C+i-(A-M)) :
    i = d-C+A-M := by omega

theorem sectorBound (s d H u h : ℤ)
    (hH : H=s+u-h) (hu : u ≤ d) (hh : 0 ≤ h) :
    H ≤ s+d ∧ (H=s+d ↔ u=d ∧ h=0) := by omega

theorem excess (p g d r : ℤ) :
    score p g d = r + (p - (r-d)) - g := by
  unfold score
  omega

theorem splitImproves (p g d p' g' : ℤ)
    (hp : p'=p) (hg : g' ≤ g) :
    score p g d < score p' g' (d+1) := by
  unfold score
  omega

theorem defect (p g d f r h : ℤ) (mono : p-(r-d) ≤ f-h)
    (nonneg : g ≥ 0) :
    score p g d ≤ r + (f-h) ∧
      (score p g d = r + (f-h) ↔ p-(r-d) = f-h ∧ g=0) := by
  unfold score
  omega

def ties (n : ℤ) : ℕ := if n=1 then 1 else 0

theorem splitCost (p g d x y : ℤ) :
    score p g d = score (p-x) (g-y) (d+1) ↔ x-y=1 := by
  unfold score
  omega

theorem twoPairs (x y : ℤ) (hx : x ≤ 1) (hy : y ≤ 1)
    (eq : x+y=2) : ties x + ties y = 2 := by
  unfold ties
  split <;> split <;> omega

theorem oneTriple (x y z : ℤ) (hx : x ≤ 1) (hy : y ≤ 1) (hz : z ≤ 1)
    (eq : x+y+z=2) : ties x + ties y + ties z = 2 := by
  unfold ties
  split <;> split <;> split <;> omega

theorem cancellation {G : Type} [AddCommGroup G] (a : G) (ha : a+a=0)
    (x y z : ℤ) (hx : x ≤ 1) (hy : y ≤ 1) (hz : z ≤ 1) (eq : x+y+z=2) :
    (ties x + ties y + ties z) • a = 0 := by
  rw [oneTriple x y z hx hy hz eq, two_nsmul, ha]

theorem interiorGap (s d ext : ℤ) (h : 2*(d+1) ≤ 2*ext) :
    s-ext+d < s := by omega

theorem hilbertFactor {F : Type} [Field F] (q : F) (h : q ≠ 0) (j : F) :
    q*(2-q-q⁻¹-j) = -(1+(j-2)*q+q^2) := by
  have eq := mul_inv_cancel₀ h
  calc
    _ = -(1+(j-2)*q+q^2)+(1-q*q⁻¹) := by ring
    _ = _ := by rw [eq]; ring

end Jones.PartitionEdge

#print axioms Jones.PartitionEdge.grade
#print axioms Jones.PartitionEdge.sectorBound
#print axioms Jones.PartitionEdge.excess
#print axioms Jones.PartitionEdge.splitImproves
#print axioms Jones.PartitionEdge.defect
#print axioms Jones.PartitionEdge.splitCost
#print axioms Jones.PartitionEdge.twoPairs
#print axioms Jones.PartitionEdge.oneTriple
#print axioms Jones.PartitionEdge.cancellation
#print axioms Jones.PartitionEdge.interiorGap
#print axioms Jones.PartitionEdge.hilbertFactor
