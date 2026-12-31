import Mathlib.Algebra.Field.Basic
import Mathlib.Tactic.Ring

/-! Arithmetic of the minimum filtration on a plumbing cube. -/
namespace Jones.PlumbingTrees

theorem chooseLeaf (b d : ℤ) (lo : -1 ≤ d) (hi : d ≤ 1) :
    (0 ≤ b ∧ 0 ≤ b+d) ∨ (b ≤ 0 ∧ b+d ≤ 0) := by omega

theorem uniformProjection (a b d : ℤ) (lo : -1 ≤ d) (hi : d ≤ 1) :
    ∃ s : ℤ, (s = 0 ∨ s = 1) ∧
    ∀ x y : ℤ, (x = 0 ∨ x = 1) → (y = 0 ∨ y = 1) →
      a + (b+d*y)*x ≤ a + (b+d*y)*s := by
  rcases chooseLeaf b d lo hi with h|h
  · refine ⟨1, Or.inr rfl, ?_⟩
    intro x y hx hy
    rcases hx with rfl|rfl <;> rcases hy with rfl|rfl <;> simp <;> omega
  · refine ⟨0, Or.inl rfl, ?_⟩
    intro x y hx hy
    rcases hx with rfl|rfl <;> rcases hy with rfl|rfl <;> simp <;> omega

theorem markPropagates (s s' t t' w : ℤ)
    (marked : w < s'-s) (bound : s'-s-(t'-t) ≤ w) : t < t' := by omega

theorem translationStrict {α : Type} (start finish : α → ℤ)
    (m m' : ℤ) (lower : ∀ i, m ≤ start i)
    (hit : ∃ i, m' = finish i) (marked : ∀ i, start i < finish i) :
    m < m' := by
  obtain ⟨i, rfl⟩ := hit
  exact lt_of_le_of_lt (lower i) (marked i)

theorem decoratedCompose (a b c : ℤ) (f : a ≤ b) (g : b ≤ c) :
    (b-a).toNat + (c-b).toNat = (c-a).toNat := by omega

theorem characteristicChange (K xQx nQn nQx Kn : ℤ) :
    ((nQn + 2*nQx + xQx)+(Kn+K)) - (nQn+Kn) =
      K + 2*nQx + xQx := by ring

theorem lowerFace (base g A B : ℤ) (h : g = min A B) :
    g ≤ A ∧ g ≤ B ∧ (base + A) - (base + g) = A - g ∧
    (base + B) - (base + g) = B - g := by omega

def bar (a L : ℕ) := min a L

theorem lengthFromGrowth (a L : ℕ) :
    bar (a+1) L - bar a L = if a < L then 1 else 0 := by
  unfold bar
  split <;> omega

theorem endOfBar (a L : ℕ) (h : 0 < a) :
    2 * bar a L - (bar (a-1) L + bar (a+1) L) =
      if a = L then 1 else 0 := by
  unfold bar
  split <;> omega

end Jones.PlumbingTrees

#print axioms Jones.PlumbingTrees.chooseLeaf
#print axioms Jones.PlumbingTrees.uniformProjection
#print axioms Jones.PlumbingTrees.markPropagates
#print axioms Jones.PlumbingTrees.translationStrict
#print axioms Jones.PlumbingTrees.decoratedCompose
#print axioms Jones.PlumbingTrees.characteristicChange
#print axioms Jones.PlumbingTrees.lowerFace
#print axioms Jones.PlumbingTrees.lengthFromGrowth
#print axioms Jones.PlumbingTrees.endOfBar
