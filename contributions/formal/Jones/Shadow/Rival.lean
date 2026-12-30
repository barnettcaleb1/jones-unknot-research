import Jones.Diagram
import Jones.Shadow.Counts

/-!
The rival has two three-crossing summands. The second sits inside a string
of nested curls. We reduce the inner summand first, so that every successive
curl has an empty interior when its Reidemeister I move is applied.
-/
namespace Shadow

open Diagram

/-- Join the two right ends of a two-strand diagram, leaving a long diagram. -/
def clasp (d : Diagram) : Diagram :=
  seq (par wire cup) (seq (par d wire) (par wire cap))

/-- The three independent crossing choices of the long trefoil shadow. -/
def trefoil (s : Triple) : Diagram :=
  clasp (seq (cross s.1) (seq (cross s.2.1) (cross s.2.2)))

/-- Place the inner diagram on the middle strand, between the visits to the curl. -/
def nest : List Bool → Diagram → Diagram
  | [], d => d
  | x :: xs, d =>
    seq (par wire cup)
      (seq (par (cross x) wire)
        (seq (par wire (par (nest xs d) wire)) (par wire cap)))

/-- Read curl choices in order from the outside to the inside. -/
def rival (x : RivalChoice) : Diagram :=
  seq (trefoil x.1)
    (nest (List.ofFn fun i : Fin 37 => decide (i ∈ x.2.2)) (trefoil x.2.1))

private theorem clasp_congr {d e : Diagram} (h : Equiv d e) :
    Equiv (clasp d) (clasp e) :=
  Equiv.seq (.refl _) (.seq (.par h (.refl _)) (.refl _))

private theorem cancel_pair {b c : Bool} (h : b ≠ c) :
    Equiv (seq (cross b) (cross c)) (par wire wire) := by
  have e : c = (!b) := by cases b <;> cases c <;> first | rfl | exact (h rfl).elim
  rw [e]
  exact Equiv.r2 b

/-- Some adjacent pair cancels. The remaining crossing closes to a single curl. -/
theorem trefoil_unknot (s : Triple) (h : mixed s) :
    Equiv (trefoil s) wire := by
  by_cases e : s.1 = s.2.1
  · have f : s.2.1 ≠ s.2.2 := fun g => h ⟨e, g⟩
    exact Equiv.trans
      (clasp_congr (.trans (.seq (.refl _) (cancel_pair f)) (.trivRight s.1)))
      (.r1clasp s.1)
  · exact Equiv.trans
      (clasp_congr (.trans (.symm (.seq_assoc _ _ _))
        (.trans (.seq (cancel_pair e) (.refl _)) (.trivLeft s.2.2))))
      (.r1clasp s.2.2)

/-- A reduction to the wire extends across any finite nest, independently of signs. -/
theorem nest_unknot (xs : List Bool) {d : Diagram} (h : Equiv d wire) :
    Equiv (nest xs d) wire := by
  induction xs with
  | nil => exact h
  | cons x xs ih =>
    have middle : Equiv (par wire (par (nest xs d) wire)) (par wire (par wire wire)) :=
      .par (.refl _) (.par ih (.refl _))
    have inner : Equiv (seq (par wire (par (nest xs d) wire)) (par wire cap))
        (par wire cap) :=
      .trans (.seq middle (.refl _)) .trivCap
    exact Equiv.trans (.seq (.refl _) (.seq (.refl _) inner)) (.r1clasp x)

/-- Every assignment with two mixed triples admits an explicit diagram reduction. -/
theorem rival_unknot (x : RivalChoice) (h : mixed x.1) (k : mixed x.2.1) :
    Equiv (rival x) wire :=
  .trans (.seq (trefoil_unknot _ h) (nest_unknot _ (trefoil_unknot _ k))) .trivWire

#print axioms trefoil_unknot
#print axioms nest_unknot
#print axioms rival_unknot

end Shadow
