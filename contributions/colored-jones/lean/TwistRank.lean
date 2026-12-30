import Mathlib.Tactic.Linarith
import Mathlib.Data.Nat.Find

/-!
# Rank growth along a ray of integer framings

Triangle ranks are inputs. The offset is a minimum achieved at a finite
framing. All drops in the offset cost at least two dimensions.
-/
namespace Jones.TwistRank

/-- Exactness gives the three sums of ranks of consecutive maps. -/
def triangle (a b c : ℕ) : Prop :=
  ∃ x y z : ℕ, a = x + y ∧ b = y + z ∧ c = z + x

theorem change {a b c : ℕ} (t : triangle a b c) :
    a ≤ b+c ∧ b ≤ a+c ∧ c ≤ a+b ∧ ∃ z, a+c = b+2*z := by
  obtain ⟨x,y,z,rfl,rfl,rfl⟩ := t
  exact ⟨by omega, by omega, by omega, x, by omega⟩

variable {f : ℕ → ℕ} {d : ℕ}

def Ray (f : ℕ → ℕ) (d : ℕ) : Prop :=
  ∀ i k, triangle (f i) (f (i+k)) (k*d)

theorem uniform (h : Ray f d) (n : ℕ) :
    n*d ≤ f n + f 0 ∧ f n ≤ n*d + f 0 ∧ ∃ z, f 0+n*d = f n+2*z := by
  have t := change (h 0 n)
  rw [zero_add] at t
  exact ⟨by omega, by omega, t.2.2.2⟩

theorem zero_slope (h : Ray f d) : d = 0 ↔ ∀ n, f n = f 0 := by
  constructor
  · intro hd n
    have t := change (h 0 n)
    rw [zero_add, hd, Nat.mul_zero] at t
    omega
  · intro e
    by_contra bad
    have a := (uniform h (2*f 0+1)).1
    rw [e (2*f 0+1)] at a
    have b : 2*f 0+1 ≤ (2*f 0+1)*d := Nat.le_mul_of_pos_right _ (by omega)
    omega

/-- After translating by the initial rank the intercept is nonnegative. -/
def offset (f : ℕ → ℕ) (d n : ℕ) := f n + f 0 - n*d

theorem decreasing (h : Ray f d) {i j : ℕ} (hij : i ≤ j) :
    offset f d j ≤ offset f d i := by
  obtain ⟨k,rfl⟩ := Nat.exists_eq_add_of_le hij
  have t := change (h i k)
  unfold offset
  rw [Nat.add_mul]
  omega

/-- The same intercept works at every sufficiently large index, with a
    parity constraint and an explicit bound on its possible values. -/
theorem affine (h : Ray f d) :
    ∃ i z : ℕ, z ≤ f 0 ∧ ∀ n ≥ i, f n + 2*z = f 0 + n*d := by
  classical
  have hex : ∃ u, ∃ i, offset f d i = u := ⟨_,0,rfl⟩
  obtain ⟨i,hi⟩ := Nat.find_spec hex
  obtain ⟨b,_,z,hz⟩ := uniform h i
  refine ⟨i,z,by omega,?_⟩
  intro n hn
  have le := Nat.find_min' hex (show ∃ i, offset f d i = offset f d n from ⟨n,rfl⟩)
  have eq := Nat.le_antisymm (decreasing h hn) (hi.symm ▸ le : offset f d i ≤ offset f d n)
  have bn := (uniform h n).1
  unfold offset at eq
  omega

#print axioms change
#print axioms uniform
#print axioms zero_slope
#print axioms decreasing
#print axioms affine

end Jones.TwistRank
