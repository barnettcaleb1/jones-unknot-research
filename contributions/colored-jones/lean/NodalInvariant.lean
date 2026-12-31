import Mathlib.Tactic.Ring

/-!
Reidemeister changes in twice the Hodge exponent and twice the
cohomological shift. Signs are encoded by a bit, one for a band
present at zero. The geometric forgetting formulas are assumptions.
-/
namespace Jones.NodalInvariant

def A (n r f v : ℤ) := n+r+f-3*v
def C (n r f v : ℤ) := A n r f v - 2*f + 2*v

def cancels (n r f v dn dr df dv h b : ℤ) : Prop :=
  A (n+dn) (r+dr) (f+df) (v+dv) + 2*h = A n r f v ∧
  C (n+dn) (r+dr) (f+df) (v+dv) + 2*b = C n r f v

theorem loop (n r f v p : ℤ) :
    cancels n r f v 1 0 p (1-p) (1-2*p) 0 := by
  unfold cancels C A
  constructor <;> ring

theorem leaf (n r f v p : ℤ) :
    cancels n r f v 1 1 p p (p-1) (p-1) := by
  unfold cancels C A
  constructor <;> ring

theorem parallel (n r f v : ℤ) :
    cancels n r f v 2 0 1 1 0 0 := by
  unfold cancels C A
  constructor <;> ring

theorem bigon (n r f v : ℤ) :
    cancels n r f v 2 2 1 1 (-1) (-1) := by
  unfold cancels C A
  constructor <;> ring

theorem triangle (n r f v p : ℤ) :
    cancels n r f v 0 1 (2*p-1) 0 (-p) (p-1) := by
  unfold cancels C A
  constructor <;> ring

theorem nodalLowerBound (p q n : ℕ) (h : n ≤ p) (chi : p=q+1) :
    2*n ≤ p+q+1 := by omega

theorem endpoint (m : ℕ) (h : 2 ≤ m) :
    3 ≤ 2*(m^2-m)-1 := by
  have hs : 2*m ≤ m*m := Nat.mul_le_mul_right m h
  rw [sq]
  omega

theorem cubeZero {R : Type*} [Ring R] (b r : R) (h : b*r*b=0)
    (k : r*b*r=0) (hb : b*b=0) (hr : r*r=0) : (b+r)^3=0 := by
  rw [pow_succ, sq, add_mul b r, mul_add b, mul_add r, hb, hr]
  simp only [zero_add, add_zero, add_mul, mul_add, h, k, mul_assoc b r r,
    mul_assoc r b b, hb, hr, mul_zero]

end Jones.NodalInvariant

#print axioms Jones.NodalInvariant.loop
#print axioms Jones.NodalInvariant.leaf
#print axioms Jones.NodalInvariant.parallel
#print axioms Jones.NodalInvariant.bigon
#print axioms Jones.NodalInvariant.triangle
#print axioms Jones.NodalInvariant.nodalLowerBound
#print axioms Jones.NodalInvariant.endpoint
#print axioms Jones.NodalInvariant.cubeZero
