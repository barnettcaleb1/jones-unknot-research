import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.RingTheory.Ideal.Operations

/-!
# Maximal minors through a free intermediate module

The two index functions are independent. Allowing repeats merely adds
zero minors. The application chooses a basis of the saturated image
before invoking this lemma. The presentations of the two homologies
and the complementary minor formula are separate inputs.
-/
namespace Jones.IdealFactor
open Matrix
open scoped Pointwise

variable {R α β : Type*} [CommRing R] {r : ℕ}

def minors (r : ℕ) (D : Matrix α β R) : Ideal R :=
  Ideal.span {z | ∃ i : Fin r → α, ∃ j : Fin r → β, (D.submatrix i j).det = z}

def rows (M : Matrix α (Fin r) R) : Ideal R :=
  Ideal.span (Set.range fun i : Fin r → α => (M.submatrix i id).det)

def cols (N : Matrix (Fin r) β R) : Ideal R :=
  Ideal.span (Set.range fun j : Fin r → β => (N.submatrix id j).det)

theorem split (M : Matrix α (Fin r) R) (N : Matrix (Fin r) β R) :
    minors r (M * N) = rows M * cols N := by
  have one (i : Fin r → α) (j : Fin r → β) :
      ((M * N).submatrix i j).det =
        (M.submatrix i id).det * (N.submatrix id j).det := by
    rw [Matrix.submatrix_mul M N i id j Function.bijective_id, Matrix.det_mul]
  unfold minors rows cols
  rw [Ideal.span_mul_span]
  congr 1
  ext z
  rw [Set.mem_ofPred_eq, Set.mem_mul]
  constructor
  · rintro ⟨i, j, rfl⟩
    exact ⟨_, ⟨i,rfl⟩, _, ⟨j,rfl⟩, (one i j).symm⟩
  · rintro ⟨_, ⟨i,rfl⟩, _, ⟨j,rfl⟩, rfl⟩
    exact ⟨i,j,one i j⟩

/-- The equal ideals are the complementary maximal minors at the
generically exact term. The other factors need not agree. -/
theorem square {s : ℕ}
    (M₀ : Matrix α (Fin r) R) (N₁ : Matrix (Fin r) β R)
    (M₁ : Matrix β (Fin s) R) (N₀ : Matrix (Fin s) α R)
    (complement : cols N₁ = rows M₁) :
    minors r (M₀ * N₁) * minors s (M₁ * N₀) =
      (cols N₁)^2 * (cols N₀ * rows M₀) := by
  rw [split, split, ← complement, pow_two]
  ac_rfl

#print axioms split
#print axioms square
end Jones.IdealFactor
