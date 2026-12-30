import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Alexander separation and the remaining central rows

The larger and smaller extra Alexander levels are x and y. A missing
even level is encoded by zero. The last two lemmas take the count of
possible central partners from the vertical differential as input.
-/
namespace Jones.FloerSpacing

theorem square_gap {g x y : ℤ} (gmin : 2 ≤ g) (hy : 0 ≤ y)
    (order : y ≤ x) (top : x < g)
    (moment : x^2-y^2 = 2*g-1) (odd : (x-y)%2 = 1) :
    3 ≤ x-y ∧ 5 ≤ g ∧ (x ≤ g-4 ∨ (g = 5 ∧ x = 3 ∧ y = 0)) := by
  have gap : 3 ≤ x-y := by
    by_contra h
    have t : y = x-1 := by omega
    rw [t] at moment
    linarith
  have limit : 3*x ≤ g+4 := by
    have good := mul_nonneg (show 0 ≤ x-y-3 by omega) (show 0 ≤ x+y-3 by omega)
    linarith
  refine ⟨gap,by omega,?_⟩
  by_cases h : x ≤ g-4
  · exact Or.inl h
  · have ex : x = 3 := by omega
    have ey : y = 0 := by omega
    rw [ex,ey] at moment
    exact Or.inr ⟨by linarith,ex,ey⟩

/-- Two extra pairs cannot use both opposite vertical arrows. -/
theorem inner_conflict {x y i j : ℤ} (gap : 3 ≤ x-y)
    (left : j-i = x-y-1) (right : i-j = x-y-1) : False := by omega

/-- Each occurrence counts separately, including repeated levels. -/
def far (i : ℤ) : ℕ := if i%2 = 1 ∧ i ≠ 1 ∧ i ≠ -1 then 1 else 0

/-- At most one of the three odd offsets is near. In particular one
must use the even offset if three partners are needed and at most one
far odd offset is available. -/
theorem even_center {g b e : ℤ} (hg : 5 ≤ g) (gb : g%2 = 1)
    (hb : 3 ≤ b) (bb : b%2 = 1) (side : e = 1 ∨ e = -1) :
    2 ≤ far (g-2) + far (e+b-1) + far (e-b+1) := by
  unfold far
  split_ifs <;> omega

/-- With one omitted offset and at most one far odd partner, the
three potential odd partners have total cost at most two. -/
theorem last_genus {g b e : ℤ} (hg : 2 ≤ g) (hb : 0 < b) (top : b < g)
    (bb : b%2 = 1) (eq : b^2 = 2*g-1) (side : e = 1 ∨ e = -1)
    (cost : far (g-2) + far (e+b-1) + far (e-b+1) ≤ 2) :
    g = 5 ∧ b = 3 := by
  obtain ⟨hg1,hg2,_⟩ := square_gap (y := 0) hg (by omega) (by omega)
    top (by simpa using eq) (by omega)
  have odd : g%2 = 1 := by
    obtain ⟨k, hk⟩ : ∃ k : ℤ, b = 2*k+1 := ⟨b/2,by omega⟩
    have t : g = 2*(k^2+k)+1 := by rw [hk] at eq; linarith
    omega
  have fixed : b = 3 := by
    by_contra h
    have ex : far (g-2) = 1 := by unfold far; split <;> omega
    have ey : far (e+b-1) = 1 := by unfold far; split <;> omega
    have ez : far (e-b+1) = 1 := by unfold far; split <;> omega
    omega
  rw [fixed] at eq
  exact ⟨by linarith, fixed⟩

#print axioms square_gap
#print axioms inner_conflict
#print axioms even_center
#print axioms last_genus

end Jones.FloerSpacing
