import Std

/-!
# The primitive through degree from ordinary cable degrees

Write n = r + 1 for the strand count. The through degree c and the
singly reduced cable degree are in quantum units, with z of degree -2.
On a power m the through degree after appending a braid of writhe w
is m*c + w. The existence of the two nonzero maps on polynomial lines,
the grading shifts and the stacking law are inputs from the paper.
-/

namespace Jones.CableCenter

/-- Nonzero homogeneous maps of degree -r in both directions. The two
natural numbers are the exponents of z on homogeneous generators. -/
def Pair (r : Nat) (through cable : Int) : Prop :=
  ∃ i j : Nat, through - (r : Int) = cable - 2 * i ∧
    cable - (r : Int) = through - 2 * j

/-- The degree of the composite forces the exponents to sum to r. -/
theorem exponents {r i j : Nat} {p s : Int}
    (f : p - (r : Int) = s - 2 * i) (g : s - (r : Int) = p - 2 * j) :
    i + j = r ∧ s - p = 2 * (i : Int) - r := by
  omega

theorem cable_bound {r : Nat} {p s : Int} (maps : Pair r p s) :
    (s - p).natAbs ≤ r := by
  obtain ⟨_, _, f, g⟩ := maps
  have := exponents f g
  omega

/-- The fixed braid is used on every positive connected power. -/
def PowerData (r : Nat) (w c : Int) (S : Nat → Int) : Prop :=
  ∀ m : Nat, 0 < m → Pair r ((m : Int) * c + w) (S m)

/-- A fixed error uniform over the positive powers. -/
def Estimate (S : Nat → Int) (c : Int) (error : Nat) : Prop :=
  ∀ m : Nat, 0 < m → (S m - (m : Int) * c).natAbs ≤ error

variable {r m E F : Nat} {w c d : Int} {S T U : Nat → Int}

theorem centered (h : PowerData r w c S) (hm : 0 < m) :
    (S m - w - (m : Int) * c).natAbs ≤ r := by
  have := cable_bound (h m hm)
  omega

theorem estimate (h : PowerData r w c S) :
    Estimate S c (r + w.natAbs) := by
  intro k hk
  have := centered h hk
  omega

/-- For a fixed braid, the observed degrees after subtracting writhe
have additive defect at most three times the radius. -/
theorem defect (h : PowerData r w c S) (k : PowerData r w d T)
    (l : PowerData r w (c + d) U) (hm : 0 < m) :
    ((U m - w) - (S m - w) - (T m - w)).natAbs ≤ 3 * r := by
  have a := centered h hm
  have b := centered k hm
  have ab := centered l hm
  rw [Int.mul_add] at ab
  omega

/-- It suffices to test a single power exceeding the total error. -/
theorem separate (a : (S m - (m : Int) * c).natAbs ≤ E)
    (b : (S m - (m : Int) * d).natAbs ≤ F) (big : E + F < m) : c = d := by
  have cap : ((m : Int) * (c - d)).natAbs ≤ E + F := by
    rw [Int.mul_sub]
    omega
  rw [Int.natAbs_mul, Int.natAbs_natCast] at cap
  by_cases ne : c = d
  · exact ne
  have pos : 0 < (c - d).natAbs := by omega
  have := Nat.le_mul_of_pos_right m pos
  omega

theorem unique (a : Estimate S c E) (b : Estimate S d F) : c = d :=
  separate (a (E + F + 1) (Nat.succ_pos _)) (b _ (Nat.succ_pos _)) (Nat.lt_succ_self _)

/-- A one-power formula for even centers. Int division rounds down,
including when the center is negative. -/
def recover (r : Nat) (w : Int) (S : Nat → Int) : Int :=
  2 * ((S (r + 1) - w + r) / (2 * ((r : Int) + 1)))

theorem recover_eq (h : PowerData r w c S) (even : ∃ t : Int, c = 2 * t) :
    recover r w S = c := by
  obtain ⟨t, rfl⟩ := even
  have b := centered h (Nat.succ_pos r)
  rw [Int.natCast_succ, Nat.succ_eq_add_one] at b
  have eq : ((r : Int) + 1) * (2 * t) = t * (2 * ((r : Int) + 1)) := by
    rw [Int.mul_comm 2 t, Int.mul_comm, Int.mul_assoc]
  rw [eq] at b
  have e : (S (r + 1) - w + r) / (2 * ((r : Int) + 1)) = t := by
    apply (Int.ediv_eq_iff_of_pos (by omega)).2
    omega
  unfold recover
  rw [e]

/-- A linear genus estimate for the observed knots, even with an
additive constant, gives the exact slope bound for the center. -/
theorem growth_bound (h : PowerData r w c S) (B : Nat)
    (bound : ∀ m : Nat, 0 < m → (S m).natAbs ≤ m * B + F) :
    c.natAbs ≤ B := by
  let k := r + w.natAbs + F + 1
  have hk : 0 < k := Nat.succ_pos _
  have cap : ((k : Int) * c).natAbs ≤ k * B + (r + w.natAbs + F) := by
    have := estimate h k hk
    have := bound k hk
    omega
  rw [Int.natAbs_mul, Int.natAbs_natCast] at cap
  by_cases le : c.natAbs ≤ B
  · exact le
  have cmp := Nat.mul_le_mul_left k (show B + 1 ≤ c.natAbs by omega)
  rw [Nat.mul_succ] at cmp
  have : r + w.natAbs + F < k := Nat.lt_succ_self _
  omega

/-- Bounded defect on all powers forces additivity of the recovered
centers, even if the stacking law is only known separately for each input. -/
theorem additive {e : Int} (h : PowerData r w c S) (k : PowerData r w d T)
    (l : PowerData r w e U)
    (bd : ∀ m : Nat, 0 < m → (U m - S m - T m).natAbs ≤ F) :
    e = c + d := by
  refine unique (estimate l) (F := F + 2 * (r + w.natAbs)) ?_
  intro i hi
  have a := estimate h i hi
  have b := estimate k i hi
  have ab := bd i hi
  rw [Int.mul_add]
  omega

/-- Main comparison. The integer determined by the two line maps is
exactly the unique integer center with any bounded error on all powers. -/
theorem cable_center (h : PowerData r w c S) :
    (∀ m : Nat, 0 < m → (S m - w - (m : Int) * c).natAbs ≤ r) ∧
    (∀ d : Int, (∃ B : Nat, Estimate S d B) ↔ d = c) := by
  refine ⟨fun _ hm => centered h hm, fun d => ⟨?_, ?_⟩⟩
  · rintro ⟨_, b⟩
    exact unique b (estimate h)
  · rintro rfl
    exact ⟨_, estimate h⟩

#print axioms exponents
#print axioms cable_bound
#print axioms defect
#print axioms recover_eq
#print axioms growth_bound
#print axioms additive
#print axioms cable_center

end Jones.CableCenter
