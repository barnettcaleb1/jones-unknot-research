import HeightMoment
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
# Mixed contributions in the two tensor formulas

Count bars by target parity with one pair of counts at each positive
threshold. The inputs are Smith presentations over one variable and
the signed moment identities.
-/
namespace Jones.BarPairing
open Finset HeightMoment

theorem pair_height (i j : ℤ) :
    weight (i+j) + weight (i+j-1) =
      even i * even j + odd i * odd j := by
  unfold weight even odd
  split_ifs <;> norm_num <;> omega

theorem pair_degree (g h n d l sign : ℤ) :
    sign * (g+h-l) - sign * (g+h+n-d-l) = sign * (d-n) := by
  ring

variable {ι : Type*} [Fintype ι]

structure Tails (ι : Type*) where
  e : ι → ℤ
  o : ι → ℤ

namespace Tails
variable (a b : Tails ι)
def m (i : ι) := a.e i + a.o i
def diff (i : ι) := a.e i - a.o i
def total := ∑ i, a.m i
def norm := ∑ i, a.diff i ^ 2
def same := ∑ i, (a.e i * b.e i + a.o i * b.o i)
def opp := ∑ i, (a.e i * b.o i + a.o i * b.e i)
def tensor : Tails ι := ⟨fun i => a.e i + b.e i + a.m i * b.m i,
                          fun i => a.o i + b.o i + a.m i * b.m i⟩
def mirror : Tails ι := ⟨a.o, a.e⟩

theorem mirror_same : a.same b.mirror = a.opp b := rfl

omit [Fintype ι] in
theorem signed (i : ι) :
    (a.tensor b).diff i = a.diff i + b.diff i := by
  simp only [diff, tensor]
  ring

omit [Fintype ι] in
theorem count (i : ι) :
    1 + 2 * (a.tensor b).m i = (1 + 2 * a.m i) * (1 + 2 * b.m i) := by
  simp only [m, tensor]
  ring

theorem length_mixed :
    (a.tensor b).total = a.total + b.total + 2*(a.same b+a.opp b) := by
  unfold total same opp
  rw [← sum_add_distrib, ← sum_add_distrib, mul_sum, ← sum_add_distrib]
  apply sum_congr rfl
  intro i _
  simp only [m, tensor]
  ring

theorem signed_mixed :
    ∑ i, a.diff i*b.diff i = a.same b - a.opp b := by
  unfold same opp
  rw [← sum_sub_distrib]
  exact sum_congr rfl fun i _ => by unfold diff; ring

theorem norm_mixed :
    (a.tensor b).norm = a.norm + b.norm + 2*(a.same b-a.opp b) := by
  rw [← signed_mixed]
  unfold norm
  rw [← sum_add_distrib, mul_sum, ← sum_add_distrib]
  exact sum_congr rfl fun i _ => by rw [signed]; ring

def corrected (x : ℤ) := 4*x - a.total - a.norm

theorem additive (x y : ℤ) :
    (a.tensor b).corrected (x+y+a.same b) =
      a.corrected x + b.corrected y := by
  unfold corrected
  rw [length_mixed, norm_mixed]
  ring

/-- x,y are n times the changes of the two supports. -/
theorem split_moment (n v w x y deltaM : ℤ) (pos : 0 < n)
    (mixed : deltaM = -v*w - n*∑ i, a.diff i*b.diff i)
    (sum : 2*(x+y) = (a.tensor b).total - a.total - b.total)
    (identity : 2*deltaM + (v+w)*(v+w+1) - v*(v+1) - w*(w+1) =
      -2*n*(x-y)) :
    x = a.same b ∧ y = a.opp b := by
  rw [signed_mixed] at mixed
  rw [length_mixed] at sum
  have eq : x-y = a.same b-a.opp b := by
    apply mul_left_cancel₀ (ne_of_gt pos)
    linarith only [mixed, identity]
  constructor <;> linarith only [eq,sum]

#print axioms mirror_same
#print axioms signed
#print axioms count
#print axioms length_mixed
#print axioms signed_mixed
#print axioms norm_mixed
#print axioms additive
#print axioms split_moment
end Tails
#print axioms pair_height
#print axioms pair_degree
end Jones.BarPairing
