import Mathlib.RingTheory.PrincipalIdealDomain
import Mathlib.RingTheory.Polynomial.Basic
import Mathlib.RingTheory.Noetherian.Basic

/-!
A uniform cutoff for polynomial observations indexed by color and Taylor
order. Construction of the input polynomials from a diagram is on paper.
-/
namespace Jones.FiniteTests

/-- The rectangle works simultaneously for every specialization. -/
theorem rectangle {s : ℕ} (P : ℕ → ℕ → MvPolynomial (Fin s) ℚ) :
    ∃ N : ℕ, ∀ x : Fin s → ℚ,
      (∀ j ≤ N, ∀ r ≤ N, MvPolynomial.eval x (P j r) = 0) →
      ∀ j r, MvPolynomial.eval x (P j r) = 0 := by
  let R := MvPolynomial (Fin s) ℚ
  let S (n : ℕ) : Set R := {p | ∃ j ≤ n, ∃ r ≤ n, P j r = p}
  let f : ℕ →o Submodule R R :=
    { toFun := fun n => Ideal.span (S n)
      monotone' := by
        intro m n h
        apply Ideal.span_mono
        rintro p ⟨j, hj, r, hr, hp⟩
        exact ⟨j, hj.trans h, r, hr.trans h, hp⟩ }
  obtain ⟨N, hN⟩ := monotone_stabilizes_iff_noetherian.mpr
    (inferInstance : IsNoetherian R R) f
  refine ⟨N, ?_⟩
  intro x hsmall j r
  let φ : R →+* ℚ := MvPolynomial.eval x
  have hker : f N ≤ RingHom.ker φ := by
    apply Ideal.span_le.mpr
    rintro p ⟨i, hi, k, hk, rfl⟩
    exact RingHom.mem_ker.mpr (hsmall i hi k hk)
  apply RingHom.mem_ker.mp
  apply hker
  rw [hN (N + j + r) (by omega)]
  apply Ideal.subset_span
  exact ⟨j, by omega, r, by omega, rfl⟩

#print axioms rectangle
end Jones.FiniteTests
