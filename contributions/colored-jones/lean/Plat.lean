import Mathlib.Tactic.Ring
import Mathlib.Algebra.Order.Ring.Int
import Mathlib.Algebra.Order.Ring.Abs
import Mathlib.Algebra.Ring.Parity

/-!
# The integral commutator calculation

Rows are (a,b) and (c,d). The index starts at one. The passage from
the braid to this matrix recurrence, and from the lower left entry to
the knot invariant, are separate mathematical inputs.
-/
namespace Jones.Plat

@[ext] structure Block where
  a : ℤ
  b : ℤ
  c : ℤ
  d : ℤ

def mult (x y : Block) : Block :=
  ⟨x.a * y.a + x.b * y.c, x.a * y.b + x.b * y.d,
   x.c * y.a + x.d * y.c, x.c * y.b + x.d * y.d⟩

instance : Mul Block := ⟨mult⟩

theorem mul_eq (x y : Block) : x * y = mult x y := rfl

def det (g : Block) := g.a * g.d - g.b * g.c

def adj (g : Block) : Block := ⟨g.d, -g.b, -g.c, g.a⟩

def identity : Block := ⟨1, 0, 0, 1⟩
def A : Block := ⟨1, 0, -2, 1⟩
def B : Block := ⟨1, 2, 0, 1⟩

theorem det_A : det A = 1 := by decide

theorem det_B : det B = 1 := by decide

theorem adj_inverse (g : Block) (h : det g = 1) :
    g * adj g = identity ∧ adj g * g = identity := by
  change g.a * g.d - g.b * g.c = 1 at h
  constructor <;> apply Block.ext <;> simp only [mul_eq, mult, adj, identity, ← h] <;> ring

theorem det_mul (x y : Block) : det (x * y) = det x * det y := by
  simp only [det, mul_eq, mult]
  ring

theorem det_adj (x : Block) : det (adj x) = det x := by
  simp only [det, adj]
  ring

def step (g : Block) : Block := B * g * adj B * adj g

def Bpow (l : ℤ) : Block := ⟨1, 2*l, 0, 1⟩

def G (l : ℤ) : ℕ → Block
  | 0 => identity
  | 1 => A * Bpow l * adj A
  | n + 2 => step (G l (n + 1))

theorem initial (l : ℤ) : G l 1 = ⟨1+4*l, 2*l, -8*l, 1-4*l⟩ := by
  apply Block.ext <;> simp only [G, mul_eq, mult, A, Bpow, adj] <;> ring

theorem step_det (g : Block) (h : det g = 1) : det (step g) = 1 := by
  simp only [step, det_mul, det_adj, det_B, h, mul_one]

theorem entries (g : Block) (h : det g = 1) :
    (step g).a = 1 + 2 * g.a * g.c + 4 * g.c ^ 2 ∧
    (step g).c = 2 * g.c ^ 2 ∧ (step g).d = 1 - 2 * g.a * g.c := by
  unfold det at h
  rw [← h]
  simp only [step, mul_eq, mult, adj, B]
  exact ⟨by ring, by ring, by ring⟩

theorem lower_left (g : Block) (h : det g = 1) :
    (step g * A).c = 2 * (g.c * (g.c + 2 * g.a) - 1) := by
  obtain ⟨_, hc, hd⟩ := entries g h
  change (step g).c * 1 + (step g).d * (-2) = _
  rw [hc, hd]
  ring

theorem recurrence {l : ℤ} {i : ℕ} (hi : 1 ≤ i) : G l (i + 1) = step (G l i) := by
  cases i with
  | zero => omega
  | succ i => rfl

theorem invariant {l : ℤ} (hl : l ≠ 0) (i : ℕ) (hi : 1 ≤ i) :
    det (G l i) = 1 ∧ (G l i).c ≠ 0 ∧ 8 ∣ (G l i).c ∧ Odd (G l i).a := by
  induction i, hi using Nat.le_induction with
  | base =>
    rw [initial, Int.odd_iff]
    simp only [det]
    refine ⟨by ring, ?_, ?_, ?_⟩ <;> omega
  | succ i hi ih =>
    obtain ⟨hdet, hn, hdiv, _⟩ := ih
    obtain ⟨ha, hc, _⟩ := entries _ hdet
    rw [recurrence hi, hc, ha]
    refine ⟨step_det _ hdet, mul_ne_zero two_ne_zero (pow_ne_zero _ hn), ?_, ?_⟩
    · rw [sq]
      exact dvd_mul_of_dvd_right (dvd_mul_of_dvd_left hdiv _) _
    · refine ⟨(G l i).a * (G l i).c + 2 * (G l i).c ^ 2, ?_⟩
      ring

theorem bound {l : ℤ} (hl : l ≠ 0) (i : ℕ) (hi : 1 ≤ i) : 2 < |(G l (i + 1) * A).c| := by
  obtain ⟨hdet, hn, hdiv, odd⟩ := invariant hl i hi
  rw [Int.odd_iff] at odd
  have hf : (G l i).c + 2 * (G l i).a ≠ 0 := by omega
  have hmul := mul_ne_zero hn hf
  have hd := dvd_mul_of_dvd_left hdiv ((G l i).c + 2 * (G l i).a)
  rw [recurrence hi, lower_left _ hdet]
  by_contra! h
  have h' := abs_le.mp h
  omega

#print axioms adj_inverse
#print axioms entries
#print axioms lower_left
#print axioms invariant
#print axioms bound
end Jones.Plat
