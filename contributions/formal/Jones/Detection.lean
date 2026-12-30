import Jones.Reduction
import Jones.TraceColor

/-!
# Detection in the diagram model for two-strand braid closures

The rightmost braid strand is closed by a crossing-free return, giving a long
diagram. The reduction is relative to both ends. A nonconstant coloring with
both end colors zero obstructs any derivation reducing this diagram to a wire.
-/
namespace Jones.TL₂
open Shadow Shadow.Diagram

/-- Close the second strand without losing its internal nonzero color. -/
theorem clasp_paint {F : Type} [CommRing F] [Nontrivial F] (w : List Bool)
    (hz : (total w : F) = 0) : Paint (clasp (row w)) [(0 : F)] [0] True := by
  have hr : Paint (row w) [(0 : F),1] [0,1] True := by
    rw [paint_closed_row_iff]
    simp [hz]
  have wire0 : Paint wire [(0 : F)] [0] False := ⟨0,rfl,rfl,by simp⟩
  have wire1 : Paint wire [(1 : F)] [1] True := ⟨1,rfl,rfl,by simp⟩
  have cup1 : Paint cup ([] : List F) [1,1] True := ⟨1,rfl,rfl,by simp⟩
  have cap1 : Paint cap [(1 : F),1] [] True := ⟨1,rfl,rfl,by simp⟩
  exact ⟨[0,1,1],True,True,
    ⟨[0],[],[0],[1,1],False,True,wire0,cup1,rfl,rfl,by simp⟩,
    ⟨[0,1,1],True,True,
      ⟨[0,1],[1],[0,1],[1],True,True,hr,wire1,rfl,rfl,by simp⟩,
      ⟨[0],[1,1],[0],[],False,True,wire0,cap1,rfl,rfl,by simp⟩,by simp⟩,by simp⟩

theorem clasp_reduction_iff (w : List Bool) :
    Shadow.Equiv (clasp (row w)) wire ↔ (total w).natAbs = 1 := by
  refine ⟨fun red => ?_, clasp_row_unknot w⟩
  by_contra hn
  let n := (total w).natAbs
  have : Nontrivial (ZMod n) := ZMod.nontrivial_iff.mpr hn
  have hz : (total w : ZMod n) = 0 :=
    (ZMod.intCast_zmod_eq_zero_iff_dvd _ _).mpr (Int.natAbs_dvd.mpr (dvd_refl _))
  have hw := (red.paint [(0 : ZMod n)] [0] True).mp (clasp_paint w hz)
  simp [Paint] at hw

variable {R : Type*} [CommRing R] [CharZero R] (A : Rˣ)

/-- Even this single specialization suffices in the two-strand model. -/
theorem detection (hδ : delta A = 0) (w : List Bool) :
    (∃ k : ℤ, tr (rowValue A w) = (↑(A ^ k) : R) ∨
      tr (rowValue A w) = - (↑(A ^ k) : R)) ↔
      Shadow.Equiv (clasp (row w)) wire :=
  (row_trace_monomial_iff A hδ w).trans (clasp_reduction_iff w).symm

#print axioms clasp_paint
#print axioms clasp_reduction_iff
#print axioms detection
end Jones.TL₂
