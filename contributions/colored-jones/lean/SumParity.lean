import BarPairing
import ParitySlopes
import Mathlib.Tactic.Tauto

/-!
# Concentration after a two-factor sum

The inputs are the numerical tensor law and the translation from
vanishing of a parity to vanishing of all its Smith bars.
-/
namespace Jones.SumParity
open Jones.BarPairing Jones.ParitySlopes Finset

variable {ι : Type*} [Fintype ι]

structure Valid (a : Tails ι) (i : ι) : Prop where
  pos : 0 < a.e i + a.o i
  e : ∀ j, 0 ≤ a.e j
  o : ∀ j, 0 ≤ a.o j
  he : a.e i = 0 → ∀ j, a.e j = 0
  ho : a.o i = 0 → ∀ j, a.o j = 0

variable {a b : Tails ι} {i : ι} (ha : Valid a i) (hb : Valid b i)

include ha hb in
theorem same_nonneg : 0 ≤ a.same b :=
  sum_nonneg fun j _ => add_nonneg (mul_nonneg (ha.e j) (hb.e j))
    (mul_nonneg (ha.o j) (hb.o j))

include ha hb in
theorem same_zero :
    a.same b = 0 ↔ (a.o i = 0 ∧ b.e i = 0) ∨ (a.e i = 0 ∧ b.o i = 0) := by
  constructor
  · intro z
    have small : a.e i * b.e i + a.o i * b.o i ≤ a.same b :=
      single_le_sum (s := univ)
        (f := fun j => a.e j * b.e j + a.o j * b.o j)
        (fun j _ => add_nonneg (mul_nonneg (ha.e j) (hb.e j))
          (mul_nonneg (ha.o j) (hb.o j))) (mem_univ i)
    have he := mul_nonneg (ha.e i) (hb.e i)
    have ho := mul_nonneg (ha.o i) (hb.o i)
    have xe := mul_eq_zero.mp (show a.e i * b.e i = 0 by omega)
    have xo := mul_eq_zero.mp (show a.o i * b.o i = 0 by omega)
    have := ha.pos
    have := hb.pos
    omega
  · rintro (⟨x,y⟩|⟨x,y⟩)
    · simp [Tails.same, ha.ho x, hb.he y]
    · simp [Tails.same, ha.he x, hb.ho y]

omit [Fintype ι] in
include hb in
theorem rev : Valid b.mirror i :=
  ⟨by simpa [Tails.mirror, add_comm] using hb.pos, hb.o, hb.e, hb.ho, hb.he⟩

include ha hb in
theorem opposite_zero :
    a.opp b = 0 ↔ (a.o i = 0 ∧ b.o i = 0) ∨ (a.e i = 0 ∧ b.e i = 0) :=
  same_zero ha (rev hb)

omit [Fintype ι] in
include ha hb in
theorem both_targets :
    0 < (a.tensor b).e i ∧ 0 < (a.tensor b).o i := by
  have hn := mul_pos ha.pos hb.pos
  have := ha.e i
  have := hb.e i
  have := ha.o i
  have := hb.o i
  simp only [Tails.tensor,Tails.m]
  omega

include ha hb in
theorem positive_test {J : Type*} [Fintype J] (l : J → ℤ)
    (p q E O : ℤ) (hq : 0 < q) (ho : 0 ≤ O)
    (even : E = 0 ↔ a.same b = 0)
    (odd : O = 0 ↔ a.opp b = 0 ∧ a.o i = 0 ∧ b.o i = 0) :
    (q*E = 0 ∨ q*O + excess l p q = 0) ↔
    (a.o i = 0 ∧ b.e i = 0) ∨ (a.e i = 0 ∧ b.o i = 0) ∨
    (a.o i = 0 ∧ b.o i = 0 ∧ ∀ j, q*l j ≤ p) := by
  rw [concentrated l p q E O hq ho, even, odd, same_zero ha hb, opposite_zero ha hb]
  tauto

#print axioms same_nonneg
#print axioms same_zero
#print axioms rev
#print axioms opposite_zero
#print axioms both_targets
#print axioms positive_test
end Jones.SumParity
