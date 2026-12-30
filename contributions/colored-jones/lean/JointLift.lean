import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
# Filling the missing third-color residue

Inputs on paper: the ordered adjoint-trace formula for the theta,
realization by signed surgeries, and necessity of the lattice condition.
The last result takes the residual normalized negative coordinate after
the ordinary and positive coordinates have been eliminated.
-/
namespace Jones.JointLift

def u (j : ℕ) : ℤ := (-2)^j - 1 + 3^j

/-- Three times the negative evaluation divided by 2^(i+j). -/
def theta (i j : ℕ) : ℤ :=
  -30*u (i+j) - 6*u i*u j + u (i+1)*u (j+1)

def residue (k : ℕ) : ℤ := 648*(-2)^k + 21 - 1647*3^k

theorem initial :
    -60 + 24 + (36 : ℤ) = 0 ∧
    -320 + 64 + (256 : ℤ) = 0 ∧
    16 * theta 2 2 + 3 * (5184 + 9216) = 3 * (-30 * 2^5 * 4) := by
  decide

theorem theta_difference (k : ℕ) :
    2 * theta 2 (k+3) - theta 3 (k+2) = 6 * residue k := by
  unfold theta u residue
  rw [show 2 + (k+3) = k+5 by omega, show 3 + (k+2) = k+5 by omega]
  simp only [pow_add]
  ring

theorem mod_nine (k : ℕ) : 9 ∣ residue k - 3 := by
  exact ⟨72*(-2)^k + 2 - 183*3^k, by unfold residue; ring⟩

private theorem powers (m : ℤ) (h : 3 ∣ m + 1) (k : ℕ) :
    ∃ a b : ℤ, a * 3^k + b * m = 1 := by
  induction k with
  | zero => exact ⟨1, 0, by ring⟩
  | succ k ih =>
    obtain ⟨a, b, e⟩ := ih
    obtain ⟨c, hc⟩ := h
    refine ⟨a*c, b - a * 3^k, ?_⟩
    calc
      _ = a * 3^k * (3*c - m) + b*m := by ring
      _ = 1 := by rw [← hc, show m+1-m = 1 by ring, mul_one, e]

/-- The second generator has normalized coordinate 4*m. The preceding
corrections have normalized raw negative coordinate in 9ℤ. -/
theorem full_pair (k m l x y : ℤ) (n : ℕ)
    (h : -30 * (4*m) = residue n + 9*k)
    (hl : 4 ∣ l-1) (hxy : 4 ∣ y-x) :
    ∃ a b c : ℤ, a = x ∧ a*l + b*(4*3^(n+1)) + c*(4*m) = y := by
  have hm : 3 ∣ m+1 := by
    obtain ⟨z, hz⟩ := mod_nine n
    omega
  obtain ⟨s, t, e⟩ := powers m hm (n+1)
  obtain ⟨v, hv⟩ := hl
  obtain ⟨w, hw⟩ := hxy
  refine ⟨x, (w-x*v)*s, (w-x*v)*t, rfl, ?_⟩
  calc
    _ = x*l + 4*(w-x*v)*(s * 3^(n+1) + t*m) := by ring
    _ = y := by
      rw [e, show l = 4*v+1 by omega]
      rw [show y = 4*w+x by omega]
      ring

#print axioms initial
#print axioms theta_difference
#print axioms mod_nine
#print axioms full_pair
end Jones.JointLift
