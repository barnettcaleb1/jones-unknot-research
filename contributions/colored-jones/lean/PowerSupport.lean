import Std

/-!
# Comparing two Euler Wronskian order estimates

The construction of the relation, its size, and the two order estimates
are inputs. All subtractions are natural subtraction.
-/
namespace Jones.PowerSupport

variable {m H L S Q W C s : Nat}

/-- The common order Q cancels even if m is smaller than L-2. -/
theorem cost (lower : Q + (m - (L - 2)) * S ≤ W)
    (upper : W + m * H ≤ Q + m * S + C) :
    m * H ≤ (L - 2) * S + C := by
  rw [Nat.sub_mul] at lower
  omega

/-- The error C is smaller than one complete unit of height H,
so the integral power bound loses nothing. -/
theorem bound (hm : 0 < m) (gap : C < H) (size : L ≤ s) (mass : S ≤ L * H)
    (lower : Q + (m - (L - 2)) * S ≤ W) (upper : W + m * H ≤ Q + m * S + C) :
    m + 2 * s ≤ s ^ 2 := by
  have cap : (L - 2) * S ≤ (s - 2) * (s * H) :=
    Nat.mul_le_mul (Nat.sub_le_sub_right size 2) (Nat.le_trans mass (Nat.mul_le_mul_right H size))
  have h := cost lower upper
  have near : m * H < ((s - 2) * s + 1) * H := by
    rw [Nat.add_mul, Nat.one_mul, Nat.mul_assoc]
    omega
  have discrete : m < (s - 2) * s + 1 := Nat.lt_of_mul_lt_mul_right near
  rw [Nat.sub_mul] at discrete
  rw [Nat.pow_two]
  omega

theorem no_two_terms (hm : 0 < m) (gap : C < H) (small : L ≤ 2) (mass : S ≤ L * H)
    (lower : Q + (m - (L - 2)) * S ≤ W) (upper : W + m * H ≤ Q + m * S + C) :
    False := by
  have h := bound hm gap small mass lower upper
  omega

/-- Every power beyond this threshold requires more than s terms. -/
theorem witness (s t : Nat) (test : s ^ 2 - 2 * s < m)
    (gap : C < H) (size : L ≤ t) (mass : S ≤ L * H)
    (lower : Q + (m - (L - 2)) * S ≤ W) (upper : W + m * H ≤ Q + m * S + C) :
    s < t := by
  by_cases small : t ≤ s
  · have h := bound (by omega) gap (Nat.le_trans size small) mass lower upper
    omega
  · omega

/-- All parameters in the estimates may vary with the power. -/
theorem unbounded (terms : Nat → Nat)
    (estimates : ∀ m, 0 < m → ∃ H L S Q W C : Nat,
      C < H ∧ L ≤ terms m ∧ S ≤ L * H ∧
      Q + (m - (L - 2)) * S ≤ W ∧ W + m * H ≤ Q + m * S + C) :
    ∀ s : Nat, s < terms (s ^ 2 - 2 * s + 1) := by
  intro s
  obtain ⟨_, _, _, _, _, _, gap, size, mass, lower, upper⟩ :=
    estimates (s ^ 2 - 2 * s + 1) (Nat.succ_pos _)
  exact witness s _ (Nat.lt_succ_self _) gap size mass lower upper

#print axioms cost
#print axioms bound
#print axioms no_two_terms
#print axioms witness
#print axioms unbounded
end Jones.PowerSupport
