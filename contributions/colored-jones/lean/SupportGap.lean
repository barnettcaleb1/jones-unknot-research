import DiagonalCapacity
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Arithmetic of a cut in Alexander support

For the split case the geometric inputs are the two reflected four-slot
rectangles, one side of length one, their rows, and the signed moment
identities. The no-gap genus estimate is separate. It does not establish
that a given complex cannot split.
-/

namespace Jones.SupportGap

/-- An entry of bidegree specified by two nonnegative powers can cross
at most one more Alexander level than the diameter of the D support. -/
theorem step_bound {x y p q k l diam : ℤ}
    (hk : 0 ≤ k) (hl : 0 ≤ l) (alex : y - x = k - l)
    (row : q - p = k + l - 1) (width : q - p ≤ diam) :
    |y - x| ≤ 1 + diam := by
  rw [abs_le]
  omega

/-- After choosing the unit side, the two rectangles together occupy
eight distinct slots in the indicated pair of rows. This formulation
allows the two rows to coincide before applying capacity. -/
theorem rectangle_side {ι : Type*} [Fintype ι] {D : ι → ℤ} {τ : ι → ι}
    (pairs : DiagonalCapacity.Matching D τ) (small : Fintype.card ι ≤ 11)
    (S : Finset ι) (eight : S.card = 4 + 4) {p l : ℤ} (pos : 0 < l)
    (rows : ∀ i ∈ S, D i = p ∨ D i = p + l - 1) : l = 2 := by
  by_contra bad
  have alone : ∀ i ∈ S, τ i ∈ S → τ i = i := by
    intro i hi ht
    by_contra moved
    have a := rows i hi
    have b := rows (τ i) ht
    have c := pairs.step i moved
    omega
  have := DiagonalCapacity.capacity pairs S alone
  omega

/-- The alternating square sum of a rectangle is twice its area. -/
theorem rectangle_moment (g k l : ℤ) :
    g^2 - (g-k)^2 - (g-l)^2 + (g-k-l)^2 = 2*k*l := by
  ring

/-- Each entry of the list represents one positive index and its sign,
with its reflected partner implicit. The signed central multiplicity
is bounded by the number of central slots. The two outer rectangles
contribute zero to the mass and the displayed term to the positive
second moment. -/
theorem middle_pair (g sign mass : ℤ) (center : ℕ) (middle : List (ℤ × ℤ))
    (budget : 4 + 4 + center + 2 * middle.length ≤ 11)
    (occupied : 0 < center) (bound : |mass| ≤ (center : ℤ))
    (outer : sign = 1 ∨ sign = -1)
    (slots : ∀ u ∈ middle, 0 < u.1 ∧ (u.2 = 1 ∨ u.2 = -1))
    (unit : mass + 2 * (middle.map Prod.snd).sum = 1)
    (zero : sign * (g^2 - (g-1)^2 - (g-2)^2 + (g-1-2)^2) +
      (middle.map fun u => u.2 * u.1^2).sum = 0) :
    center = 1 ∧ mass = -1 ∧ sign = -1 ∧ middle = [(2,1)] := by
  rw [rectangle_moment] at zero
  rw [abs_le] at bound
  cases middle with
  | nil =>
    simp only [List.map_nil, List.sum_nil] at zero
    omega
  | cons u rest =>
    obtain ⟨x, e⟩ := u
    have h := slots (x,e) (by simp)
    simp only [List.length_cons] at budget
    have hr : rest = [] := List.length_eq_zero_iff.mp (by omega)
    subst rest
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
      add_zero] at zero unit
    change 0 < x ∧ (e = 1 ∨ e = -1) at h
    have he : e = 1 := by omega
    subst e
    rw [one_mul] at zero
    have hs : sign = -1 := by
      rcases outer with eq | eq
      · nlinarith [sq_nonneg x]
      · exact eq
    have sq : x^2 = 4 := by omega
    have hx : x = 2 := by
      have product : (x - 2) * (x + 2) = 0 := by nlinarith
      rcases mul_eq_zero.mp product with h₀ | h₀ <;> omega
    exact ⟨by omega, by omega, hs, by rw [hx]⟩

/-- A 0 is the center and the next n+1 terms list the occupied positive
indices, ending in g-1 and g. Only upper bounds on the gaps are needed. -/
theorem genus_bound (A : ℕ → ℕ) (n diam : ℕ)
    (start : A 0 = 0) (few : n + 1 ≤ 5)
    (gaps : ∀ i < n, A (i+1) ≤ A i + (1 + diam))
    (top : A (n+1) = A n + 1) :
    A (n+1) ≤ 1 + 4 * (1 + diam) := by
  have walk : ∀ j ≤ n, A j ≤ j * (1 + diam) := by
    intro j
    induction j with
    | zero => simp [start]
    | succ i ih =>
      intro hi
      rw [Nat.succ_mul]
      exact (gaps i hi).trans (Nat.add_le_add_right (ih (by omega)) _)
  have last := (walk n (by omega)).trans
    (Nat.mul_le_mul_right (1 + diam) (show n ≤ 4 by omega))
  omega

#print axioms step_bound
#print axioms rectangle_side
#print axioms rectangle_moment
#print axioms middle_pair
#print axioms genus_bound
end Jones.SupportGap
