import Mathlib.LinearAlgebra.Matrix.Rank

/-!
# Alternation for families of plat measurements

The inputs are the factorization of each matrix over a field and the
permutation product formula in the coefficient ring. The construction of
the knots and the coloring of the nonidentity terms are separate inputs.
-/

namespace Jones.PlatAlternant

open Equiv

variable {s m : ℕ} {R K : Type*} [CommRing R] [Field K]

/-- The factorization can use denominators. The determinant vanishes in
the original coefficient ring before applying an additive probe. -/
theorem det_zero_of_factor (A : Matrix (Fin s) (Fin s) R)
    (f : R →+* K) (hf : Function.Injective f)
    (X : Matrix (Fin s) (Fin m) K) (Y : Matrix (Fin m) (Fin s) K)
    (small : m < s) (fac : f.mapMatrix A = X * Y) :
    A.det = 0 := by
  apply hf
  rw [f.map_det, fac, map_zero]
  by_contra h
  have bound := (Matrix.rank_mul_le_left X Y).trans X.rank_le_card_width
  rw [Matrix.rank_of_det_ne_zero h, Fintype.card_fin, Fintype.card_fin] at bound
  exact small.not_ge bound

variable {ι : Type*} {M : Type*} [AddCommGroup M]

/-- A single integral relation for all measurements, with the same signs
in every coordinate. The middle dimensions may vary. -/
theorem alternant (A : ι → Matrix (Fin s) (Fin s) R)
    (f : R →+* K) (hf : Function.Injective f)
    (fac : ∀ i, ∃ m : ℕ, m < s ∧ ∃ (X : Matrix (Fin s) (Fin m) K)
      (Y : Matrix (Fin m) (Fin s) K), f.mapMatrix (A i) = X * Y)
    (v : Perm (Fin s) → ι → R)
    (prod : ∀ σ i, v σ i = ∏ j, A i j (σ j)) :
    ∑ σ : Perm (Fin s), (Perm.sign σ : ℤ) • v σ = 0 := by
  funext i
  obtain ⟨m, small, X, Y, eq⟩ := fac i
  have h := det_zero_of_factor (A i) f hf X Y small eq
  rw [← Matrix.det_transpose, Matrix.det_apply'] at h
  simp only [Finset.sum_apply, Pi.smul_apply, Pi.zero_apply]
  simp only [zsmul_eq_mul, prod]
  exact h

/-- The diagonal term cannot be separated from all the other terms by
an additive map on the simultaneous measurements. -/
theorem identity_vanishes (A : ι → Matrix (Fin s) (Fin s) R)
    (f : R →+* K) (hf : Function.Injective f)
    (fac : ∀ i, ∃ m : ℕ, m < s ∧ ∃ (X : Matrix (Fin s) (Fin m) K)
      (Y : Matrix (Fin m) (Fin s) K), f.mapMatrix (A i) = X * Y)
    (v : Perm (Fin s) → ι → R)
    (prod : ∀ σ i, v σ i = ∏ j, A i j (σ j))
    (L : (ι → R) →+ M) (off : ∀ σ, σ ≠ 1 → L (v σ) = 0) :
    L (v 1) = 0 := by
  have h := congrArg L (alternant A f hf fac v prod)
  rw [map_sum, map_zero, Fintype.sum_eq_single (1 : Perm (Fin s))] at h
  · simpa using h
  · intro σ hσ
    rw [map_zsmul, off σ hσ, smul_zero]

end Jones.PlatAlternant

#print axioms Jones.PlatAlternant.det_zero_of_factor
#print axioms Jones.PlatAlternant.alternant
#print axioms Jones.PlatAlternant.identity_vanishes
