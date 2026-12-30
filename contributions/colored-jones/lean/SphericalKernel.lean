import Mathlib.Algebra.Group.Hom.Basic
import Mathlib.Algebra.Module.LinearMap.Defs
import Mathlib.Algebra.Ring.Basic

/-!
# Commuting transvections and a test for a kernel inclusion

The two geometric inputs in the backward direction are detection by
moving an arc and separation of that move by a disjoint test arc.
-/
namespace Jones.SphericalKernel

section Linear
variable {R M : Type*} [CommRing R] [AddCommGroup M] [Module R M]

def step (u : M) (l : M →ₗ[R] R) (x : M) : M := x + l x • u

theorem commute {u v : M} {l k : M →ₗ[R] R} (h : l v = 0) (e : k u = 0)
    (x : M) : step u l (step v k x) = step v k (step u l x) := by
  simp only [step, map_add, map_smul, h, e, smul_zero, add_zero]
  exact add_right_comm _ _ _

theorem after_band (p g : M) (q l : M →ₗ[R] R)
    (disjoint : q p = 0) (shared : l p ≠ 0) [IsDomain R] :
    q (step g l p) = 0 ↔ q g = 0 := by
  simp [step, disjoint, smul_eq_mul, shared]

end Linear

section Group
variable {G H B A : Type*} [Group G] [Group H] [Group B]
    (ρ : G →* B) (C : G →* H)

theorem descend (h : ∀ g, ρ g = 1 → C g = 1) {x y : G}
    (same : ρ x = ρ y) : C x = C y := by
  have e := h (x * y⁻¹) (by rw [map_mul, map_inv, same, mul_inv_cancel])
  rwa [map_mul, map_inv, mul_inv_eq_one] at e

/-- D denotes a disjoint disk pair. Z includes distinct endpoints and
algebraic vanishing. S means disjoint after capping. -/
theorem criterion (τ : A → G) (move : G → A → A) (D Z S : A → A → Prop)
    (commutes : ∀ p q, Z p q → ρ (τ p * τ q) = ρ (τ q * τ p))
    (twists : ∀ p q, Z p q → C (τ p * τ q) = C (τ q * τ p) → S p q)
    (transport : ∀ g, ρ g = 1 → ∀ p q, D p q → Z (move g p) q)
    (separate : ∀ g, ρ g = 1 → C g ≠ 1 → ∃ p q, D p q ∧ ¬ S (move g p) q) :
    (∀ g, ρ g = 1 → C g = 1) ↔ (∀ p q, Z p q → S p q) := by
  constructor
  · intro h p q hp
    exact twists p q hp (descend ρ C h (commutes p q hp))
  · intro test g hg
    by_contra hn
    obtain ⟨p,q,hd,hs⟩ := separate g hg hn
    exact hs (test _ _ (transport g hg p q hd))

end Group

#print axioms commute
#print axioms after_band
#print axioms descend
#print axioms criterion

end Jones.SphericalKernel
