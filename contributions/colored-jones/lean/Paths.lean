import Std

/-!
# Simultaneous separation in all colors

The leading polynomial is expressed in the B basis after clearing rational
denominators. The general theorem on invertibility of the admissible path
minors is a hypothesis, as are the root and valuation data for the tower.
The arguments below select the minor, apply it to the actual support, count
vanishing coordinates and sum the resulting estimates over all stages.

Support positions i and selected column positions j start at 0. A basis index
a starts at 1. The j-th odd dimension is 2*j+1, including dimension one.
-/

namespace Jones.Paths

/-- B_a(n²) with B_a(X) = 4^a ∏_{b=1}^a (X-b²). -/
def entry (n : Nat) : Nat → Int
  | 0 => 1
  | a+1 => entry n a * 4 * ((n : Int)^2 - ((a+1 : Nat) : Int)^2)

/-- Sum over zero-based positions [0,r). -/
def sum (f : Nat → Int) : Nat → Int
  | 0 => 0
  | r+1 => sum f r + f r

theorem sum_congr {f g : Nat → Int} {r : Nat} (e : ∀ i, i < r → f i = g i) :
    sum f r = sum g r := by
  induction r with
  | zero => rfl
  | succ r ih =>
    rw [sum, sum, ih (fun i hi => e i (by omega)), e r (by omega)]

def increasing (a : Nat → Nat) (r : Nat) : Prop :=
  ∀ i j, i < j → j < r → a i < a j

/-- The path determinant statement used in the paper. A vector in the left
kernel of an admissible square minor must vanish. -/
def PathMinors : Prop :=
  ∀ (r : Nat) (a n : Nat → Nat) (v : Nat → Int), 0 < r →
    increasing a r → increasing n r →
    (∀ j, j < r → 0 < a j ∧ a j < n j) →
    (∀ j, j < r → sum (fun i => v i * entry (n j) (a i)) r = 0) →
    ∀ i, i < r → v i = 0

/-- Count nonzero B coefficients among indices 1 through d. -/
def size (w : Nat → Int) : Nat → Nat
  | 0 => 0
  | d+1 => if w (d+1) = 0 then size w d else size w d + 1

/-- Append d+1 when it belongs to the support. Only positions i < size w d
will be used in the resulting enumeration. -/
def pos (w : Nat → Int) : Nat → Nat → Nat
  | 0, _ => 0
  | d+1, i =>
    if w (d+1) ≠ 0 ∧ i = size w d then d+1 else pos w d i

variable {w : Nat → Int} {d h i : Nat}

theorem size_le (w : Nat → Int) (d : Nat) : size w d ≤ d := by
  induction d with
  | zero => exact Nat.le_refl 0
  | succ d ih => rw [size]; split <;> omega

theorem size_pos (hd : 0 < d) (hl : w d ≠ 0) : 0 < size w d := by
  cases d with
  | zero => omega
  | succ d => rw [size, ite_eq_right hl]; omega

theorem old (hi : i < size w d) : pos w (d+1) i = pos w d i := by
  rw [pos, ite_eq_right (fun h => (Nat.ne_of_lt hi) h.2)]

theorem fresh (hw : w (d+1) ≠ 0) : pos w (d+1) (size w d) = d+1 := by
  rw [pos, ite_eq_left ⟨hw,rfl⟩]

theorem pos_bounds (hi : i < size w d) :
    0 < pos w d i ∧ pos w d i + size w d ≤ d + i + 1 ∧ w (pos w d i) ≠ 0 := by
  induction d with
  | zero => rw [size] at hi; omega
  | succ d ih =>
    by_cases hp : i < size w d
    · have := ih hp
      rw [old hp, size]
      split <;> omega
    · rw [size] at hi
      split at hi
      · omega
      · rename_i hn
        rw [show i = size w d by omega, fresh hn, size, ite_eq_right hn]
        omega

theorem sorted (w : Nat → Int) (d : Nat) : increasing (pos w d) (size w d) := by
  induction d with
  | zero => intro _ _ _ h; rw [size] at h; omega
  | succ d ih =>
    intro i j hij hj
    rw [size] at hj
    have hi : i < size w d := by split at hj <;> omega
    rw [old hi]
    by_cases hp : j < size w d
    · rw [old hp]
      exact ih i j hij hp
    · split at hj
      · omega
      · rename_i hn
        rw [show j = size w d by omega, fresh hn]
        have := pos_bounds hi
        omega

/-- Evaluating on the support gives the full polynomial value. -/
theorem sparse (w : Nat → Int) (d n : Nat) :
    sum (fun i => w (pos w d i) * entry n (pos w d i)) (size w d) =
    sum (fun i => w (i+1) * entry n (i+1)) d := by
  induction d with
  | zero => rfl
  | succ d ih =>
    have hprev : sum (fun i => w (pos w (d+1) i) * entry n (pos w (d+1) i))
        (size w d) = sum (fun i => w (i+1) * entry n (i+1)) d := by
      rw [← ih]
      apply sum_congr
      intro i hi
      rw [old hi]
    rw [size]
    conv => rhs; rw [sum]
    split
    · rename_i hz
      rw [hprev, hz, Int.zero_mul, Int.add_zero]
    · rename_i hn
      rw [sum, hprev, fresh hn]

/-- The first h odd dimensions give roots at their squares. -/
def roots (w : Nat → Int) (d h : Nat) : Prop :=
  ∀ b, b < h → sum (fun i => w (i+1) * entry (2*b+1) (i+1)) d = 0

/-- Choose the last r of the first h odd dimensions. -/
def selected (h r j : Nat) := 2 * (h-r+j) + 1

theorem select_minor (hh : h ≤ d) (few : d + size w d < 2*h) :
    increasing (selected h (size w d)) (size w d) ∧
    ∀ j, j < size w d →
      0 < pos w d j ∧ pos w d j < selected h (size w d) j ∧
      h - size w d + j < h := by
  constructor
  · intro i j hij _
    unfold selected
    omega
  · intro j hj
    have := pos_bounds hj
    unfold selected
    omega

theorem support_bound (minor : PathMinors) (hd : 0 < d) (hl : w d ≠ 0)
    (hh : h ≤ d) (hr : roots w d h) : 2*h ≤ d + size w d := by
  apply Nat.le_of_not_gt
  intro few
  obtain ⟨inc, info⟩ := select_minor hh few
  have hp := size_pos hd hl
  have vanish := minor (size w d) (pos w d) (selected h (size w d))
    (fun i => w (pos w d i)) hp (sorted w d) inc
    (fun i hi => ⟨(info i hi).1, (info i hi).2.1⟩)
  have ker : ∀ j, j < size w d →
      sum (fun i => w (pos w d i) * entry (selected h (size w d) j) (pos w d i))
        (size w d) = 0 := by
    intro j hj
    rw [sparse]
    exact hr _ (info j hj).2.2
  exact (pos_bounds hp).2.2 (vanish ker 0 hp)

/-- Number of zero coordinates of w among indices 1 through d. -/
def zeros (w : Nat → Int) : Nat → Nat
  | 0 => 0
  | a+1 => if w (a+1) = 0 then zeros w a + 1 else zeros w a

theorem split_support (w : Nat → Int) (d : Nat) : zeros w d + size w d = d := by
  induction d with
  | zero => rfl
  | succ d ih => rw [zeros, size]; split <;> omega

theorem zero_bound (minor : PathMinors) (hd : 0 < d) (hl : w d ≠ 0)
    (hh : h ≤ d) (hr : roots w d h) : zeros w d ≤ 2*(d-h) := by
  have := support_bound minor hd hl hh hr
  have := split_support w d
  omega

/-- Count true entries among indices 1 through d. -/
def count (f : Nat → Bool) : Nat → Nat
  | 0 => 0
  | a+1 => count f a + (if f (a+1) then 1 else 0)

theorem count_le (f : Nat → Bool) (w : Nat → Int) (d : Nat)
    (invisible : ∀ a, 0 < a → a ≤ d → f a = true → w a = 0) :
    count f d ≤ zeros w d := by
  induction d with
  | zero => exact Nat.le_refl 0
  | succ d ih =>
    have := ih (fun a ha h => invisible a ha (by omega))
    rw [count, zeros]
    split
    · rename_i h
      rw [ite_eq_left (invisible (d+1) (by omega) (by omega) h)]
      omega
    · split <;> omega

/-- Data for any finite selection of agreeing dimensions at each stage.
outside i counts selected dimensions outside the first k(i+1) odd ones.
odd i s marks agreement at dimension 2s+1 inside the latter list.
The valuation argument gives invisible, and the elementary polynomial
root bound gives outside_bound. -/
structure Tower where
  k : Nat → Nat
  w : Nat → Nat → Int
  outside : Nat → Nat
  odd : Nat → Nat → Bool
  positive : ∀ i, 0 < k i
  last : ∀ i, w i (k i) ≠ 0
  forced : ∀ i, roots (w i) (k i) (k (i+1))
  outside_bound : ∀ i, outside i + k (i+1) ≤ k i
  invisible : ∀ i s, 0 < s → s < k (i+1) → odd i s = true → w (i+1) s = 0

namespace Tower
variable (T : Tower)

theorem weak_drop (i : Nat) : T.k (i+1) ≤ T.k i := by
  have := T.outside_bound i
  omega

def agreements (i : Nat) := T.outside i + count (T.odd i) (T.k (i+1) - 1)

theorem small_odd (minor : PathMinors) (i : Nat) :
    count (T.odd i) (T.k (i+1) - 1) ≤ 2 * (T.k (i+1) - T.k (i+2)) := by
  have h := count_le (T.odd i) (T.w (i+1)) (T.k (i+1)-1)
    (fun a ha hb => T.invisible i a ha (by omega))
  have g := zero_bound minor (T.positive (i+1)) (T.last (i+1))
    (T.weak_drop (i+1)) (T.forced (i+1))
  rw [show i+1+1 = i+2 by rfl] at g
  have mono : zeros (T.w (i+1)) (T.k (i+1)-1) ≤ zeros (T.w (i+1)) (T.k (i+1)) := by
    cases T.k (i+1) with
    | zero => exact Nat.le_refl 0
    | succ d =>
      rw [Nat.succ_sub_one, zeros.eq_2 _ d]
      split <;> omega
  omega

theorem stage (minor : PathMinors) (i : Nat) :
    T.agreements i ≤ (T.k i - T.k (i+1)) + 2 * (T.k (i+1) - T.k (i+2)) := by
  unfold agreements
  have := T.outside_bound i
  have := T.small_odd minor i
  omega

def total : Nat → Nat
  | 0 => 0
  | n+1 => total n + T.agreements n

theorem telescope (minor : PathMinors) (n : Nat) :
    T.total n + T.k n + 2*T.k (n+1) ≤ T.k 0 + 2*T.k 1 := by
  induction n with
  | zero => simp [total]
  | succ n ih =>
    rw [total]
    have := T.stage minor n
    have := T.weak_drop n
    have b := T.weak_drop (n+1)
    rw [show n+1+1 = n+2 by rfl] at b ⊢
    omega

theorem linear (minor : PathMinors) (n : Nat) :
    T.total n ≤ T.k 0 - 1 + 2*(T.k 1 - 1) ∧
    T.k 0 - 1 + 2*(T.k 1 - 1) ≤ 3*(T.k 0 - 1) := by
  have := T.telescope minor n
  have := T.positive n
  have := T.positive (n+1)
  have : T.k 1 ≤ T.k 0 := T.weak_drop 0
  omega

/-- The last drop saves a slot. For k ≥ 2 the resulting bound is 3*k−4. -/
def potential (k : Nat) := 2*(k-1)-1

theorem terminal_saving (minor : PathMinors) (n : Nat) :
    T.total n + T.k n + potential (T.k (n+1)) ≤ T.k 0 + potential (T.k 1) := by
  induction n with
  | zero => simp [total]
  | succ n ih =>
    have count_all : ∀ (f : Nat → Bool) d, count f d ≤ d := by
      intro f d
      induction d with
      | zero => exact Nat.le_refl 0
      | succ d h => rw [count]; split <;> omega
    have hh := count_all (T.odd n) (T.k (n+1)-1)
    have ho := T.outside_bound n
    have hs := T.small_odd minor n
    have hp : 0 < T.k (n+2) := T.positive (n+2)
    have hw : T.k (n+2) ≤ T.k (n+1) := T.weak_drop (n+1)
    rw [total, agreements, show n+1+1 = n+2 by rfl]
    unfold potential at ih ⊢
    omega

theorem linear_saved (minor : PathMinors) (n : Nat) :
    T.total n ≤ (T.k 0 - 1) + potential (T.k 1) ∧
    (T.k 0 - 1) + potential (T.k 1) ≤ 3*T.k 0 - 4 := by
  have hs := T.terminal_saving minor n
  have := T.positive n
  have : T.k 1 ≤ T.k 0 := T.weak_drop 0
  unfold potential at hs ⊢
  omega

end Tower

#print axioms select_minor
#print axioms support_bound
#print axioms zero_bound
#print axioms Tower.stage
#print axioms Tower.telescope
#print axioms Tower.linear
#print axioms Tower.linear_saved

end Jones.Paths
