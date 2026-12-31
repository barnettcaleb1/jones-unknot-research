import Mathlib.Data.Finset.Max
import Mathlib.Data.Set.Finite.Basic

/-!
# Vanishing of a finite linking table on two rooted trees

The inputs record only how the other edge at a chosen center changes
the colour and depth. Each tree can have its own root. The same two
signs must work in both trees. The geometric identification of the
trees, the finite support and the four signed equations are paper inputs.
-/

namespace Jones.RotorTrees

/-- The incident edge of the other colour is selected by two signs.
The first sign chooses an endpoint of e, the second a direction for
the other colour. At the far endpoint both choices go deeper. At
either endpoint some choice avoids moving closer to the root. -/
structure Directions (E : Type) where
  colour : E → Bool
  depth : E → ℕ
  inward : E → Bool
  alt : E → Bool → Bool → E
  other (e : E) (i j : Bool) : colour (alt e i j) ≠ colour e
  farther (e : E) (j : Bool) : depth e < depth (alt e (inward e) j)
  avoid (e : E) (i : Bool) : ∃ j, depth e ≤ depth (alt e i j)

variable {E F : Type} (T : Directions E) (U : Directions F)

/-- The global signs are in colour order, false first. -/
def partner (e : E) (p q : Bool) : E :=
  T.alt e (if T.colour e then q else p) (if T.colour e then p else q)

/-- Prefer unlike colours among pairs of the same total depth. -/
def score (e : E) (f : F) : ℕ :=
  2 * (T.depth e + U.depth f) + if T.colour e = U.colour f then 0 else 1

private theorem choose (e : E) (f : F) :
    ∃ p q, T.depth e < T.depth (partner T e p q) ∧
      U.depth f ≤ U.depth (partner U f p q) ∧
      (T.colour e = U.colour f ∨ U.depth f < U.depth (partner U f p q)) := by
  cases he : T.colour e <;> cases hf : U.colour f
  · obtain ⟨j, hj⟩ := U.avoid f (T.inward e)
    exact ⟨T.inward e, j, by simpa [partner, he, hf] using And.intro (T.farther e j) hj⟩
  · exact ⟨T.inward e, U.inward f, by
      simpa [partner, he, hf] using
        And.intro (T.farther e (U.inward f))
          (And.intro (U.farther f (T.inward e)).le (U.farther f (T.inward e)))⟩
  · exact ⟨U.inward f, T.inward e, by
      simpa [partner, he, hf] using
        And.intro (T.farther e (U.inward f))
          (And.intro (U.farther f (T.inward e)).le (U.farther f (T.inward e)))⟩
  · obtain ⟨j, hj⟩ := U.avoid f (T.inward e)
    exact ⟨j, T.inward e, by simpa [partner, he, hf] using And.intro (T.farther e j) hj⟩

/-- One choice makes all three replacement pairs strictly better. -/
theorem improve (e : E) (f : F) :
    ∃ p q, score T U e f < score T U (partner T e p q) f ∧
      score T U e f < score T U e (partner U f p q) ∧
      score T U e f < score T U (partner T e p q) (partner U f p q) := by
  obtain ⟨p, q, he, hf, h⟩ := choose T U e f
  have hc : U.colour (partner U f p q) ≠ U.colour f := U.other _ _ _
  refine ⟨p, q, ?_, ?_, ?_⟩
  · unfold score
    split_ifs <;> omega
  · unfold score
    rcases h with h|h
    · rw [ite_eq_left h, ite_eq_right (show T.colour e ≠ U.colour (partner U f p q) from
        fun eq => hc (eq.symm.trans h))]
      omega
    · split_ifs <;> omega
  · unfold score
    split_ifs <;> omega

/-- Any nonzero entry would force one at strictly larger score. -/
theorem vanish (L : E → F → ℤ)
    (finite : {z : E × F | L z.1 z.2 ≠ 0}.Finite)
    (cancel : ∀ e f p q, L (partner T e p q) f = 0 → L e (partner U f p q) = 0 →
      L (partner T e p q) (partner U f p q) = 0 → L e f = 0) :
    ∀ e f, L e f = 0 := by
  intro e f
  by_contra h
  have nonempty : finite.toFinset.Nonempty := ⟨(e, f), finite.mem_toFinset.mpr h⟩
  obtain ⟨⟨u, v⟩, huv, hmax⟩ := finite.toFinset.exists_max_image
    (fun z => score T U z.1 z.2) nonempty
  have above (a : E) (b : F) (ha : score T U u v < score T U a b) :
      L a b = 0 := by
    by_contra hn
    exact ha.not_ge (hmax (a, b) (finite.mem_toFinset.mpr hn))
  obtain ⟨p, q, h₁, h₂, h₃⟩ := improve T U u v
  exact (show L u v ≠ 0 from finite.mem_toFinset.mp huv)
    (cancel u v p q (above _ _ h₁) (above _ _ h₂) (above _ _ h₃))

/-- Closure linking is zero for each of the four sign choices. Normalize
the first coefficient to one. The other coefficients may be arbitrary. -/
theorem signed_vanish (L : E → F → ℤ)
    (finite : {z : E × F | L z.1 z.2 ≠ 0}.Finite)
    (equations : ∀ e f p q, ∃ a b c : ℤ,
      L e f + a * L (partner T e p q) f + b * L e (partner U f p q)
        + c * L (partner T e p q) (partner U f p q) = 0) :
    ∀ e f, L e f = 0 := by
  apply vanish T U L finite
  intro e f p q ha hb hc
  obtain ⟨a, b, c, heq⟩ := equations e f p q
  simpa [ha, hb, hc] using heq

end Jones.RotorTrees

#print axioms Jones.RotorTrees.improve
#print axioms Jones.RotorTrees.vanish
#print axioms Jones.RotorTrees.signed_vanish
