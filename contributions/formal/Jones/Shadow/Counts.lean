import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sum
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Tactic.NormNum

/-! The geometric inputs are the determinant test and the mixed-triple test.
The comparison itself counts subsets by size, without listing resolutions. -/
namespace Shadow

abbrev TwistChoice := Bool × Bool × Finset (Fin 41)
abbrev Triple := Bool × Bool × Bool
abbrev RivalChoice := Triple × Triple × Finset (Fin 37)
def sign (b : Bool) : ℤ := if b then 1 else -1
def mixed (x : Triple) : Prop := ¬ (x.1 = x.2.1 ∧ x.2.1 = x.2.2)
def det (x : TwistChoice) : ℤ :=
  1 + (sign x.1 + sign x.2.1) * (2 * (x.2.2.card : ℤ) - 41)

theorem twist_card : Nat.card TwistChoice = 2^43 := by
  unfold TwistChoice
  rw [Nat.card_eq_fintype_card, Fintype.card_prod, Fintype.card_prod,
    Fintype.card_bool, Fintype.card_finset, Fintype.card_fin]
  decide

theorem rival_card : Nat.card RivalChoice = 2^43 := by
  unfold RivalChoice Triple
  rw [Nat.card_eq_fintype_card, Fintype.card_prod, Fintype.card_prod,
    Fintype.card_prod, Fintype.card_prod, Fintype.card_bool,
    Fintype.card_finset, Fintype.card_fin]
  decide

/-- The two constant triples are the diagonal copy of Bool. -/
theorem mixed_card : Nat.card {x : Triple // mixed x} = 6 := by
  let c : Triple → Prop := fun x => x.1 = x.2.1 ∧ x.2.1 = x.2.2
  let e : Bool ≃ {x // c x} :=
    { toFun := fun b => ⟨(b,b,b), rfl, rfl⟩
      invFun := fun x => x.val.1
      left_inv := fun _ => rfl
      right_inv := by
        rintro ⟨⟨a,b,d⟩,h⟩
        change a = b ∧ b = d at h
        obtain ⟨rfl, rfl⟩ := h
        rfl }
  change Nat.card {x // ¬ c x} = 6
  classical
  rw [Nat.card_eq_fintype_card, Fintype.card_subtype_compl c, ← Fintype.card_congr e]
  unfold Triple
  rw [Fintype.card_prod, Fintype.card_prod, Fintype.card_bool]

private abbrev Layer (k : ℕ) := {s : Finset (Fin 41) // s.card = k}

private theorem layer_card (k : ℕ) : Nat.card (Layer k) = Nat.choose 41 k := by
  unfold Layer
  rw [Nat.card_eq_fintype_card, Fintype.card_subtype, Finset.univ_filter_card_eq,
    Finset.card_powersetCard, Finset.card_univ, Fintype.card_fin]

/-- Opposite signs allow any subset. Equal signs force one middle layer. -/
private abbrev Code := (Bool × Finset (Fin 41)) ⊕ (Layer 20 ⊕ Layer 21)

private def readCode : Code → TwistChoice
  | .inl (a,s) => (a,!a,s)
  | .inr (.inl s) => (true,true,s.val)
  | .inr (.inr s) => (false,false,s.val)

private theorem encode (x : TwistChoice) (hx : (det x).natAbs = 1) :
    ∃ c, readCode c = x := by
  have h := Int.natAbs_eq (det x)
  rw [hx] at h
  obtain ⟨a,b,s⟩ := x
  cases a <;> cases b <;> norm_num [det, sign] at h
  · exact ⟨.inr (.inr ⟨s, by omega⟩), rfl⟩
  · exact ⟨.inl (false,s), rfl⟩
  · exact ⟨.inl (true,s), rfl⟩
  · exact ⟨.inr (.inl ⟨s, by omega⟩), rfl⟩

private theorem choose_middle : Nat.choose 41 20 = 269128937220 := by
  rw [Nat.choose_eq_factorial_div_factorial (by decide : 20 ≤ 41)]
  decide

private theorem code_card : Nat.card Code = 4936304385544 := by
  unfold Code
  rw [Nat.card_sum, Nat.card_prod, Nat.card_sum, layer_card, layer_card]
  have h : Nat.choose 41 21 = Nat.choose 41 20 := Nat.choose_symm (by decide : 20 ≤ 41)
  rw [h, choose_middle]
  simp only [Nat.card_eq_fintype_card, Fintype.card_bool, Fintype.card_finset, Fintype.card_fin]
  decide

theorem twist_upper (u : TwistChoice → Prop)
    (hu : ∀ x, u x → (det x).natAbs = 1) :
    Nat.card {x // u x} ≤ 4936304385544 := by
  let f : {x // u x} → Code := fun x => (encode x.val (hu x.val x.property)).choose
  have h : ∀ x, readCode (f x) = x.val := fun x =>
    (encode x.val (hu x.val x.property)).choose_spec
  rw [← code_card]
  apply Nat.card_le_card_of_injective f
  intro x y he
  exact Subtype.ext ((h x).symm.trans ((congrArg readCode he).trans (h y)))

theorem rival_lower (v : RivalChoice → Prop)
    (hv : ∀ x, mixed x.1 → mixed x.2.1 → v x) :
    4947802324992 ≤ Nat.card {x // v x} := by
  let M := {x : Triple // mixed x}
  let f : M × M × Finset (Fin 37) → {x // v x} := fun x =>
    ⟨(x.1.val,x.2.1.val,x.2.2), hv _ x.1.property x.2.1.property⟩
  have hi : Function.Injective f := by
    intro x y h
    have h' := congrArg Subtype.val h
    exact Prod.ext (Subtype.ext (congrArg Prod.fst h'))
      (Prod.ext (Subtype.ext (congrArg (fun z => z.2.1) h'))
        (congrArg (fun z => z.2.2) h'))
  have hm : Nat.card (M × M × Finset (Fin 37)) = 4947802324992 := by
    unfold M
    rw [Nat.card_prod, Nat.card_prod, mixed_card, Nat.card_eq_fintype_card,
      Fintype.card_finset, Fintype.card_fin]
    decide
  rw [← hm]
  exact Nat.card_le_card_of_injective f hi

theorem compare (u : TwistChoice → Prop) (v : RivalChoice → Prop)
    (hu : ∀ x, u x → (det x).natAbs = 1)
    (hv : ∀ x, mixed x.1 → mixed x.2.1 → v x) :
    Nat.card {x // u x} < Nat.card {x // v x} :=
  lt_of_le_of_lt (twist_upper u hu)
    (lt_of_lt_of_le (by decide : 4936304385544 < 4947802324992) (rival_lower v hv))

end Shadow

#print axioms Shadow.twist_card
#print axioms Shadow.rival_card
#print axioms Shadow.mixed_card
#print axioms Shadow.twist_upper
#print axioms Shadow.rival_lower
#print axioms Shadow.compare
