import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Int.Order.Basic
import Mathlib.Data.Fintype.Basic

/-!
# Two edges from contraction data

A contraction replaces two vertex charges by their sum. The exceptional
case in the energy induction has total absolute charge at least four and
every contraction on a chosen simple cycle leaves absolute charge two.
A triangle is impossible. Two disjoint edges then carry the entire charge.
The connected-polynomial induction and the topological interpretation of
the binary relation are paper arguments.
-/

namespace Jones.CutTransport

def drops (n x y : ℤ) : Prop :=
  n - |x| - |y| + |x+y| = 2

theorem opposed {n x y : ℤ} (large : 4 ≤ n) (h : drops n x y) :
    (x < 0 ∧ 0 < y) ∨ (y < 0 ∧ 0 < x) := by
  unfold drops at h
  simp only [abs_eq_max_neg] at h
  omega

theorem triangle {n x y z : ℤ} (large : 4 ≤ n)
    (h : drops n x y) (k : drops n y z) (l : drops n z x) : False := by
  have a := opposed large h
  have b := opposed large k
  have c := opposed large l
  omega

/-- At two disjoint edges even the total charge off the edges is determined. -/
theorem disjoint {n x y z w rest : ℤ}
    (large : 4 ≤ n) (r : 0 ≤ rest) (parts : n = |x| + |y| + |z| + |w| + rest)
    (h : drops n x y) (k : drops n z w) :
    n = 4 ∧ rest = 0 ∧ |x| = 1 ∧ y = -x ∧ |z| = 1 ∧ w = -z := by
  unfold drops at h k
  simp only [abs_eq_max_neg] at *
  omega

variable {V : Type*} [Fintype V] [DecidableEq V]

def mass (a : V → ℤ) := ∑ i, |a i|

/-- The conclusion is a signed incidence formula at every vertex. -/
theorem two_edges (a : V → ℤ) (i j k l : V)
    (ij : i ≠ j) (ik : i ≠ k) (il : i ≠ l)
    (jk : j ≠ k) (jl : j ≠ l) (kl : k ≠ l)
    (large : 4 ≤ mass a) (h : drops (mass a) (a i) (a j))
    (g : drops (mass a) (a k) (a l)) :
    ∃ x y : ℤ, |x| = 1 ∧ |y| = 1 ∧ ∀ v,
      a v = (if v = i then x else 0) - (if v = j then x else 0) +
        (if v = k then y else 0) - (if v = l then y else 0) := by
  let T : Finset V := {i, j, k, l}
  let R := Finset.univ \ T
  have sub : T ⊆ Finset.univ := Finset.subset_univ _
  have decomp : mass a = |a i| + |a j| + |a k| + |a l| + ∑ v ∈ R, |a v| := by
    have eq := Finset.sum_sdiff sub (f := fun v => |a v|)
    change (∑ v ∈ R, |a v|) + (∑ v ∈ T, |a v|) = mass a at eq
    have four : (∑ v ∈ T, |a v|) = |a i| + (|a j| + (|a k| + |a l|)) := by
      simp [T, Finset.sum_insert, ij, ik, il, jk, jl, kl]
    rw [four] at eq
    omega
  obtain ⟨_, er, u, v, s, t⟩ :=
    disjoint large (Finset.sum_nonneg (fun _ _ => abs_nonneg _)) decomp h g
  refine ⟨a i, a k, u, s, fun b => ?_⟩
  by_cases mem : b ∈ T
  · simp [T] at mem
    rcases mem with rfl | rfl | rfl | rfl <;>
      simp_all [Ne.symm]
  · have mr : b ∈ R := Finset.mem_sdiff.mpr ⟨Finset.mem_univ _, mem⟩
    have bound : |a b| ≤ ∑ v ∈ R, |a v| :=
      Finset.single_le_sum (f := fun v => |a v|) (fun _ _ => abs_nonneg _) mr
    rw [er] at bound
    have zero := abs_nonpos_iff.mp bound
    simp [T] at mem
    simp [mem, zero]

#print axioms opposed
#print axioms triangle
#print axioms disjoint
#print axioms two_edges

end Jones.CutTransport
