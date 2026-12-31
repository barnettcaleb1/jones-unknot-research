import RotorTrees
import Mathlib.Tactic.Group

/-!
# Cross-linking supported on deck displacements

Parametrize the two sets of vertices by h and d k. Include the two
edge colours to distinguish the curves at each vertex. Trivial intersection
of translation stabilizers gives a finite table from finitely many offsets.
-/

namespace Jones.RotorTrees

variable {G H : Type} [Group G] [Group H] (i : H →* G) (d : G)

/-- The relative deck transformation between two vertices. -/
def offset (h k : H) : G := (i h)⁻¹ * (d * i k)

/-- The only coinciding elements of the two conjugate subgroups
come from their identities. -/
theorem recover (sep : ∀ u v, i u = d * i v * d⁻¹ → u = 1 ∧ v = 1)
    {h k h' k' : H} (he : offset i d h k = offset i d h' k') :
    h = h' ∧ k = k' := by
  unfold offset at he
  have ident : i (h' * h⁻¹) = d * i (k' * k⁻¹) * d⁻¹ := by
    rw [map_mul, map_inv, map_mul, map_inv]
    calc
      _ = i h' * ((i h)⁻¹ * (d * i k)) * (i k)⁻¹ * d⁻¹ := by group
      _ = _ := by rw [he]; group
  obtain ⟨r, t⟩ := sep _ _ ident
  exact ⟨(mul_inv_eq_one.mp r).symm, (mul_inv_eq_one.mp t).symm⟩

/-- Two choices of outgoing edge per vertex, using positive directions. -/
def code (z : (H × Bool) × (H × Bool)) : G × Bool × Bool :=
  (offset i d z.1.1 z.2.1, z.1.2, z.2.2)

/-- Finite geometric support for pairs of prototype loops suffices. -/
theorem support (sep : ∀ u v, i u = d * i v * d⁻¹ → u = 1 ∧ v = 1)
    (L : H × Bool → H × Bool → ℤ)
    (bounded : ∃ s : Set (G × Bool × Bool), s.Finite ∧
      ∀ e f, L e f ≠ 0 → code i d (e, f) ∈ s) :
    {z : (H × Bool) × (H × Bool) | L z.1 z.2 ≠ 0}.Finite := by
  obtain ⟨s, hs, hb⟩ := bounded
  have inj : Function.Injective (code i d) := by
    rintro ⟨⟨h,p⟩,⟨k,q⟩⟩ ⟨⟨h',p'⟩,⟨k',q'⟩⟩ eq
    simp only [code, Prod.mk.injEq] at eq ⊢
    obtain ⟨r, t⟩ := recover i d sep eq.1
    exact ⟨⟨r, eq.2.1⟩, t, eq.2.2⟩
  exact (hs.preimage inj.injOn).subset fun z hz => hb z.1 z.2 hz

/-- The quarter-turn congruence contradicts the simultaneous closure
equations at all four choices of signs. -/
theorem obstruction (sep : ∀ u v, i u = d * i v * d⁻¹ → u = 1 ∧ v = 1)
    (T U : Directions (H × Bool)) (L : H × Bool → H × Bool → ℤ)
    (bounded : ∃ s : Set (G × Bool × Bool), s.Finite ∧
      ∀ e f, L e f ≠ 0 → code i d (e, f) ∈ s)
    (equations : ∀ e f p q, ∃ a b c : ℤ,
      L e f + a * L (partner T e p q) f + b * L e (partner U f p q)
        + c * L (partner T e p q) (partner U f p q) = 0)
    (rotation : ∃ m : ℤ, L (1, false) (1, true) = 4*m + 2) : False := by
  obtain ⟨m, hm⟩ := rotation
  have zero := signed_vanish T U L (support i d sep L bounded) equations
  rw [zero] at hm
  omega

end Jones.RotorTrees

#print axioms Jones.RotorTrees.recover
#print axioms Jones.RotorTrees.support
#print axioms Jones.RotorTrees.obstruction
