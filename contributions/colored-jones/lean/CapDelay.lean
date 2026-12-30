import Std

/-!
Ranks after truncating a list of polynomial bars. The list records
powers of w, including power zero for an invertible differential.
-/
namespace Jones.CapDelay

def rank (m : Nat) (xs : List Nat) := (xs.map (fun s => m - s)).sum

/-- The rank comparison at consecutive truncations, summed over all rows. -/
def Delay (special generic : List Nat) :=
  ∀ m : Nat, 0 < m → rank (m+1) special ≤ 2 * rank m generic

theorem zero_iff (m : Nat) (xs : List Nat) :
    rank m xs = 0 ↔ ∀ s ∈ xs, m ≤ s := by
  induction xs with
  | nil => simp [rank]
  | cons x xs ih =>
    rw [show rank m (x::xs) = m-x + rank m xs by simp [rank]]
    simp [ih, Nat.sub_eq_zero_iff_le]

theorem one (xs : List Nat) : rank 1 xs = xs.count 0 := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [show rank 1 (x::xs) = 1-x + rank 1 xs by simp [rank], ih]
    cases x <;> simp [Nat.add_comm]

theorem two (xs : List Nat) (pos : ∀ s ∈ xs, 0 < s) :
    rank 2 xs = xs.count 1 := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    have hx := pos x (by simp)
    rw [show rank 2 (x::xs) = 2-x + rank 2 xs by simp [rank],
        ih (fun s hs => pos s (by simp [hs]))]
    match x with
    | 0 => omega
    | 1 => simp [Nat.add_comm]
    | y+2 => simp

variable {s g : List Nat}

theorem postpone (h : Delay s g) {j : Nat} (pos : 0 < j)
    (start : ∀ r ∈ g, j ≤ r) : ∀ r ∈ s, j < r := by
  have b := h j pos
  rw [(zero_iff j g).mpr start, Nat.mul_zero] at b
  exact (zero_iff _ _).mp (Nat.eq_zero_of_le_zero b)

theorem excess (h : Delay s g) (pos : ∀ r ∈ s, 0 < r)
    (n d : Nat) (cost : n = d*d + 2*g.count 0) :
    d*d + s.count 1 ≤ n := by
  have b := h 1 (by decide)
  rw [two s pos, one] at b
  omega

theorem all_short (h : Delay s g) (short : ∀ r ∈ s, r = 1)
    (n d : Nat) (cost : n = d*d + 2*g.count 0)
    (total : n = 1 + 2*s.length) : 2*(d*d) ≤ n+1 := by
  have b := excess h (fun r hr => by rw [short r hr]; decide) n d cost
  have c : s.count 1 = s.length := List.count_eq_length.mpr fun b hb => (short b hb).symm
  omega

#print axioms zero_iff
#print axioms one
#print axioms two
#print axioms postpone
#print axioms excess
#print axioms all_short
end Jones.CapDelay
