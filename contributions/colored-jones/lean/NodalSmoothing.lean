import Mathlib.Tactic.Ring
import Mathlib.Data.Int.Order.Basic

/-!
Weights in the lift from a reduced node to every finite thickening.
All quadratic local energies below are doubled. The formal chart and
descent arguments are given in the companion paper.
-/
namespace Jones.NodalSmoothing

def energy (j : ℤ) := j * (j - 1)

theorem energyBounds (j : ℤ) :
    0 ≤ energy j ∧ (energy j = 0 ↔ j = 0 ∨ j = 1) := by
  unfold energy
  constructor
  · by_cases hj : j ≤ 0
    · exact Int.mul_nonneg_of_nonpos_of_nonpos hj (by omega)
    · exact Int.mul_nonneg (by omega) (by omega)
  · rw [mul_eq_zero]
    omega

theorem onInterval (d l : ℤ) (hl : l ≤ d) (hu : d ≤ l+1) :
    energy d = 2*l*d - l*(l+1) := by
  have hd : d = l ∨ d = l+1 := by omega
  rcases hd with rfl | rfl <;> unfold energy <;> ring

theorem faceFrame (s l b h v : ℤ) :
    (b + s*(l+1)) - (h+s*v) + s*(v-(l+1)) = b-h := by
  ring

theorem monomialRestriction (b b' μ μ' : ℤ) :
    (-μ-b) - (b'-b) = (-μ'-b')+(μ'-μ) := by
  ring

theorem facetPath (a b c d : ℤ) (hab : a ≤ b) (hbc : b ≤ c)
    (had : a ≤ d) (hdc : d ≤ c) :
    (b-a).toNat + (c-b).toNat = (d-a).toNat + (c-d).toNat := by
  omega

theorem seriesShift (j l : ℤ) :
    energy (j+l) - 2*l*(j+l) + l*(l+1) = energy j := by
  unfold energy
  ring

theorem localInsertion (old d j : ℤ) :
    old + 2*j*d + energy d + energy j = old + energy (d+j) := by
  unfold energy
  ring

theorem survivingIndices (l d j old lo : ℤ)
    (hl : l ≤ d) (hu : d ≤ l+1) (hw : lo ≤ old) :
    old + energy (d+j) = lo →
      old = lo ∧ (j = -l-1 ∨ j = -l ∨ j = 1-l) := by
  intro h
  obtain ⟨hn, hz⟩ := energyBounds (d+j)
  have hz' := hz.mp (by omega)
  omega

theorem doubleInsertion (old d j : ℤ) :
    old + 4*j*d + 2*energy d + 2*energy j = old + 2*energy (d+j) := by
  unfold energy
  ring

theorem doubledPath (μ μ' μ'' i j : ℤ) :
    (μ'-μ+energy i) + (μ''-μ'+energy j) =
      (μ''-μ)+energy j+energy i := by
  ring

theorem reflectedEdge (m s d : ℤ) :
    2*(s-m)*(-d) + s*energy (-d) = 2*m*d + s*energy d := by
  unfold energy
  ring

theorem fixedWeight (qhh qhc qcc : ℤ) :
    (qhh - 2*qhc + qcc) - 2*(qhh - qhc) = qcc - qhh := by
  ring

end Jones.NodalSmoothing

#print axioms Jones.NodalSmoothing.energyBounds
#print axioms Jones.NodalSmoothing.onInterval
#print axioms Jones.NodalSmoothing.faceFrame
#print axioms Jones.NodalSmoothing.monomialRestriction
#print axioms Jones.NodalSmoothing.facetPath
#print axioms Jones.NodalSmoothing.seriesShift
#print axioms Jones.NodalSmoothing.localInsertion
#print axioms Jones.NodalSmoothing.survivingIndices
#print axioms Jones.NodalSmoothing.doubleInsertion
#print axioms Jones.NodalSmoothing.doubledPath
#print axioms Jones.NodalSmoothing.reflectedEdge
#print axioms Jones.NodalSmoothing.fixedWeight
