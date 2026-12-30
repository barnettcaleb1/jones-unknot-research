import Std

/-!
# Odd square nodes and simultaneous color observations

The polynomials here use the unscaled square-node basis B, so that the
factor 4^s from the ordinary observation formula belongs to its coefficient.
All polynomial evaluations and the change of basis are over the integers.
-/
namespace Jones.Odd

def square (n : Nat) : Int := (n : Int)^2

/-- Difference of the next square node and the next odd square node. -/
def gap (k s : Nat) : Int := square (s+1) - square (2*k+1)

/-- Integer change-of-basis coefficients including the degree-zero row. -/
def b : Nat → Nat → Int
  | 0, 0 => 1
  | 0, _+1 => 0
  | _+1, 0 => 0
  | k+1, s+1 => b k s + gap k (s+1) * b k (s+1)

theorem above {k s : Nat} (h : k < s) : b k s = 0 := by
  induction k generalizing s with
  | zero =>
    cases s with
    | zero => omega
    | succ t => rfl
  | succ k ih =>
    cases s with
    | zero => omega
    | succ t => rw [b, ih (by omega), ih (by omega), Int.mul_zero, Int.add_zero]

theorem diagonal (k : Nat) : b k k = 1 := by
  induction k with
  | zero => rfl
  | succ k ih => rw [b, ih, above (by omega), Int.mul_zero, Int.add_zero]

theorem gap_negative {k s : Nat} (hs : 0 < s) (h : s ≤ k) : gap k s < 0 := by
  have hlt : ((s+1 : Nat) : Int) < ((2*k+1 : Nat) : Int) := by omega
  have hp : (0 : Int) < ((s+1 : Nat) : Int) := by omega
  have hq : (0 : Int) < ((2*k+1 : Nat) : Int) := by omega
  have := Int.mul_lt_mul_of_pos_left hlt hp
  have := Int.mul_lt_mul_of_pos_right hlt hq
  simp only [gap, square, Int.pow_succ, Int.pow_zero, Int.one_mul]
  omega

/-- The two summands in the recursion agree in sign whenever both occur. -/
theorem alternating {k s : Nat} (hs : 0 < s) (h : s ≤ k) :
    ((k-s)%2 = 0 → 0 < b k s) ∧ ((k-s)%2 = 1 → b k s < 0) := by
  induction k generalizing s with
  | zero => omega
  | succ k ih =>
    by_cases hd : s = k+1
    · subst s
      rw [diagonal]
      omega
    cases s with
    | zero => omega
    | succ s =>
      have hg := gap_negative hs (show s+1 ≤ k by omega)
      have h2 := ih hs (show s+1 ≤ k by omega)
      rw [b]
      constructor
      · intro he
        have hx := Int.mul_pos_of_neg_of_neg hg (h2.2 (by omega))
        by_cases hh : s = 0
        · subst s
          have hz : b k 0 = 0 := by cases k <;> first | omega | rfl
          omega
        · have hy := (ih (show 0 < s by omega) (by omega)).1 (by omega)
          omega
      · intro he
        have hx := Int.mul_neg_of_neg_of_pos hg (h2.1 (by omega))
        by_cases hh : s = 0
        · subst s
          have hz : b k 0 = 0 := by cases k <;> first | omega | rfl
          omega
        · have hy := (ih (show 0 < s by omega) (by omega)).2 (by omega)
          omega

theorem nonzero {k s : Nat} (hs : 0 < s) (h : s ≤ k) : b k s ≠ 0 := by
  have := alternating hs h
  omega

def B (x : Int) : Nat → Int
  | 0 => 1
  | s+1 => B x s * (x - square (s+1))

def C (x : Int) : Nat → Int
  | 0 => 1
  | k+1 => C x k * (x - square (2*k+1))

/-- Expansion up to and including index s. -/
def partialSum (k : Nat) (x : Int) : Nat → Int
  | 0 => b k 0
  | s+1 => partialSum k x s + b k (s+1) * B x (s+1)

private theorem telescope (k : Nat) (x : Int) (s : Nat) :
    partialSum (k+1) x s + b k s * B x (s+1) =
    partialSum k x s * (x - square (2*k+1)) := by
  induction s with
  | zero =>
    cases k with
    | zero => simp [partialSum, b, B]
    | succ n => simp [partialSum, b]
  | succ s ih =>
    simp only [partialSum]
    rw [b, gap]
    simp only [B] at *
    grind

theorem expansion (k : Nat) (x : Int) : partialSum k x k = C x k := by
  induction k with
  | zero => rfl
  | succ k ih =>
    rw [partialSum, diagonal, Int.one_mul, C, ← ih]
    have ht := telescope k x k
    rw [diagonal, Int.one_mul] at ht
    exact ht

/-- A natural-number square is one of the first k odd square nodes exactly
when the input is a positive odd number less than 2k. -/
theorem C_vanishes (n k : Nat) :
    C (square n) k = 0 ↔ n % 2 = 1 ∧ n < 2*k := by
  induction k with
  | zero => simp [C]
  | succ k ih =>
    have he : square n - square (2*k+1) = 0 ↔ n = 2*k+1 := by
      unfold square
      simp only [Int.pow_succ, Int.pow_zero, Int.one_mul]
      constructor
      · intro h
        have hq : (0 : Int) < ((2*k+1 : Nat) : Int) := by omega
        have hp := Int.natCast_nonneg n
        by_cases hlt : (n : Int) < ((2*k+1 : Nat) : Int)
        · have := Int.mul_le_mul_of_nonneg_left (Int.le_of_lt hlt) hp
          have := Int.mul_lt_mul_of_pos_right hlt hq
          omega
        · by_cases hgt : (n : Int) > ((2*k+1 : Nat) : Int)
          · have := Int.mul_lt_mul_of_pos_left hgt hq
            have := Int.mul_le_mul_of_nonneg_right (Int.le_of_lt hgt) hp
            omega
          · omega
      · intro h
        rw [h, Int.sub_self]
    rw [C, Int.mul_eq_zero, ih, he]
    omega

/-- A constant triple excludes every agreement, assuming the two leading
term tests from the Whitehead calculation. The first probes the polynomial at
the square of the dimension. The second probes one coefficient at the next
stage, using the odd-dimensional Newton interpolation of the current stage. -/
theorem simultaneous {k : Nat → Nat} {agree : Nat → Nat → Prop}
    (ordinaryProbe : ∀ i n, k i = k (i+1) → 2 ≤ n →
      C (square n) (k i) ≠ 0 → ¬ agree i n)
    (oddProbe : ∀ i s, k (i+1) = k (i+2) → 1 ≤ s → s ≤ k (i+1) →
      b (k (i+1)) s ≠ 0 → ¬ agree i (2*s+1))
    (i : Nat) (h₁ : k i = k (i+1)) (h₂ : k (i+1) = k (i+2)) :
    ∀ n, 2 ≤ n → ¬ agree i n := by
  intro n hn
  by_cases h : C (square n) (k i) = 0
  · have := (C_vanishes n (k i)).mp h
    have he : n = 2*(n/2)+1 := by omega
    have hp : 0 < n/2 := by omega
    have hu : n/2 ≤ k (i+1) := by omega
    rw [he]
    exact oddProbe i _ h₂ hp hu (nonzero hp hu)
  · exact ordinaryProbe i n h₁ hn h

open scoped Classical

/-- Count stages in [0,N) admitting even one dimension of agreement. -/
noncomputable def stageCount (bad : Nat → Prop) : Nat → Nat
  | 0 => 0
  | N+1 => stageCount bad N + (if bad N then 1 else 0)

/-- Abstract counting argument, valid for any predicate excluded on
constant triples. The potential k_i + k_{i+1} pays for each bad stage. -/
theorem count_bound {k : Nat → Nat} {bad : Nat → Prop}
    (pos : ∀ i, 1 ≤ k i) (dec : ∀ i, k (i+1) ≤ k i)
    (clean : ∀ i, k i = k (i+1) → k (i+1) = k (i+2) → ¬ bad i) (N : Nat) :
    stageCount bad N ≤ 2*(k 0 - 1) := by
  have budget : stageCount bad N + k N + k (N+1) ≤ k 0 + k 1 := by
    induction N with
    | zero => simp [stageCount]
    | succ n ih =>
      have := dec n
      have := dec (n+1)
      have eq : k (n+2) = k (n+1+1) := rfl
      rw [stageCount]
      split
      · rename_i h
        have ht : k (n+2) < k n := by
          apply Classical.byContradiction
          intro hn
          exact clean n (by omega) (by omega) h
        omega
      · omega
  have := pos N
  have := pos (N+1)
  have hg : k 1 ≤ k 0 := dec 0
  omega

theorem color_bound {k : Nat → Nat} {agree : Nat → Nat → Prop}
    (pos : ∀ i, 1 ≤ k i) (dec : ∀ i, k (i+1) ≤ k i)
    (ordinaryProbe : ∀ i n, k i = k (i+1) → 2 ≤ n →
      C (square n) (k i) ≠ 0 → ¬ agree i n)
    (oddProbe : ∀ i s, k (i+1) = k (i+2) → 1 ≤ s → s ≤ k (i+1) →
      b (k (i+1)) s ≠ 0 → ¬ agree i (2*s+1))
    (N : Nat) :
    stageCount (fun i => ∃ n, 2 ≤ n ∧ agree i n) N ≤ 2*(k 0 - 1) := by
  apply count_bound pos dec
  intro i h₁ h₂ ha
  obtain ⟨n,hn,he⟩ := ha
  exact simultaneous ordinaryProbe oddProbe i h₁ h₂ n hn he


/-- Sum of the numbers of agreeing dimensions at stages in [0,N). -/
def pairCount (f : Nat → Nat) : Nat → Nat
  | 0 => 0
  | N+1 => pairCount f N + f N

private def potential (k : Nat) := k * (k-1)

private theorem potential_mono {u v : Nat} (h : u ≤ v) :
    potential u ≤ potential v :=
  Nat.mul_le_mul h (Nat.sub_le_sub_right h 1)

private theorem potential_step {v : Nat} (h : 1 ≤ v) :
    potential (v-1) + 2*(v-1) = potential v := by
  cases v with
  | zero => omega
  | succ t =>
    cases t with
    | zero => decide
    | succ t =>
      simp only [potential, Nat.succ_sub_one, Nat.succ_mul, Nat.mul_succ]
      omega

/-- Total agreement count over all stage-dimension pairs. The per-stage
bound comes from counting roots of a nonzero leading polynomial. Each
nonempty stage consumes at least twice its count from the two-step
potential, even if consecutive stages both have agreements. -/
theorem all_pairs_bound {k f : Nat → Nat}
    (pos : ∀ i, 1 ≤ k i) (dec : ∀ i, k (i+1) ≤ k i)
    (perStage : ∀ i, f i ≤ k i - 1)
    (clean : ∀ i, k i = k (i+1) → k (i+1) = k (i+2) → f i = 0)
    (N : Nat) : pairCount f N ≤ k 0 * (k 0 - 1) := by
  have drop (n : Nat) : 2*f n + potential (k (n+2)) ≤ potential (k n) := by
    have h₁ := dec n
    have h₂ : k (n+2) ≤ k (n+1) := dec (n+1)
    by_cases he : k n = k (n+2)
    · rw [clean n (by omega) (by omega), he, Nat.mul_zero, Nat.zero_add]
      exact Nat.le_refl _
    · have hlt : k (n+2) ≤ k n - 1 := by omega
      have := potential_mono hlt
      have := potential_step (pos n)
      have := perStage n
      omega
  have budget : 2*pairCount f N + potential (k N) + potential (k (N+1)) ≤
      potential (k 0) + potential (k 1) := by
    induction N with
    | zero => simp [pairCount]
    | succ n ih =>
      have hd : 2*f n + potential (k (n+1+1)) ≤ potential (k n) := drop n
      rw [pairCount]
      omega
  have h₀ : potential (k 1) ≤ potential (k 0) := potential_mono (dec 0)
  change pairCount f N ≤ potential (k 0)
  omega

#print axioms expansion
#print axioms alternating
#print axioms nonzero
#print axioms C_vanishes
#print axioms simultaneous
#print axioms count_bound
#print axioms color_bound
#print axioms all_pairs_bound

end Jones.Odd
