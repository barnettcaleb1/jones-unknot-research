import Mathlib.Tactic.Ring
import Mathlib.Tactic.FinCases
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.Algebra.BigOperators.Fin

/-!
# The local diagonal change for a tracked crossing

The variable of the first strand is x and that of the second strand
is y, with h a chosen half. Matrices multiply on the right in crossing
order. The two coordinates are read modulo (x) and (y), respectively.
We prove the identities before that row reduction. The identification
of the spin tensor and the assembly of a tangle remain on paper.
-/

namespace Jones.CrossingGauge
variable {R : Type*} [CommRing R]
abbrev Mat (R : Type*) := Matrix (Fin 2) (Fin 2) R

def diag (u v : R) : Mat R := !![u, 0; 0, v]
def fox (x y : R) : Mat R := !![1, -y; 0, 1+x]
def spin (h x y : R) : Mat R := !![1+h*y, -y; 0, 1+h*x]

/-- On the traceless interaction, the diagonal value on single
occupancy is a quarter, and that on the vacuum is minus a quarter. -/
theorem extraction (h x y : R) (half : 2*h = 1) :
    1 + diag y x * (!![h*h, -1; 0, h*h] - diag (-(h*h)) (-(h*h))) =
      spin h x y := by
  have q : h*h - -(h*h) = h := by
    calc
      _ = (2*h)*h := by ring
      _ = h := by rw [half, one_mul]
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [spin, diag, q] <;> ring

/-- Both matrices send changes of representatives into changes of
representatives. Each column in the left products is scaled by the
modulus of the corresponding input coordinate. -/
theorem row_reduction (h x y : R) (hy : y^2 = 0) :
    fox x y * diag x y = diag x y * diag 1 (1+x) ∧
    spin h x y * diag x y = diag x y * diag (1+h*y) (1+h*x) := by
  constructor <;> ext i j <;> fin_cases i <;> fin_cases j <;>
    simp [diag, fox, spin, Matrix.mul_apply, Fin.sum_univ_two, ← pow_two, hy] <;> ring

/-- The common prefix in the ordering has been factored out. -/
theorem forward (h x y : R) (half : 2*h = 1) (hx : x^2 = 0) :
    fox x y * diag (1+h*y) 1 = diag 1 (1+h*x) * spin h x y := by
  have sq : 1 + x = (1+h*x)*(1+h*x) := by
    calc
      _ = 1 + (2*h)*x + h^2*x^2 := by rw [half, hx]; ring
      _ = _ := by ring
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [diag, fox, spin, Matrix.mul_apply, Fin.sum_univ_two, sq]

/-- Consecutive opposite labels cancel in the product of prefix
factors. On the second row of the pair the extra prefix factor is
one modulo that row's variable. -/
theorem opposite (h x : R) (hx : x^2 = 0) :
    (1+h*x)*(1+h*(-x)) = 1 ∧
    ∀ a : R, (1+h*x)*a - a = (-x)*(-h*a) := by
  constructor
  · calc
      _ = 1 - h^2*x^2 := by ring
      _ = 1 := by rw [hx]; ring
  · intro a
    ring

def foxBack (x y : R) : Mat R := !![1, y*(1-x); 0, 1-x]
def spinBack (h x y : R) : Mat R := !![1-h*y, y*(1-h*x); 0, 1-h*x]

theorem inverses (h x y : R) (hx : x^2 = 0) (hy : y^2 = 0) :
    fox x y * foxBack x y = 1 ∧ foxBack x y * fox x y = 1 ∧
    spin h x y * spinBack h x y = 1 ∧ spinBack h x y * spin h x y = 1 := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> ext i j <;> fin_cases i <;> fin_cases j <;>
    simp [fox, foxBack, spin, spinBack, Matrix.mul_apply, Fin.sum_univ_two]
  all_goals ring_nf
  all_goals simp [hx,hy]

/-- An inverse crossing goes from the new order back to the old. -/
theorem backward (h x y : R) (half : 2*h = 1) (hx : x^2 = 0) (hy : y^2 = 0) :
    foxBack x y * diag 1 (1+h*x) = diag (1+h*y) 1 * spinBack h x y := by
  obtain ⟨_, hF, hS, _⟩ := inverses h x y hx hy
  calc
    _ = foxBack x y * (diag 1 (1+h*x) * spin h x y) * spinBack h x y := by
      rw [mul_assoc, mul_assoc, hS, mul_one]
    _ = _ := by rw [← forward h x y half hx, ← mul_assoc, hF, one_mul]

#print axioms extraction
#print axioms row_reduction
#print axioms forward
#print axioms opposite
#print axioms inverses
#print axioms backward

end Jones.CrossingGauge
