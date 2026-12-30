import HeightMinors
import Mathlib.Algebra.GroupWithZero.Associated
import Mathlib.Algebra.GroupWithZero.Divisibility

/-!
# Separating the two factors of a height minor

Here p is U + V. The map f passes to the discrete valuation ring
at the other point. The geometric inputs are a saturated factorization
and the specializations of the two square determinants.
-/
namespace Jones.SplitHeight
open Matrix Jones.IdealFactor
variable {R B : Type*} [CommRing R] [IsDomain R] [CommRing B] [IsDomain B]
    {p : R} (hp : Prime p) (f : R →+* B) (hf : Prime (f p))

include hp hf in
theorem power (x : R) (n i : ℕ) (dx : x ∣ p^n)
    (loc : Associated (f x) (f p ^ i)) : x ∣ p^i := by
  obtain ⟨j, _, hj⟩ := (dvd_prime_pow hp n).mp dx
  have le : j ≤ i := by
    apply (pow_dvd_pow_iff hf.ne_zero hf.not_isUnit).mp
    have d := map_dvd f hj.dvd'
    rw [map_pow] at d
    exact dvd_trans d loc.dvd
  exact dvd_trans hj.dvd (pow_dvd_pow p le)

variable {α β : Type*} {r : ℕ}
include hp hf in
theorem split_at_height (a : α → ℤ) (b : β → ℤ)
    (M : Matrix α (Fin r) R) (N : Matrix (Fin r) β R)
    (up : ∀ x y, (M*N) x y ≠ 0 → b y + 1 ≤ a x)
    (i : Fin r → α) (j : Fin r → β) (u v n : ℕ)
    (bars : ((HeightMinors.first a b (M*N)).submatrix i j).det = p^n)
    (atM : Associated (f (M.submatrix i id).det) (f p ^ u))
    (atN : Associated (f (N.submatrix id j).det) (f p ^ v)) :
    p^u ∈ rows M ∧ p^v ∈ cols N := by
  rw [HeightMinors.fixed_minor a b _ up] at bars
  split at bars
  · rw [Matrix.submatrix_mul M N i id j Function.bijective_id, Matrix.det_mul] at bars
    have x : (M.submatrix i id).det ∣ p^n := ⟨_, bars.symm⟩
    have y : (N.submatrix id j).det ∣ p^n :=
      ⟨(M.submatrix i id).det, by rw [mul_comm, bars]⟩
    refine ⟨?_, ?_⟩
    · apply (rows M).mem_of_dvd (power hp f hf _ n u x atM)
      exact Ideal.subset_span ⟨i, rfl⟩
    · apply (cols N).mem_of_dvd (power hp f hf _ n v y atN)
      exact Ideal.subset_span ⟨j, rfl⟩
  · exact False.elim (pow_ne_zero n hp.ne_zero bars.symm)

#print axioms power
#print axioms split_at_height
end Jones.SplitHeight
