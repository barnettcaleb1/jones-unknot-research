import Mathlib.Algebra.Module.LinearMap.Basic
import Mathlib.Tactic.Abel

/-! One odd differential. The negative projector on its page is v ↦ f(v)e.
The hypothesis 'off' is the sum of its two off-diagonal blocks. -/
namespace Jones.CableArrow
variable {F V : Type*} [Field F] [AddCommGroup V] [Module F V]

structure Page (d : V →ₗ[F] V) (f : V →ₗ[F] F) (e : V) : Prop where
  sq : ∀ v, d (d v) = 0
  off : ∀ v, d v = f (d v) • e + f v • d e

variable {d : V →ₗ[F] V} {f : V →ₗ[F] F} {e : V}

theorem outgoing (h : Page d f e) (p : d e ≠ 0) (v : V) :
    d v = f v • d e := by
  have z := h.off (d v)
  rw [h.sq, map_zero, zero_smul, zero_add] at z
  have hh : f (d v) = 0 := by
    by_contra ne
    apply p
    exact (inv_smul_smul₀ ne (d e)).symm.trans (by rw [← z, smul_zero])
  rw [h.off v, hh, zero_smul, zero_add]

theorem incoming (h : Page d f e) (p : d e = 0) (n : d ≠ 0) :
    (∀ v, d v = f (d v) • e) ∧ ∃ w, d w = e := by
  have q (v : V) : d v = f (d v) • e := by
    simpa only [p, smul_zero, add_zero] using h.off v
  refine ⟨q, ?_⟩
  by_contra no
  apply n
  apply LinearMap.ext
  intro v
  by_cases a : f (d v) = 0
  · exact (q v).trans (by rw [a,zero_smul]; rfl)
  · apply False.elim
    apply no
    refine ⟨(f (d v))⁻¹ • v, ?_⟩
    rw [map_smul]
    exact (congrArg (fun y : V => (f (d v))⁻¹ • y) (q v)).trans (inv_smul_smul₀ a e)

theorem dot_blocks (h : Page d f e) (x : V →ₗ[F] V)
    (xd : ∀ v, x (d v) = 0) (dx : ∀ v, d (x v) = 0)
    (head : ∃ w, x w = e) (tail : x e ≠ 0) : d = 0 := by
  obtain ⟨w, eq⟩ := head
  have p : d e = 0 := eq ▸ dx w
  by_contra n
  obtain ⟨_, u, eu⟩ := incoming h p n
  apply tail
  rw [← eu, xd]

variable {W : Type*} [AddCommGroup W] [Module F W]

theorem force_death (d₁ : V →ₗ[F] V) (d₂ : W →ₗ[F] W)
    (e₁ : V) (e₂ : W) (u : V →ₗ[F] W) (v : W →ₗ[F] V)
    (fwd : ∀ x, u (d₁ x) = d₂ (u x)) (back : ∀ x, v (d₂ x) = d₁ (v x))
    (p : u e₁ = e₂) (q : v e₂ = e₁) :
    ((∃ x, d₁ x = e₁) → ∃ y, d₂ y = e₂) ∧ (d₁ e₁ ≠ 0 → d₂ e₂ ≠ 0) := by
  constructor
  · rintro ⟨x,hx⟩
    exact ⟨u x, by rw [← fwd, hx, p]⟩
  · intro nonzero z
    apply nonzero
    rw [← q, ← back, z, map_zero]

#print axioms outgoing
#print axioms incoming
#print axioms dot_blocks
#print axioms force_death
end Jones.CableArrow
