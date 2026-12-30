import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Tactic.Ring

/-!
# Stabilizers of a first nonconstant Taylor term

A polynomial represents an integral truncation through any desired
order. Congruence modulo X^(s+1) is expressed by divisibility.
-/

namespace Jones.LeadingJet
open Polynomial
variable {K : Type*} [CommRing K]

/-- The unit power substitution has linear term a, in any characteristic. -/
theorem power_factor (a : ℕ) : ∃ G : K[X],
    (1+X)^a - 1 = X * G ∧ G.eval 0 = (a : K) := by
  induction a with
  | zero => exact ⟨0, by simp, by simp⟩
  | succ a ih =>
    obtain ⟨G,hg,he⟩ := ih
    refine ⟨G * (1+X) + 1, ?_, ?_⟩
    · rw [pow_succ, show (1+X : K[X])^a = X * G + 1 from sub_eq_iff_eq_add.mp hg]
      ring
    · simp [he]

variable [IsDomain K] {s : ℕ} {f : K[X]} {b c : K}

/-- For a substitution X*G, only the constant term of G matters in the
first degree of change. No factorial is inverted. -/
theorem slope_iff (hc : c ≠ 0)
    (hf : X^(s+1) ∣ f - (C b + C c * X^s)) (G : K[X]) :
    X^(s+1) ∣ f.comp (X*G) - f ↔ (G.eval 0)^s = 1 := by
  obtain ⟨R,hr⟩ := hf
  have hfac :
      f.comp (X*G) - f = X^s * (C c * (G^s - 1) +
        X * (G^(s+1) * R.comp (X*G) - R)) := by
    rw [sub_eq_iff_eq_add.mp hr]
    simp only [add_comp, mul_comp, pow_comp, X_comp, C_comp, mul_pow, pow_succ]
    ring
  rw [hfac, pow_succ X s, mul_dvd_mul_iff_left (pow_ne_zero _ X_ne_zero)]
  have hz (B : K[X]) : X ∣ B ↔ B.eval 0 = 0 := by
    simpa [IsRoot] using (dvd_iff_isRoot (a := (0 : K)) (p := B))
  rw [hz]
  simp [mul_eq_zero, hc, sub_eq_zero]

/-- The powers fixing the truncation are precisely the s-th roots of unity
among their images in K. -/
theorem power_iff (hc : c ≠ 0)
    (hf : X^(s+1) ∣ f - (C b + C c * X^s)) (a : ℕ) :
    X^(s+1) ∣ f.comp ((1+X)^a - 1) - f ↔ (a : K)^s = 1 := by
  obtain ⟨G,hG,h0⟩ := power_factor (K := K) a
  rw [hG, slope_iff hc hf G, h0]

theorem root_count (hs : 0 < s) (A : Finset K) (h : ∀ a ∈ A, a^s = 1) :
    A.card ≤ s := by
  have ht : A.val ⊆ (X^s - C (1 : K)).roots := by
    intro a ha
    rw [mem_roots (X_pow_sub_C_ne_zero hs _)]
    change a ∈ A at ha
    simp [IsRoot, h a ha]
  simpa only [natDegree_X_pow_sub_C] using card_le_degree_of_subset_roots ht

/-- In positive characteristic use a single representative for each residue. -/
theorem stabilizer_count (hs : 0 < s) (hc : c ≠ 0)
    (hf : X^(s+1) ∣ f - (C b + C c * X^s)) (A : Finset ℕ)
    (hinj : Set.InjOn (fun a : ℕ ↦ (a : K)) (A : Set ℕ))
    (hfix : ∀ a ∈ A, X^(s+1) ∣ f.comp ((1+X)^a - 1) - f) :
    A.card ≤ s := by
  classical
  rw [← Finset.card_image_of_injOn hinj]
  apply root_count hs
  intro a ha
  obtain ⟨n,hn,rfl⟩ := Finset.mem_image.mp ha
  exact (power_iff hc hf n).mp (hfix n hn)

#print axioms power_factor
#print axioms slope_iff
#print axioms power_iff
#print axioms root_count
#print axioms stabilizer_count
end Jones.LeadingJet
