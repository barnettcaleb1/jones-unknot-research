import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.EquivFin

/-!
# Independent matchings with lower bounds on their gains

Each vertex is a nonempty row. Each edge has its own matching,
independent of the other edges. The labels can be chosen freely.
-/
namespace Jones.RowPotential
open Finset
variable {R E : Type*} (size : R → ℕ) (s t : E → R) (rank : E → ℕ) (gain : E → ℤ)

def Realizable : Prop :=
  ∃ a : (r : R) → Fin (size r) → ℤ,
    ∀ e, ∃ (i : Fin (rank e) ↪ Fin (size (s e))) (j : Fin (rank e) ↪ Fin (size (t e))),
      ∀ k, a (s e) (i k) + gain e ≤ a (t e) (j k)

def Potential : Prop :=
  ∃ h : R → ℤ, ∀ e, rank e = size (t e) → h (s e) + gain e ≤ h (t e)

private theorem onto {n m : ℕ} (same : n = m) (j : Fin n ↪ Fin m) :
    Function.Surjective j := by
  subst m
  exact Finite.surjective_of_injective j.injective

theorem necessary (pos : ∀ r, 0 < size r)
    (real : Realizable size s t rank gain) : Potential size s t rank gain := by
  obtain ⟨a, matchings⟩ := real
  have pick : ∀ r, ∃ i, ∀ j, a r i ≤ a r j := by
    intro r
    obtain ⟨i, _, hi⟩ := exists_min_image univ (a r)
      ⟨⟨0, pos r⟩, mem_univ _⟩
    exact ⟨i, fun j => hi j (mem_univ j)⟩
  choose i hi using pick
  refine ⟨fun r => a r (i r), fun e full => ?_⟩
  obtain ⟨x,y,step⟩ := matchings e
  obtain ⟨k, hk⟩ := onto full y (i (t e))
  dsimp only
  rw [← hk]
  exact le_trans (Int.add_le_add_right (hi (s e) (x k)) _) (step k)

theorem sufficient [Fintype E] (out : ∀ e, rank e ≤ size (s e))
    (inc : ∀ e, rank e ≤ size (t e))
    (pot : Potential size s t rank gain) : Realizable size s t rank gain := by
  obtain ⟨h, hh⟩ := pot
  obtain ⟨M, pos, large⟩ : ∃ M : ℤ, 0 ≤ M ∧
      ∀ e, h (s e) + gain e - h (t e) ≤ M := by
    by_cases some : (univ : Finset E).Nonempty
    · obtain ⟨e, _, top⟩ := exists_max_image univ
        (fun e => h (s e) + gain e - h (t e)) some
      exact ⟨max 0 (h (s e) + gain e - h (t e)), le_max_left ..,
        fun i => le_trans (top i (mem_univ i)) (le_max_right ..)⟩
    · exact ⟨0, le_rfl, fun i => (some ⟨i, mem_univ i⟩).elim⟩
  refine ⟨fun r i => h r + M * (i.val : ℤ), fun e => ?_⟩
  let d := size (t e) - rank e
  let x : Fin (rank e) ↪ Fin (size (s e)) :=
    ⟨fun i => ⟨i.val, lt_of_lt_of_le i.isLt (out e)⟩,
      fun _ _ eq => Fin.ext (congrArg (@Fin.val (size (s e))) eq)⟩
  let y : Fin (rank e) ↪ Fin (size (t e)) :=
    ⟨fun i => ⟨i.val + d, by have := inc e; unfold d; omega⟩, by
       intro i j eq
       have eq' : i.val + d = j.val + d := congrArg Fin.val eq
       exact Fin.ext (by omega)⟩
  refine ⟨x,y, fun i => ?_⟩
  change h (s e) + M * (i.val : ℤ) + gain e ≤ h (t e) + M * ((↑(i.val+d) : ℤ))
  rw [Int.natCast_add, Int.mul_add]
  by_cases f : rank e = size (t e)
  · have hz : d = 0 := by unfold d; omega
    rw [hz, Int.natCast_zero, Int.mul_zero]
    have := hh e f
    omega
  · have hd : (1 : ℤ) ≤ d := by have := inc e; unfold d; omega
    have bound := Int.mul_le_mul_of_nonneg_left hd pos
    rw [Int.mul_one] at bound
    have := large e
    omega

theorem criterion [Fintype E] (pos : ∀ r, 0 < size r)
    (out : ∀ e, rank e ≤ size (s e)) (inc : ∀ e, rank e ≤ size (t e)) :
    Realizable size s t rank gain ↔ Potential size s t rank gain :=
  ⟨necessary _ _ _ _ _ pos, sufficient _ _ _ _ _ out inc⟩

#print axioms necessary
#print axioms sufficient
#print axioms criterion

end Jones.RowPotential
