import Mathlib.Algebra.Field.Basic
import Mathlib.Tactic.Ring

/-! Scalar and counting parts of binary nodal transport. -/
namespace Jones.BinarySpectrum

section
variable {R : Type} [CommRing R]

theorem normalizedShift (s x y f : R) (h : y=x+8*f) :
    (s-y)=(s-x)-8*f := by rw [h]; ring

theorem firstCocycle (a b x y : R)
    (h : x+a*y=y+b*x) : (a-1)*y=(b-1)*x := by
  calc
    _ = (x+a*y)-(x+y) := by ring
    _ = _ := by rw [h]; ring

theorem compareFrame {K : Type} [Field K] (u v g h : K)
    (rel : u*h=v*g) (nonzero : v ≠ 0) :
    g=u*(h/v) := by
  rw [← mul_div_assoc, rel, mul_div_cancel_left₀ _ nonzero]
end

/-- Number of errors after subtracting an offset on a low word.
The mismatch m is measured before subtracting that common offset. -/
def cost {K : Type} [Zero K] [DecidableEq K] (l r : ℕ) (m a : K) : ℕ :=
    (if a=0 then 0 else l) + (if a=m then 0 else r)

section
variable {K : Type} [Zero K] [DecidableEq K]

theorem mismatchLower (l r : ℕ) (m a : K) :
    (if m=0 then 0 else min l r) ≤ cost l r m a := by
  unfold cost
  split_ifs <;> first | omega | grind

theorem mismatchOptimal (l r : ℕ) (m : K) :
    ∃ a, cost l r m a = (if m=0 then 0 else min l r) := by
  by_cases e : m=0
  · exact ⟨0, by simp [e,cost]⟩
  by_cases p : l ≤ r
  · exact ⟨m, by simp [cost, e, min_eq_left p]⟩
  · have z : (0:K) ≠ m := Ne.symm e
    exact ⟨0, by simp [cost, z, e, min_eq_right (by omega : r ≤ l)]⟩
end

def mass : List (ℕ × ℕ) → ℕ
  | [] => 0
  | (l,r)::xs => l+r+mass xs

def paired : List (ℕ × ℕ) → ℕ
  | [] => 0
  | (l,r)::xs => min l r + paired xs

theorem massStep (xs : List (ℕ × ℕ)) :
    2 * paired xs ≤ mass xs := by
  induction xs with
  | nil => simp [paired, mass]
  | cons a xs ih =>
    obtain ⟨l,r⟩ := a
    simp only [paired,mass]
    omega

inductive Reductions : ℕ → ℕ → ℕ → Prop
 | base (r : ℕ) : Reductions 0 r r
 | step {j r : ℕ} (xs : List (ℕ × ℕ)) :
    Reductions j (paired xs) r → Reductions (j+1) (mass xs) r

theorem population {j m r : ℕ} (h : Reductions j m r) :
    2^j * r ≤ m := by
  induction h with
  | base => simp
  | step xs _ ih =>
    rw [pow_succ, Nat.mul_comm _ 2, Nat.mul_assoc]
    exact Nat.le_trans (Nat.mul_le_mul_left _ ih) (massStep xs)

theorem emptyBall (dim support rank : ℕ)
    (bound : rank ≤ dim-support) (full : dim ≤ support) : rank=0 := by omega

end Jones.BinarySpectrum

#print axioms Jones.BinarySpectrum.normalizedShift
#print axioms Jones.BinarySpectrum.firstCocycle
#print axioms Jones.BinarySpectrum.compareFrame
#print axioms Jones.BinarySpectrum.mismatchLower
#print axioms Jones.BinarySpectrum.mismatchOptimal
#print axioms Jones.BinarySpectrum.massStep
#print axioms Jones.BinarySpectrum.population
#print axioms Jones.BinarySpectrum.emptyBall
