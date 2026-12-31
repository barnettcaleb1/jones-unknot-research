import Mathlib.Tactic.Ring

/-!
Translation, integral edge weights, and passage to the minimum face
in the affine triangulation. The geometrical resolutions are separate.
-/
namespace Jones.NodalLattice

def edge (s d : ℤ) := s * (d^2-d)

theorem translate (s d e : ℤ) :
    edge s (d+e) = edge s d + edge s e + 2*s*d*e := by
  unfold edge
  ring

theorem reversal (s d : ℤ) :
    edge s (-d) = edge s d + 2*s*d := by
  unfold edge
  ring

theorem integral (s d : ℤ) : ∃ j : ℤ, edge s d = 2*j := by
  have hp : ∃ k : ℤ, d=2*k ∨ d=2*k+1 := by
    exact ⟨d/2, by omega⟩
  obtain ⟨k, hk|hk⟩ := hp
  · refine ⟨s*k*(2*k-1),?_⟩
    unfold edge
    rw [hk]
    ring
  · refine ⟨s*k*(2*k+1),?_⟩
    unfold edge
    rw [hk]
    ring

theorem rayOrder (s d : ℤ) (l : -1 ≤ d) (h : d ≤ 1) :
    edge s d = -2*s*min 0 d := by
  have hd : d = -1 ∨ d = 0 ∨ d = 1 := by omega
  rcases hd with h|h|h <;> subst d <;> simp [edge]
  ring

theorem turn (s d : ℤ) :
    s * min 0 (-d) = s * min 0 d - s*d := by
  have h : min 0 (-d) = min 0 d - d := by omega
  rw [h]
  ring

theorem baseChange (s d m j : ℤ) :
    m + s*d + s*(j-d) = m + s*j := by ring

theorem homogeneousCell (r p q : ℕ) (h : p ≤ q) (k : q ≤ r) :
    p+(r-q) ≤ r ∧ (p=0 → p+(r-q)=r-q) := by omega

theorem flags (p q r : ℤ) (hp : p ≤ q) (hq : q ≤ r) :
    (r=p) ↔ q=p ∧ r=q := by omega

theorem survivingFace (p q r : ℤ) (hr : r = min p q) :
    (r=p ↔ p ≤ q) ∧ (r=q ↔ q ≤ p) := by omega

theorem telescoping (a b c : ℤ) :
    (c-b)+(b-a)=c-a := by ring

end Jones.NodalLattice

#print axioms Jones.NodalLattice.translate
#print axioms Jones.NodalLattice.reversal
#print axioms Jones.NodalLattice.integral
#print axioms Jones.NodalLattice.rayOrder
#print axioms Jones.NodalLattice.turn
#print axioms Jones.NodalLattice.baseChange
#print axioms Jones.NodalLattice.homogeneousCell
#print axioms Jones.NodalLattice.flags
#print axioms Jones.NodalLattice.survivingFace
#print axioms Jones.NodalLattice.telescoping
