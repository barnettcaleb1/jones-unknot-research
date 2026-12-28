import Even
import Assemble

/-!
# Counting simultaneous agreements from polynomial data

At each stage A is an arbitrary finite set of agreeing dimensions ≥ 2.
Remove the first k' odd dimensions. The remaining squares are additional
roots of the leading polynomial. The determinant and the valuation input
control the selected odd dimensions removed in this process.
-/
namespace Jones.Outside
open Polynomial Jones.Even

/-- Arbitrary dimensions outside the first k odd dimensions. -/
theorem oneStep {p : ℚ[X]} (hp : p ≠ 0) {k : ℕ} {E : Finset ℕ}
    (ho : ∀ i < k, p.eval (oddPt i) = 0)
    (hd : ∀ n ∈ E, ∀ i < k, n ≠ 2*i+1)
    (he : ∀ n ∈ E, p.eval (point n) = 0) :
    k + E.card ≤ p.natDegree := by
  let S := (Finset.range k).image oddPt
  let T := E.image point
  have disj : Disjoint S T := by
    apply Finset.disjoint_left.mpr
    intro x hS hT
    obtain ⟨i, hi, rfl⟩ := Finset.mem_image.mp hS
    obtain ⟨n, hn, h⟩ := Finset.mem_image.mp hT
    exact hd n hn i (Finset.mem_range.mp hi) (pointInj h)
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
      Finset.card_image_of_injective _ pointInj, Finset.card_range] at bound
  exact bound

def rest (A : Finset ℕ) : ℕ → Finset ℕ
  | 0 => A
  | k+1 => (rest A k).erase (2*k+1)

theorem rest_mem {A : Finset ℕ} {n k : ℕ} :
    n ∈ rest A k ↔ n ∈ A ∧ ∀ i < k, n ≠ 2*i+1 := by
  induction k with
  | zero => simp [rest]
  | succ k ih =>
    rw [rest, Finset.mem_erase, ih]
    constructor
    · rintro ⟨hne,hn,hd⟩
      refine ⟨hn, fun i hi => ?_⟩
      by_cases e : i = k
      · exact e.symm ▸ hne
      · exact hd i (by omega)
    · rintro ⟨hn,hd⟩
      exact ⟨hd k (by omega), hn, fun i hi => hd i (by omega)⟩

def mark (A : Finset ℕ) (s : ℕ) := decide (2*s+1 ∈ A)

theorem split_count {A : Finset ℕ} (low : ∀ n ∈ A, 2 ≤ n) (k : ℕ) (pos : 0 < k) :
    (rest A k).card + Paths.count (mark A) (k-1) = A.card := by
  cases k with
  | zero => omega
  | succ k =>
    induction k with
    | zero =>
      have h1 : 1 ∉ A := fun h => by have := low 1 h; omega
      simp [rest, Paths.count, h1]
    | succ k ih =>
      have e : 2*(k+1)+1 ∈ rest A (k+1) ↔ 2*(k+1)+1 ∈ A := by
        rw [rest_mem]
        exact ⟨And.left, fun h => ⟨h, by intros; omega⟩⟩
      have h := ih (by omega)
      rw [Nat.succ_sub_one] at h
      rw [rest, Nat.succ_sub_one, Paths.count, mark]
      by_cases hn : 2*(k+1)+1 ∈ A
      · have hcard := Finset.card_erase_add_one (e.mpr hn)
        simp only [hn, decide_true, ite_true]
        omega
      · rw [Finset.erase_eq_of_notMem (mt e.mp hn)]
        simp [hn, h]


/-- Geometric inputs for two towers with different initial colored sequences.
The polynomials may be cleared of rational denominators before forming the
integer coordinate vectors w. Only their values at the forced odd roots
are needed in coordinates. -/
structure Data where
  k : ℕ → ℕ
  w : ℕ → ℕ → ℤ
  p : ℕ → ℚ[X]
  A : ℕ → Finset ℕ
  low : ∀ i, ∀ n ∈ A i, 2 ≤ n
  positive : ∀ i, 0 < k i
  degree : ∀ i, (p i).natDegree = k i
  last : ∀ i, w i (k i) ≠ 0
  forced : ∀ i, Paths.roots (w i) (k i) (k (i+1))
  odd_roots : ∀ i, ∀ j < k (i+1), (p i).eval (oddPt j) = 0
  agreement : ∀ i, ∀ n ∈ A i, (p i).eval (point n) = 0
  invisible : ∀ i s, 0 < s → s < k (i+1) → 2*s+1 ∈ A i → w (i+1) s = 0

namespace Data
variable (D : Data)

/-- Every outside count follows from the polynomial root data. -/
theorem outside_bound (i : ℕ) :
    (rest (D.A i) (D.k (i+1))).card + D.k (i+1) ≤ D.k i := by
  have hp : D.p i ≠ 0 := by
    intro h
    have e := D.degree i
    rw [h, natDegree_zero] at e
    have := D.positive i
    omega
  rw [Nat.add_comm, ← D.degree i]
  exact oneStep hp (D.odd_roots i) (fun _ hn => (rest_mem.mp hn).2)
    (fun n hn => D.agreement i n (rest_mem.mp hn).1)

def tower : Paths.Tower where
  k := D.k
  w := D.w
  outside := fun i => (rest (D.A i) (D.k (i+1))).card
  odd := fun i => mark (D.A i)
  positive := D.positive
  last := D.last
  forced := D.forced
  outside_bound := D.outside_bound
  invisible := fun i s hs hlt hm => D.invisible i s hs hlt (of_decide_eq_true hm)

theorem total_eq (N : ℕ) :
    D.tower.total N = ∑ i ∈ Finset.range N, (D.A i).card := by
  induction N with
  | zero => simp [Paths.Tower.total]
  | succ N ih =>
    rw [Paths.Tower.total, ih, Finset.sum_range_succ]
    exact congrArg (_ + ·) (split_count (D.low N) (D.k (N+1)) (D.positive (N+1)))

/-- Simultaneous bound for arbitrary finite sets of agreeing dimensions. -/
theorem linear (N : ℕ) :
    (∑ i ∈ Finset.range N, (D.A i).card) ≤ 3 * D.k 0 - 4 := by
  rw [← D.total_eq N]
  exact Jones.Certificate.linear D.tower N

end Data

#print axioms oneStep
#print axioms split_count
#print axioms Data.outside_bound
#print axioms Data.linear

end Jones.Outside
