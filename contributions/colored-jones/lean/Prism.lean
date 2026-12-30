import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Card
import Mathlib.Logic.Equiv.Basic
import Mathlib.LinearAlgebra.Matrix.SchurComplement
import Mathlib.LinearAlgebra.Matrix.Rank

/-!
# Maintaining an induced graph at a rank bound

The parity calculation uses subsets to avoid automorphism factors. The
second calculation forces a bordered matrix entry from its two rank bounds.
The graph of a knot shadow, selection of the exterior bases and the
Reidemeister move rules are treated in the paper.
-/

namespace Jones.Prism
open Finset

variable {W : Type*} [DecidableEq W]

/-- Count subsets, without labeling the vertices of the test graph.
The family of copies is invariant under exchanging the two vertices,
and no copy contains both. Removing the pair preserves parity. -/
theorem erase_pair (F : Finset (Finset W)) (i j : W)
    (swap : ∀ s ∈ F, s.map (Equiv.swap i j).toEmbedding ∈ F)
    (avoid : ∀ s ∈ F, i ∈ s → j ∉ s) :
    F.card % 2 = (F.filter (fun s => i ∉ s ∧ j ∉ s)).card % 2 := by
  let r := fun s : Finset W => s.map (Equiv.swap i j).toEmbedding
  have rr (s : Finset W) : r (r s) = s := by
    ext x
    simp [r, mem_map_equiv]
  have bij : (F.filter (fun s => i ∈ s)).card =
      ((F.filter (fun s => i ∉ s)).filter (fun s => j ∈ s)).card := by
    refine card_bij' (fun s _ => r s) (fun s _ => r s) ?_ ?_
      (fun s _ => rr s) (fun s _ => rr s)
    · intro s hs
      obtain ⟨hf, hi⟩ := mem_filter.mp hs
      have hj := avoid s hf hi
      exact mem_filter.mpr ⟨mem_filter.mpr ⟨swap s hf, by simpa [r, mem_map_equiv]⟩,
        by simpa [r, mem_map_equiv]⟩
    · intro s hs
      obtain ⟨h, hj⟩ := mem_filter.mp hs
      exact mem_filter.mpr ⟨swap s (mem_filter.mp h).1, by simpa [r, mem_map_equiv]⟩
  have h := card_filter_add_card_filter_not (s := F) (fun s => i ∈ s)
  have k := card_filter_add_card_filter_not (s := F.filter (fun s => i ∉ s))
    (fun s => j ∈ s)
  rw [← bij, filter_filter] at k
  omega

open Matrix

variable {ι K : Type*} [Fintype ι] [DecidableEq ι] [Field K]

/-- Two square extensions of the same invertible cross block at unchanged
rank have the same last entry. The application takes disjoint rows and
columns so that diagonal data are unnecessary. -/
theorem forced_corner (A : Matrix ι ι K) (B : Matrix ι Unit K)
    (C : Matrix Unit ι K) (D E : Matrix Unit Unit K) (h : A.det ≠ 0)
    (r : (fromBlocks A B C D).rank ≤ Fintype.card ι)
    (s : (fromBlocks A B C E).rank ≤ Fintype.card ι) : D = E := by
  let _ : Invertible A := A.invertibleOfIsUnitDet (isUnit_iff_ne_zero.mpr h)
  have zero (U : Matrix Unit Unit K)
      (q : (fromBlocks A B C U).rank ≤ Fintype.card ι) :
      U = C * ⅟A * B := by
    have d : (fromBlocks A B C U).det = 0 := by
      by_contra hn
      have rk := rank_of_isUnit (fromBlocks A B C U) ((isUnit_iff_isUnit_det _).mpr (isUnit_iff_ne_zero.mpr hn))
      rw [rk, Fintype.card_sum, Fintype.card_unit] at q
      omega
    rw [det_fromBlocks₁₁, det_unique (n := Unit), Matrix.sub_apply] at d
    have hh := sub_eq_zero.mp ((mul_eq_zero.mp d).resolve_left h)
    ext i j
    cases i
    cases j
    exact hh
  exact (zero D r).trans (zero E s).symm

end Jones.Prism

#print axioms Jones.Prism.erase_pair
#print axioms Jones.Prism.forced_corner
