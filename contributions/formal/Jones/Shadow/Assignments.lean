import Jones.Shadow.Rival
import Jones.Shadow.Twist

/-!
Count syntactic resolutions before any equivalence moves. Fixing the unsigned tree
and recording the signs in traversal order loses no information. Each family gives
an injection into that fibre of erasure. Its size then forces surjectivity.
-/
namespace Shadow

open Diagram

/-- Forget the sign of each crossing but retain the full composition tree. -/
def erase : Diagram → Diagram
  | wire => wire
  | cup => cup
  | cap => cap
  | cross _ => cross true
  | seq d e => seq (erase d) (erase e)
  | par d e => par (erase d) (erase e)

/-- Read crossings in the order given by the syntax tree. -/
def signs : Diagram → List Bool
  | wire | cup | cap => []
  | cross b => [b]
  | seq d e | par d e => signs d ++ signs e

def rBase := erase (rival ((false,false,false), (false,false,false), ∅))
def tBase := erase (twist (false,false,∅))

private theorem erase_nest (xs ys : List Bool) (d f : Diagram)
    (h : xs.length = ys.length) (e : erase d = erase f) :
    erase (nest xs d) = erase (nest ys f) := by
  induction xs generalizing ys with
  | nil =>
    cases ys with
    | nil => exact e
    | cons _ _ => simp at h
  | cons b xs ih =>
    cases ys with
    | nil => simp at h
    | cons c ys =>
      have h' := ih ys (Nat.succ.inj h)
      simp only [nest, erase, h']

private theorem erase_row (xs ys : List Bool) (h : xs.length = ys.length) :
    erase (row xs) = erase (row ys) := by
  induction xs generalizing ys with
  | nil =>
    cases ys with
    | nil => rfl
    | cons _ _ => simp at h
  | cons b xs ih =>
    cases ys with
    | nil => simp at h
    | cons c ys =>
      have h' := ih ys (Nat.succ.inj h)
      simp only [row, erase, h']

theorem rival_erase (x : RivalChoice) : erase (rival x) = rBase := by
  unfold rBase rival
  rw [erase, erase]
  exact congrArg₂ seq rfl
    (erase_nest _ _ _ _ (by rw [List.length_ofFn, List.length_ofFn]) rfl)

theorem twist_erase (x : TwistChoice) : erase (twist x) = tBase := by
  have h : erase (row (buttons x.2.2)) = erase (row (buttons (∅ : Finset (Fin 41)))) :=
    erase_row _ _ (by simp only [buttons, List.length_ofFn])
  unfold tBase twist
  simp only [erase, h, row]

private theorem signs_nest (xs : List Bool) (d : Diagram) :
    signs (nest xs d) = xs ++ signs d := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [nest, signs, ih, List.append_nil, List.nil_append, List.cons_append]

private theorem signs_row (xs : List Bool) : signs (row xs) = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp only [row, signs, ih, List.cons_append, List.nil_append]

private def three (s : Triple) := [s.1, s.2.1, s.2.2]

private theorem rival_signs (x : RivalChoice) :
    signs (rival x) = three x.1 ++ (buttons x.2.2 ++ three x.2.1) := by
  have ht (s : Triple) : signs (trefoil s) = three s := rfl
  unfold rival
  rw [signs, signs_nest, ht, ht]
  rfl

private theorem twist_signs (x : TwistChoice) :
    signs (twist x) = buttons x.2.2 ++ [!x.1, !x.2.1] := by
  simp only [twist, signs, signs_row, List.nil_append, List.append_nil]

private theorem length_buttons {n : ℕ} (s : Finset (Fin n)) : (buttons s).length = n :=
  List.length_ofFn

theorem rival_length (x : RivalChoice) : (signs (rival x)).length = 43 := by
  rw [rival_signs, List.length_append, List.length_append, length_buttons]
  rfl

theorem twist_length (x : TwistChoice) : (signs (twist x)).length = 43 := by
  rw [twist_signs, List.length_append, length_buttons]
  rfl

private theorem buttons_injective {n : ℕ} : Function.Injective (@buttons n) := by
  intro s t h
  unfold buttons at h
  have e := List.ofFn_injective h
  exact Finset.ext fun i => by simpa using congrFun e i

private theorem three_injective : Function.Injective three := by
  rintro ⟨a,b,c⟩ ⟨a',b',c'⟩ h
  simpa [three] using h

theorem rival_injective : Function.Injective rival := by
  intro x y h
  have e := congrArg signs h
  rw [rival_signs, rival_signs] at e
  obtain ⟨p,q⟩ := List.append_inj e rfl
  obtain ⟨s,t⟩ := List.append_inj q (by rw [length_buttons, length_buttons])
  exact Prod.ext (three_injective p) (Prod.ext (three_injective t) (buttons_injective s))

theorem twist_injective : Function.Injective twist := by
  intro x y h
  have e := congrArg signs h
  rw [twist_signs, twist_signs] at e
  obtain ⟨s,t⟩ := List.append_inj e (by rw [length_buttons, length_buttons])
  obtain ⟨p,q⟩ := List.cons.inj t
  exact Prod.ext (Bool.not_inj p)
    (Prod.ext (Bool.not_inj (List.cons.inj q).1) (buttons_injective s))

theorem signs_erase_length (d : Diagram) : (signs (erase d)).length = (signs d).length := by
  induction d <;> simp_all only [erase, signs, List.length_append, List.length_cons]

/-- Decode the part of a sign word that belongs to this tree, leaving the rest. -/
private def readSigns : Diagram → List Bool → Diagram × List Bool
  | wire, xs => (wire,xs)
  | cup, xs => (cup,xs)
  | cap, xs => (cap,xs)
  | cross _, [] => (cross false,[])
  | cross _, b :: xs => (cross b,xs)
  | seq d e, xs =>
    let p := readSigns d xs
    let q := readSigns e p.2
    (seq p.1 q.1, q.2)
  | par d e, xs =>
    let p := readSigns d xs
    let q := readSigns e p.2
    (par p.1 q.1, q.2)

private theorem read_signs (d : Diagram) (xs : List Bool) :
    readSigns (erase d) (signs d ++ xs) = (d,xs) := by
  induction d generalizing xs <;>
    simp_all only [erase, signs, List.append_assoc, List.cons_append, List.nil_append, readSigns]

theorem eq_of_erase_and_signs {d f : Diagram}
    (h : erase d = erase f) (e : signs d = signs f) : d = f := by
  have k := read_signs d []
  rw [h, e, read_signs] at k
  exact (Prod.mk.inj k).1.symm

private theorem assignments {X : Type} (f : X → Diagram) (b : Diagram)
    (hc : Nat.card X = 2^43) (hi : Function.Injective f)
    (hf : ∀ x, erase (f x) = b) (hb : (signs b).length = 43) :
    Function.Bijective (fun x => (⟨f x, hf x⟩ : {d : Diagram // erase d = b})) := by
  let Y := {d : Diagram // erase d = b}
  have hl (d : Y) : (signs d.val).length = 43 :=
    (signs_erase_length d.val).symm.trans (by rw [d.property, hb])
  let code : Y → Fin 43 → Bool :=
    fun d i => (signs d.val)[i.val]'(by rw [hl d]; exact i.isLt)
  have hi' : Function.Injective code := by
    intro d e h
    apply Subtype.ext
    apply eq_of_erase_and_signs (d.property.trans e.property.symm)
    refine List.ext_getElem ((hl d).trans (hl e).symm) ?_
    intro i hi₁ _
    exact congrFun h ⟨i, (hl d) ▸ hi₁⟩
  have : Finite Y := Finite.of_injective code hi'
  let g : X → Y := fun x => ⟨f x,hf x⟩
  have hg : Function.Injective g := fun _ _ h => hi (congrArg Subtype.val h)
  apply (Nat.bijective_iff_injective_and_card g).mpr
  refine ⟨hg, le_antisymm (Nat.card_le_card_of_injective g hg) ?_⟩
  have h := Nat.card_le_card_of_injective code hi'
  rw [hc]
  apply le_trans h
  rw [Nat.card_fun, Nat.card_eq_fintype_card, Nat.card_eq_fintype_card,
    Fintype.card_bool, Fintype.card_fin]

theorem rBase_length : (signs rBase).length = 43 := by
  unfold rBase
  rw [signs_erase_length, rival_length]

theorem tBase_length : (signs tBase).length = 43 := by
  unfold tBase
  rw [signs_erase_length, twist_length]

theorem rival_bijective :
    Function.Bijective (fun x => (⟨rival x, rival_erase x⟩ : {d : Diagram // erase d = rBase})) :=
  assignments rival rBase rival_card rival_injective rival_erase rBase_length

theorem twist_bijective :
    Function.Bijective (fun x => (⟨twist x, twist_erase x⟩ : {d : Diagram // erase d = tBase})) :=
  assignments twist tBase twist_card twist_injective twist_erase tBase_length

#print axioms rival_erase
#print axioms twist_erase
#print axioms rival_length
#print axioms twist_length
#print axioms rival_injective
#print axioms twist_injective
#print axioms signs_erase_length
#print axioms eq_of_erase_and_signs
#print axioms rBase_length
#print axioms tBase_length
#print axioms rival_bijective
#print axioms twist_bijective
end Shadow
