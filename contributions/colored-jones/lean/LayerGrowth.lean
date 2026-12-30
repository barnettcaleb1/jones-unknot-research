import BarPairing

/-!
# Lower bounds from the first bar threshold of each factor

A state counts the two target parities and the two accumulated mixed terms.
Monotonicity permits restricting to one target in each factor, or one of
each parity when the input hypotheses supply both.
-/
namespace Jones.LayerGrowth

structure State where
  a : ℤ
  b : ℤ
  x : ℤ
  y : ℤ

def empty : State := ⟨0,0,0,0⟩

def step (s : State) (p q : ℤ) : State :=
  ⟨s.a+p+(s.a+s.b)*(p+q), s.b+q+(s.a+s.b)*(p+q),
   s.x+s.a*p+s.b*q, s.y+s.a*q+s.b*p⟩

def below (s t : State) : Prop := 0 ≤ s.a ∧ 0 ≤ s.b ∧
  s.a ≤ t.a ∧ s.b ≤ t.b ∧ s.x ≤ t.x ∧ s.y ≤ t.y

theorem mono (s t : State) (p q P Q : ℤ) (h : below s t)
    (hp : 0 ≤ p) (hq : 0 ≤ q) (hP : p ≤ P) (hQ : q ≤ Q) :
    below (step s p q) (step t P Q) := by
  rcases h with ⟨a,b,u,v,w,z⟩
  have aa := mul_le_mul u hP hp (a.trans u)
  have ab := mul_le_mul u hQ hq (a.trans u)
  have ba := mul_le_mul v hP hp (b.trans v)
  have bb := mul_le_mul v hQ hq (b.trans v)
  have nn := mul_nonneg (add_nonneg a b) (add_nonneg hp hq)
  simp only [below, step]
  refine ⟨?_,?_,?_,?_,?_,?_⟩ <;> linarith

inductive Chosen : ℕ → ℤ → State → Prop
  | start : Chosen 0 0 empty
  | even {n d s} : Chosen n d s → Chosen (n+1) (d+1) (step s 1 0)
  | odd {n d s} : Chosen n d s → Chosen (n+1) (d-1) (step s 0 1)

def exactCounts (n : ℕ) (d : ℤ) (s : State) : Prop :=
  -(n:ℤ) ≤ d ∧ d ≤ n ∧ 1 + 2*(s.a+s.b) = 3^n ∧ s.a-s.b = d ∧
  8*s.x = 3^n - 1 - 4*(n:ℤ) + 2*d^2 ∧ 8*s.y = 3^n - 1 - 2*d^2

theorem counts {n : ℕ} {d : ℤ} {s : State} (h : Chosen n d s) :
    exactCounts n d s := by
  induction h with
  | start => norm_num [exactCounts, empty]
  | even _ ih | odd _ ih =>
    rcases ih with ⟨l,u,r,b,x,y⟩
    simp only [exactCounts, step, pow_succ, Nat.cast_succ]
    refine ⟨?_,?_,?_,?_,?_,?_⟩ <;> linarith

theorem lower {n : ℕ} {d : ℤ} {s t : State} (h : Chosen n d s)
    (le : below s t) :
    3^n-1-4*(n:ℤ) ≤ 8*t.x ∧ 3^n-1-2*(n:ℤ)^2 ≤ 8*t.y := by
  rcases counts h with ⟨l,u,_,_,x,y⟩
  have pos := mul_nonneg (sub_nonneg.mpr u) (sub_nonneg.mpr l)
  rcases le with ⟨_,_,_,_,v,w⟩
  constructor <;> linarith [sq_nonneg d]

def both : ℕ → State
  | 0 => empty
  | n+1 => step (both n) 1 1

theorem both_counts (n : ℕ) :
    1 + 2*((both n).a+(both n).b) = 5^n ∧
    8*(both n).x = 5^n - 1 - 4*(n:ℤ) ∧ (both n).y = (both n).x := by
  induction n with
  | zero => norm_num [both, empty]
  | succ n ih =>
    rcases ih with ⟨a,b,c⟩
    simp only [both, step, pow_succ, Nat.cast_succ]
    refine ⟨?_,?_,?_⟩ <;> linarith

#print axioms mono
#print axioms counts
#print axioms lower
#print axioms both_counts
end Jones.LayerGrowth
