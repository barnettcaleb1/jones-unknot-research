import Jones.Walk
import Jones.Shadow.Assignments

/-! The sample space is all diagrams with the given erasure. -/
namespace Shadow
open Diagram
abbrev Resolution (s : Diagram) := {d : Diagram // erase d = s}
noncomputable def count (U : Diagram → Prop) (s : Diagram) : ℕ :=
  Nat.card {d : Resolution s // U d.val}

theorem counts_eq {X : Type} (f : X → Diagram) (s : Diagram)
    (hf : ∀ x, erase (f x) = s)
    (bij : Function.Bijective (fun x => (⟨f x, hf x⟩ : Resolution s)))
    (U : Diagram → Prop) :
    count U s = Nat.card {x // U (f x)} := by
  let e : X ≃ Resolution s := _root_.Equiv.ofBijective _ bij
  let b : {x // U (f x)} ≃ {d : Resolution s // U d.val} :=
    { toFun := fun x => ⟨e x.val, x.property⟩
      invFun := fun y => ⟨e.symm y.val, by
        change U (e (e.symm y.val)).val
        rw [e.apply_symm_apply]
        exact y.property⟩
      left_inv := fun x => Subtype.ext (e.symm_apply_apply x.val)
      right_inv := fun y => Subtype.ext (e.apply_symm_apply y.val) }
  exact Nat.card_congr b.symm

set_option maxHeartbeats 2000000 in
set_option maxRecDepth 4000 in
theorem rival_minimal : rBase.minimalKnot 43 = true := by decide +kernel

set_option maxHeartbeats 2000000 in
set_option maxRecDepth 4000 in
theorem twist_minimal : tBase.minimalKnot 43 = true := by decide +kernel

def Admissible (U : Diagram → Prop) : Prop :=
  (∀ d, Equiv d wire → U d) ∧ (∀ d, U d → FoxTrivial d)

theorem moves_admissible : Admissible (fun d => Equiv d wire) := by
  refine ⟨fun _ h => h, ?_⟩
  intro d h n hcol
  have hw := (h.paint [(0 : ZMod n)] [0] True).mp hcol
  simp [Paint] at hw

/-- Only two local implications are needed when interpreting the closed drawings. -/
theorem comparison_of_bounds (U : Diagram → Prop)
    (ht : ∀ x, U (twist x) → FoxTrivial (twist x))
    (hr : ∀ x : RivalChoice, mixed x.1 → mixed x.2.1 → U (rival x)) :
    count U tBase < count U rBase := by
  rw [counts_eq twist tBase twist_erase twist_bijective,
    counts_eq rival rBase rival_erase rival_bijective]
  exact compare _ _ (fun x hu => twist_bound x (ht x hu)) hr

theorem comparison (U : Diagram → Prop) (h : Admissible U) :
    count U tBase < count U rBase :=
  comparison_of_bounds U (fun _ => h.2 _)
    (fun x ha hb => h.1 _ (rival_unknot x ha hb))

theorem equal_sizes : Nat.card (Resolution tBase) = 2^43 ∧
    Nat.card (Resolution rBase) = 2^43 := by
  constructor
  · exact (Nat.card_congr (_root_.Equiv.ofBijective _ twist_bijective)).symm.trans twist_card
  · exact (Nat.card_congr (_root_.Equiv.ofBijective _ rival_bijective)).symm.trans rival_card

theorem erase_idempotent (s : Diagram) : erase (erase s) = erase s := by
  induction s <;> simp_all [erase]

def TwistMaxAt43 (U : Diagram → Prop) : Prop :=
  ∀ s : Diagram, erase s = s → s.minimalKnot 43 = true → (signs s).length = 43 →
    Nat.card (Resolution s) = 2^43 → count U s ≤ count U tBase

theorem refutation (U : Diagram → Prop) (h : Admissible U) :
    ¬ TwistMaxAt43 U := by
  intro bound
  exact (comparison U h).not_ge (bound rBase (erase_idempotent _) rival_minimal rBase_length equal_sizes.2)

theorem diagram_counterexample :
    erase tBase = tBase ∧ erase rBase = rBase ∧
    tBase.minimalKnot 43 = true ∧ rBase.minimalKnot 43 = true ∧
    Nat.card (Resolution tBase) = 2^43 ∧ Nat.card (Resolution rBase) = 2^43 ∧
    ¬ TwistMaxAt43 (fun d => Equiv d wire) :=
  ⟨erase_idempotent _, erase_idempotent _, twist_minimal, rival_minimal, equal_sizes.1, equal_sizes.2, refutation _ moves_admissible⟩
end Shadow

#print axioms Shadow.equal_sizes
#print axioms Shadow.comparison_of_bounds
#print axioms Shadow.comparison
#print axioms Shadow.refutation
#print axioms Shadow.diagram_counterexample
