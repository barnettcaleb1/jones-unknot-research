import Mathlib.Data.ENat.Basic

/-!
# Propagation of orders on a doubling interval

Use extended natural numbers for orders so zero coefficients may have
infinite order. The application must supply the two local order laws in
`Step` for the actual rows. The proof allows arbitrary behavior at indices
below the interval, including rows with cancellation.
-/

namespace Jones.BandOrder

def parent (i : ℕ) := (i + 1) / 2

def L (k l : ℕ) := (k - 1) * 2 ^ l

def U (k l : ℕ) := k * 2 ^ l

def C : ℕ → ℕ → ℕ
  | 0, _ => 0
  | l + 1, i => i + C l (parent i)

def InBand (k l i : ℕ) : Prop := L k l < i ∧ i ≤ U k l

structure Bounds (k l : ℕ) (v : ℕ → ℕ∞) : Prop where
  inside : ∀ i, InBand k l i → v i = C l i
  above : ∀ i, U k l < i → (C l (U k l) : ℕ∞) < v i

variable {k l i j : ℕ} {v w : ℕ → ℕ∞}

theorem C_mono (l : ℕ) : Monotone (C l) := by
  induction l with
  | zero => exact fun _ _ _ => le_rfl
  | succ l ih =>
    intro i j h
    exact Nat.add_le_add h (ih (show parent i ≤ parent j by unfold parent; omega))

theorem C_strict (hl : 0 < l) : StrictMono (C l) := by
  cases l with
  | zero => omega
  | succ l =>
    intro i j h
    have hp : parent i ≤ parent j := by unfold parent; omega
    exact Nat.add_lt_add_of_lt_of_le h (C_mono l hp)

theorem parent_upper (k l : ℕ) : parent (U k (l + 1)) = U k l := by
  unfold parent U
  rw [Nat.pow_succ, ← Nat.mul_assoc]
  omega

theorem parent_band (hi : InBand k (l + 1) i) : InBand k l (parent i) := by
  unfold InBand L U at *
  rw [Nat.pow_succ, ← Nat.mul_assoc, ← Nat.mul_assoc] at hi
  unfold parent
  omega

/-- At depth zero the interval is a singleton. At positive depth the
cost itself increases strictly within the interval. -/
theorem Bounds.unique (hv : Bounds k l v) (hi : InBand k l i) (hij : i < j) :
    v i < v j := by
  rw [hv.inside i hi]
  by_cases hj : U k l < j
  · exact (ENat.natCast_le_natCast.mpr (C_mono l hi.2)).trans_lt (hv.above j hj)
  · rw [hv.inside j ⟨hi.1.trans hij, Nat.le_of_not_gt hj⟩]
    have hl : 0 < l := by
      by_contra bad
      have hz : l = 0 := by omega
      subst l
      simp [InBand, L, U] at hi hj
      omega
    exact ENat.natCast_lt_natCast.mpr (C_strict hl hij)

theorem Bounds.parent_unique (hv : Bounds k l v) (hi : InBand k (l + 1) i) :
    InBand k l (parent i) ∧ ∀ j, parent i < j → v (parent i) < v j :=
  ⟨parent_band hi, fun _ hj => hv.unique (parent_band hi) hj⟩

theorem Bounds.next_above (hv : Bounds k l v) (hi : U k (l + 1) < i)
    (hj : parent i ≤ j) : (C (l + 1) (U k (l + 1)) : ℕ∞) < i + v j := by
  have hj' : U k l < j := by
    unfold U at hi ⊢
    rw [Nat.pow_succ, ← Nat.mul_assoc] at hi
    unfold parent at hj
    omega
  rw [C, parent_upper, ENat.natCast_add]
  exact ENat.add_lt_add (ENat.natCast_lt_natCast.mpr hi) (hv.above j hj')

/-- A strictly smallest parent gives an exact order. A common strict
lower bound for every possible input survives the row operation. -/
structure Step (v w : ℕ → ℕ∞) : Prop where
  leading : ∀ i, 0 < i → (∀ j, parent i < j → v (parent i) < v j) →
    w i = i + v (parent i)
  lower : ∀ i, 0 < i → ∀ b : ℕ, (∀ j, parent i ≤ j → (b : ℕ∞) < i + v j) →
    (b : ℕ∞) < w i

theorem Bounds.propagate (hv : Bounds k l v) (hstep : Step v w) : Bounds k (l + 1) w := by
  constructor
  · intro i hi
    obtain ⟨hp, hmin⟩ := hv.parent_unique hi
    rw [hstep.leading i (Nat.zero_le _ |>.trans_lt hi.1) hmin, hv.inside _ hp,
        C, ENat.natCast_add]
  · intro i hi
    exact hstep.lower i (Nat.zero_le _ |>.trans_lt hi) _ (fun _ hj => hv.next_above hi hj)

/-- The initial exact order and strict tail suffice at every depth. -/
theorem tower (v : ℕ → ℕ → ℕ∞) (hk : 0 < k)
    (start : v 0 k = 0) (tail : ∀ i, k < i → 0 < v 0 i)
    (step : ∀ l, Step (v l) (v (l + 1))) (l : ℕ) : Bounds k l (v l) := by
  induction l with
  | zero =>
    constructor
    · intro i hi
      simp [InBand, L, U] at hi
      have : i = k := by omega
      subst i
      exact start
    · simpa [U, C, ENat.natCast_zero] using tail
  | succ l ih => exact ih.propagate (step l)

#print axioms C_mono
#print axioms C_strict
#print axioms parent_upper
#print axioms parent_band
#print axioms Bounds.unique
#print axioms Bounds.parent_unique
#print axioms Bounds.next_above
#print axioms Bounds.propagate
#print axioms tower

end Jones.BandOrder
