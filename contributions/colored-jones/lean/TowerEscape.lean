import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Prod

/-!
# A one-copy obstruction to the three-letter tower

Use (h,a), where a is half the quantum degree. Input from Ballinger's
E(−1) sequence: starting with reduced rational Khovanov slots, each
cancellation pairs two slots in the indicated degrees and the limit for
a knot has one slot. Only these matching and survivor conditions are
used. No spectral sequence or identification with knot homology is
constructed here.
-/

namespace Jones.TowerEscape

open Finset

/-- Later arrows, after taking reduced Khovanov homology. -/
def Arrow (p q : ℤ × ℤ) : Prop :=
  ∃ r : ℤ, 1 ≤ r ∧ q.1 - p.1 = 2*r+1 ∧ q.2 - p.2 = 3*r

variable {ι : Type*}

/-- Repeated slots at the same bidegree still have distinct indices.
Nonfixed orbits give pairs in either orientation. Fixed points survive. -/
def Matching (deg : ι → ℤ × ℤ) (mate : ι → ι) : Prop :=
  Function.Involutive mate ∧ ∀ i, mate i ≠ i →
    Arrow (deg i) (deg (mate i)) ∨ Arrow (deg (mate i)) (deg i)

def survivors [Fintype ι] [DecidableEq ι] (mate : ι → ι) : ℕ :=
  (univ.filter fun i => mate i = i).card

/-- A set meeting every allowed edge can pay for at most its own size
in cancelling pairs. -/
theorem cover_bound [Fintype ι] [DecidableEq ι] {deg : ι → ℤ × ℤ} {mate : ι → ι}
    (pairs : Matching deg mate) (C : Finset ι)
    (cover : ∀ i k, Arrow (deg i) (deg k) → i ∈ C ∨ k ∈ C) :
    Fintype.card ι ≤ survivors mate + 2*C.card := by
  let S := univ.filter fun i => mate i = i
  have sub : univ ⊆ S ∪ (C ∪ C.image mate) := by
    intro i hi
    by_cases h : mate i = i
    · exact mem_union.mpr (.inl (mem_filter.mpr ⟨hi, h⟩))
    have touches : i ∈ C ∨ mate i ∈ C := by
      rcases pairs.2 i h with p | p
      · exact cover i (mate i) p
      · exact (cover (mate i) i p).symm
    apply mem_union.mpr
    right
    apply mem_union.mpr
    exact touches.imp_right fun hm => mem_image.mpr ⟨mate i, hm, pairs.1 i⟩
  have n := card_le_card sub
  rw [card_univ] at n
  have u := card_union_le S (C ∪ C.image mate)
  have v := card_union_le C (C.image mate)
  have hi : (C.image mate).card ≤ C.card := card_image_le
  change _ ≤ S.card + _
  omega

/-- Presence of A, B, Z respectively in an exterior monomial. -/
abbrev Word := Bool × Bool × Bool

/-- The separate free line is none, including when its degree coincides
with the empty word. -/
abbrev Slot := Option Word

def degree (j s : ℤ) (shift free : ℤ × ℤ) : Slot → ℤ × ℤ
  | none => free
  | some (a,b,z) =>
      (shift.1 + (if a then 1 else 0) + (if b then 2*s+1 else 0) + (if z then 1 else 0),
       shift.2 + (if a then j else 0) + (if b then 2*s else 0))

variable {j s : ℤ} {shift free : ℤ × ℤ}

private theorem bands (hj : 1 ≤ j) (hs : j < s) (u : Word) :
    let g := degree j s shift free (some u)
    (shift.1 ≤ g.1 ∧ g.1 ≤ shift.1+2 ∨
      shift.1+2*s+1 ≤ g.1 ∧ g.1 ≤ shift.1+2*s+3) ∧
    shift.2 ≤ g.2 ∧ g.2 ≤ shift.2+2*s+j ∧
    (g.1 = shift.1+2 → u = (true,false,true)) ∧
    (g.1 = shift.1+2*s+1 → u = (false,true,false)) := by
  rcases u with ⟨a,b,z⟩
  cases b <;> cases a <;> cases z <;> simp [degree] <;> omega

/-- Height forces a jump between the two bands. The quantum bound then
forces the shortest jump, from AZ to B, and hence j=1 and s=2. -/
theorem internal_arrow (hj : 1 ≤ j) (hs : j < s) {u v : Word}
    (edge : Arrow (degree j s shift free (some u)) (degree j s shift free (some v))) :
    u = (true,false,true) ∧ v = (false,true,false) ∧ j = 1 ∧ s = 2 := by
  obtain ⟨r, hr, height, weight⟩ := edge
  obtain ⟨bu, lu, _, hu, _⟩ := bands (shift := shift) (free := free) hj hs u
  obtain ⟨bv, _, uv, _, hv⟩ := bands (shift := shift) (free := free) hj hs v
  have eu := hu (by omega)
  have ev := hv (by omega)
  have step : r = s-1 := by omega
  subst u v
  simp [degree] at weight
  exact ⟨rfl, rfl, by omega, by omega⟩

/-- Even if the free point and the entire exterior block are translated
independently, at most two pairs cancel. Except at (1,2), at most one does. -/
theorem tower_bound (hj : 1 ≤ j) (hs : j < s) {mate : Slot → Slot}
    (pairs : Matching (degree j s shift free) mate) :
    5 ≤ survivors mate ∧ ((j ≠ 1 ∨ s ≠ 2) → 7 ≤ survivors mate) := by
  have size : Fintype.card Slot = 9 := by decide
  constructor
  · let C : Finset Slot := {none, some (true,false,true)}
    have bound := cover_bound pairs C (by
      intro i k edge
      cases i with
      | none => exact .inl (by simp [C])
      | some u =>
        cases k with
        | none => exact .inr (by simp [C])
        | some v => exact .inl (by simp [C, (internal_arrow hj hs edge).1]))
    have hc : C.card = 2 := by decide
    omega
  · intro other
    have bound := cover_bound pairs {none} (by
      intro i k edge
      cases i with
      | none => exact .inl (by simp)
      | some u =>
        cases k with
        | none => exact .inr (by simp)
        | some v =>
          obtain ⟨_, _, hj', hs'⟩ := internal_arrow hj hs edge
          exact False.elim (other.elim (· hj') (· hs')))
    rw [card_singleton] at bound
    omega

/-- The one-survivor condition of a knot contradicts this alphabet. -/
theorem no_tower (hj : 1 ≤ j) (hs : j < s) {mate : Slot → Slot}
    (pairs : Matching (degree j s shift free) mate)
    (one : survivors mate = 1) : False := by
  have := (tower_bound hj hs pairs).1
  omega

end Jones.TowerEscape

#print axioms Jones.TowerEscape.cover_bound
#print axioms Jones.TowerEscape.internal_arrow
#print axioms Jones.TowerEscape.tower_bound
#print axioms Jones.TowerEscape.no_tower
