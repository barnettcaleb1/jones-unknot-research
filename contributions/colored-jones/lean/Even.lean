import Mathlib.Algebra.Polynomial.Roots

/-!
At each step the first nonzero Taylor coefficient is p(n²). The geometric
input gives odd square roots up to the next index k'. Each additional
even square costs another unit of degree.
-/
namespace Jones.Even
open Polynomial

def point (n : ℕ) : ℚ := ↑(n ^ 2 : ℕ)
def oddPt (j : ℕ) := point (2*j+1)
def evenPt (j : ℕ) := point (2*j+2)

theorem pointInj : Function.Injective point := by
  intro i j h
  exact Nat.pow_left_injective (n := 2) (by decide)
    ((Nat.cast_injective (R := ℚ)) h)

theorem oddInj : Function.Injective oddPt := by
  intro i j h
  have : 2*i+1 = 2*j+1 := pointInj h
  omega

theorem evenInj : Function.Injective evenPt := by
  intro i j h
  have : 2*i+2 = 2*j+2 := pointInj h
  omega

/-- Index 0 in E denotes dimension 2. -/
theorem oneStep {p : ℚ[X]} (hp : p ≠ 0) {k : ℕ} {E : Finset ℕ}
    (ho : ∀ i < k, p.eval (oddPt i) = 0)
    (he : ∀ i ∈ E, p.eval (evenPt i) = 0) :
    k + E.card ≤ p.natDegree := by
  let S := (Finset.range k).image oddPt
  let T := E.image evenPt
  have disj : Disjoint S T := by
    apply Finset.disjoint_left.mpr
    intro x hS hT
    obtain ⟨i, _, rfl⟩ := Finset.mem_image.mp hS
    obtain ⟨j, _, h⟩ := Finset.mem_image.mp hT
    have : 2*j+2 = 2*i+1 := pointInj h
    omega
  have inc : (S ∪ T).val ⊆ p.roots := by
    intro x hx
    apply (Polynomial.mem_roots hp).mpr
    change x ∈ S ∪ T at hx
    rcases Finset.mem_union.mp hx with h|h
    · obtain ⟨i, hi, rfl⟩ := Finset.mem_image.mp h
      exact ho i (Finset.mem_range.mp hi)
    · obtain ⟨i, hi, rfl⟩ := Finset.mem_image.mp h
      exact he i hi
  have bound := Polynomial.card_le_degree_of_subset_roots inc
  rw [Finset.card_union_of_disjoint disj,
      Finset.card_image_of_injective _ oddInj,
      Finset.card_image_of_injective _ evenInj, Finset.card_range] at bound
  exact bound

theorem tower (p : ℕ → ℚ[X]) (E : ℕ → Finset ℕ)
    (hp : ∀ r, p r ≠ 0)
    (ho : ∀ r, ∀ i < (p (r+1)).natDegree, (p r).eval (oddPt i) = 0)
    (he : ∀ r, ∀ i ∈ E r, (p r).eval (evenPt i) = 0) (d : ℕ) :
    (p d).natDegree + (∑ r ∈ Finset.range d, (E r).card) ≤ (p 0).natDegree := by
  induction d with
  | zero => simp
  | succ d ih =>
    rw [Finset.sum_range_succ]
    have step := oneStep (hp d) (ho d) (he d)
    omega

theorem agreement (p : ℕ → ℚ[X]) (E : ℕ → Finset ℕ) (m : ℕ)
    (hp : ∀ r, p r ≠ 0)
    (ho : ∀ r, ∀ i < (p (r+1)).natDegree, (p r).eval (oddPt i) = 0)
    (he : ∀ r, ∀ i ∈ E r, (p r).eval (evenPt i) = 0)
    (pos : ∀ r, 0 < (p r).natDegree)
    (init : 2 * (p 0).natDegree ≤ m) (d : ℕ) :
    1 + (∑ r ∈ Finset.range d, (E r).card) ≤ m / 2 := by
  have h := tower p E hp ho he d
  have := pos d
  omega

#print axioms oneStep
#print axioms tower
#print axioms agreement
end Jones.Even
