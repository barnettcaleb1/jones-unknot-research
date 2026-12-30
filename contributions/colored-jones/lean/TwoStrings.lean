import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Max

/-!
# A module of width two, by counting rows

Shift and pad the finite row support so row zero and all rows from n
onwards are empty. Write h for row dimensions and r for the ranks of
the steps out of each row. The cokernel has dimension two. The extra
condition for the shape theorem is that two adjacent singleton rows
have zero step between them. In the application exchange puts both
singletons at Alexander zero and each variable changes that grading.
-/
namespace Jones.TwoStrings
open Finset

structure Rows where
  n : ℕ
  h : ℕ → ℕ
  r : ℕ → ℕ
  first : h 0 = 0
  last : ∀ i, n ≤ i → h i = 0
  src : ∀ i, r i ≤ h i
  tgt : ∀ i, r i ≤ h (i+1)
  cokernel : ∑ i ∈ range n, (h (i+1) - r i) = 2

namespace Rows
variable (R : Rows)

def size : ℕ := ∑ i ∈ range R.n, R.h i

def starts (i : ℕ) := ∑ j ∈ range i, (R.h (j+1) - R.r j)
def ends (i : ℕ) := ∑ j ∈ range i, (R.h j - R.r j)

theorem balance (i : ℕ) : R.starts i = R.ends i + R.h i := by
  induction i with
  | zero => simp [starts, ends, R.first]
  | succ i ih =>
    unfold starts ends at *
    rw [sum_range_succ, sum_range_succ]
    have h := R.src i
    have k := R.tgt i
    omega

theorem kernel : R.ends R.n = 2 := by
  have c : R.starts R.n = 2 := R.cokernel
  rw [R.balance, R.last R.n le_rfl] at c
  exact c

theorem starts_mono : Monotone R.starts := by
  apply monotone_nat_of_le_succ
  intro i
  unfold starts
  rw [sum_range_succ]
  omega

theorem ends_mono : Monotone R.ends := by
  apply monotone_nat_of_le_succ
  intro i
  unfold ends
  rw [sum_range_succ]
  omega

theorem width (i : ℕ) : R.h i ≤ 2 := by
  by_cases hin : i ≤ R.n
  · have c : R.starts R.n = 2 := R.cokernel
    have p := R.starts_mono hin
    rw [R.balance i] at p
    omega
  · rw [R.last i (by omega)]
    omega

/-- A double row has used every start and no end. -/
theorem full {i : ℕ} (hi : R.h i = 2) : R.starts i = 2 ∧ R.ends i = 0 := by
  have hin : i ≤ R.n := by
    by_contra h
    have f := R.last i (by omega)
    omega
  have c : R.starts R.n = 2 := R.cokernel
  have p := R.starts_mono hin
  have b := R.balance i
  omega

theorem injective_before {i j : ℕ} (hi : R.h i = 2) (hj : j < i) :
    R.r j = R.h j := by
  have e := (R.full hi).2
  have p := R.ends_mono (show j+1 ≤ i from hj)
  rw [e] at p
  unfold ends at p
  rw [sum_range_succ] at p
  have s := R.src j
  omega

theorem surjective_from {i j : ℕ} (hi : R.h i = 2) (hj : i ≤ j) :
    R.r j = R.h (j+1) := by
  have t := R.tgt j
  by_cases jn : j < R.n
  · have s := (R.full hi).1
    have p := R.starts_mono hj
    have c : R.starts R.n = 2 := R.cokernel
    have q := R.starts_mono (show j+1 ≤ R.n from jn)
    rw [s] at p
    rw [c] at q
    unfold starts at p q
    rw [sum_range_succ] at q
    omega
  · have h := R.last (j+1) (by omega)
    omega

theorem between {a b i : ℕ} (ha : R.h a = 2) (hb : R.h b = 2)
    (left : a ≤ i) (right : i ≤ b) : R.h i = 2 := by
  have l := R.starts_mono left
  have r := R.ends_mono right
  have s := (R.full ha).1
  have e := (R.full hb).2
  have h := R.balance i
  have w := R.width i
  omega

/-- This hypothesis is separate from the rank hypotheses above. -/
def NoSingleStep : Prop := ∀ i, R.h i = 1 → R.h (i+1) = 1 → R.r i = 0

theorem double_exists (single : R.NoSingleStep) (many : 3 ≤ R.size) :
    ∃ i, R.h i = 2 := by
  by_contra! none
  have zero : ∀ i, R.r i = 0 := by
    intro i
    have s := R.src i
    have t := R.tgt i
    have w := R.width i
    have z := R.width (i+1)
    have x := none i
    have y := none (i+1)
    by_contra r
    exact r (single i (by omega) (by omega))
  have h := R.kernel
  simp only [ends, zero, Nat.sub_zero] at h
  unfold size at many
  omega

/-- The interval [a,b] is all double rows. Each immediate neighbor
has size zero or one, and no more distant row is occupied. -/
structure Run (a b : ℕ) : Prop where
  pos : 0 < a
  order : a ≤ b
  upper : b < R.n
  middle : ∀ i, a ≤ i → i ≤ b → R.h i = 2
  left : R.h (a-1) ≤ 1
  right : R.h (b+1) ≤ 1
  below : ∀ i, i+1 < a → R.h i = 0
  above : ∀ i, b+1 < i → R.h i = 0

theorem shape (single : R.NoSingleStep) (many : 3 ≤ R.size) :
    ∃ a b, R.Run a b := by
  let d := (range R.n).filter fun i => R.h i = 2
  have mem (i : ℕ) : i ∈ d ↔ R.h i = 2 := by
    simp only [d, mem_filter, mem_range]
    exact ⟨And.right, fun h => ⟨by
      by_contra hi
      have e := R.last i (by omega)
      omega, h⟩⟩
  obtain ⟨i, hi⟩ := R.double_exists single many
  have ne : d.Nonempty := ⟨i, (mem i).mpr hi⟩
  let a := d.min' ne
  let b := d.max' ne
  have ha : R.h a = 2 := (mem a).mp (d.min'_mem ne)
  have hb : R.h b = 2 := (mem b).mp (d.max'_mem ne)
  have pos : 0 < a := by
    by_contra h
    rw [show a = 0 by omega, R.first] at ha
    contradiction
  have lt (j : ℕ) (hj : j < a) : R.h j ≤ 1 := by
    have w := R.width j
    by_contra h
    exact (not_le_of_gt hj) (d.min'_le j ((mem j).mpr (by omega)))
  have gt (j : ℕ) (hj : b < j) : R.h j ≤ 1 := by
    have w := R.width j
    by_contra h
    exact (not_le_of_gt hj) (d.le_max' j ((mem j).mpr (by omega)))
  refine ⟨a, b, pos, d.min'_le b (d.max'_mem ne), ?_, fun _ => R.between ha hb,
    lt _ (by omega), gt _ (by omega), ?_, ?_⟩
  · by_contra h
    have e := R.last b (by omega)
    omega
  · intro j hj
    have x := lt j (by omega)
    have y := lt (j+1) hj
    have r := R.injective_before ha (show j < a by omega)
    have t := R.tgt j
    by_contra h
    have s := single j (by omega) (by omega)
    omega
  · rintro (_ | j) hj
    · omega
    have x := gt j (by omega)
    have y := gt (j+1) (by omega)
    have r := R.surjective_from hb (show b ≤ j by omega)
    have t := R.src j
    by_contra h
    have s := single j (by omega) (by omega)
    omega

theorem mass {a b : ℕ} (run : R.Run a b) :
    R.size = R.h (a-1) + 2 * (b+1-a) + R.h (b+1) := by
  have pos := run.pos
  have ab := run.order
  have bn := run.upper
  have left : ∑ j ∈ range a, R.h j = R.h (a-1) := by
    have z : ∑ j ∈ range (a-1), R.h j = 0 := by
      apply sum_eq_zero
      intro j hj
      exact run.below j (by have := mem_range.mp hj; omega)
    calc
      _ = ∑ j ∈ range (a-1+1), R.h j := by rw [show a-1+1 = a by omega]
      _ = R.h (a-1) := by rw [sum_range_succ, z, zero_add]
  have mid : ∑ j ∈ range (b+1-a), R.h (a+j) = 2 * (b+1-a) := by
    calc
      _ = ∑ _j ∈ range (b+1-a), (2 : ℕ) := by
        apply sum_congr rfl
        intro j hj
        have := mem_range.mp hj
        exact run.middle _ (by omega) (by omega)
      _ = 2 * (b+1-a) := by simp [mul_comm]
  have right : ∑ j ∈ range (R.n+1-(b+2)), R.h (b+2+j) = 0 := by
    apply sum_eq_zero
    intro j _
    exact run.above _ (by omega)
  have center : ∑ j ∈ range (b+1), R.h j = R.h (a-1) + 2 * (b+1-a) := by
    have e := sum_range_add R.h a (b+1-a)
    rw [show a+(b+1-a) = b+1 by omega, left, mid] at e
    exact e
  have e := sum_range_add R.h (b+2) (R.n+1-(b+2))
  rw [show b+2+(R.n+1-(b+2)) = R.n+1 by omega, right, add_zero,
    sum_range_succ, R.last R.n le_rfl, add_zero, sum_range_succ, center] at e
  exact e

/-- Odd size at least three forces a single singleton, at one end. -/
theorem odd (single : R.NoSingleStep) {d : ℕ} (hd : 1 ≤ d)
    (total : R.size = 2 * d + 1) :
    ∃ a b, R.Run a b ∧ b+1 = a+d ∧ R.h (a-1) + R.h (b+1) = 1 := by
  obtain ⟨a,b,run⟩ := R.shape single (by omega)
  have s := R.mass run
  have left := run.left
  have right := run.right
  have ab := run.order
  exact ⟨a,b,run,by omega,by omega⟩

/-- The two possible size-four profiles are (2,2) and (1,2,1). -/
theorem four (single : R.NoSingleStep) (total : R.size = 4) :
    ∃ a b, R.Run a b ∧
      ((b = a+1 ∧ R.h (a-1) = 0 ∧ R.h (b+1) = 0) ∨
       (b = a ∧ R.h (a-1) = 1 ∧ R.h (b+1) = 1)) := by
  obtain ⟨a,b,run⟩ := R.shape single (by omega)
  have s := R.mass run
  have left := run.left
  have right := run.right
  have ab := run.order
  exact ⟨a, b, run, by omega⟩

#print axioms balance
#print axioms kernel
#print axioms width
#print axioms full
#print axioms injective_before
#print axioms surjective_from
#print axioms between
#print axioms double_exists
#print axioms shape
#print axioms mass
#print axioms odd
#print axioms four

end Rows
end Jones.TwoStrings
