import Mathlib.Algebra.Group.Hom.Basic
import Mathlib.Algebra.Ring.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Card
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Abel
import Mathlib.Data.Finset.Image
import Mathlib.Data.Finset.Range
import Mathlib.Tactic.Linarith

/-!
Finite parts of the two-parameter test. The module identifications,
the degree distributions and the passage from diagrams are external.
-/
namespace Jones.PlaneDefect

section Operators
variable {A : Type} [AddCommGroup A]

/-- A two-step lift of a class killed by both coordinates. -/
theorem koszul (d H V : A →+ A)
    (h : ∀ x, d (H x) = H (d x)) (v : ∀ x, d (V x) = V (d x))
    (comm : ∀ x, H (V x) = V (H x)) (x y z : A)
    (p : d y = H x) (q : d z = V x) :
    d (V y - H z) = 0 := by
  rw [map_sub, v, h, p, q, comm, sub_self]

theorem adjust (d H V : A →+ A)
    (y z c r s : A) (rc : d r = 0) (sc : d s = 0)
    (obs : V y - H z = d c + V r - H s) :
    d (y-r) = d y ∧ d (z-s) = d z ∧ V (y-r) - H (z-s) = d c := by
  simp only [map_sub, rc, sc, sub_zero, true_and]
  calc
    _ = (V y - H z) - V r + H s := by abel
    _ = _ := by rw [obs]; abel

theorem shear (T I : A →+ A) (H V : A → A)
    (law : ∀ x, T (H x) = H (T x) + V (T x))
    (inv : ∀ x, T (I x) = x)
    (ann : ∀ x, H x = 0) (x : A) : V x = 0 := by
  have e := law (I x)
  rw [inv, ann, ann, map_zero, zero_add] at e
  exact e.symm

/-- For exponent two the shear can be used at a single point. -/
theorem shear_two (T I H V : A →+ A)
    (law : ∀ x, T (H x) = H (T x) + V (T x))
    (inv : ∀ x, T (I x) = x)
    (ann : ∀ x, H (H x) = 0)
    (comm : ∀ x, H (V x) = V (H x))
    (two : ∀ x : A, x+x = 0) (x : A) : V (V x) = 0 := by
  have e := law (H (I x))
  rw [ann, map_zero, law, inv, map_add, map_add, ann, zero_add, comm,
    ← add_assoc, two, zero_add] at e
  exact e.symm

theorem missing_middle (W b B : A →+ A) (sq : ∀ x, W (W x) = b (B x))
    (x : A) (through : W x = 0) (comp : b (B x) ≠ 0) : False := by
  apply comp
  rw [← sq, through, map_zero]

end Operators

/-- A nonzero h-string visits different transverse grades. -/
theorem string_bound (S : Finset ℤ) (x : ℤ) (n : ℕ)
    (hit : ∀ j : ℕ, j < n → x+j ∈ S) : n ≤ S.card := by
  let f : ℕ → ℤ := fun j => x+j
  have inj : Function.Injective f := by
    intro i j h
    simp [f] at h
    exact h
  have sub : (Finset.range n).image f ⊆ S := by
    intro i hi
    obtain ⟨j,hj,rfl⟩ := Finset.mem_image.mp hi
    exact hit j (Finset.mem_range.mp hj)
  simpa only [Finset.card_image_of_injective _ inj, Finset.card_range]
    using Finset.card_le_card sub

/-- Coefficientwise recovery from multiplication by (1-z)(1-z³). -/
theorem hilbert (f : ℤ → ℤ) (floor : ℤ) (first : ∀ j, j < floor → f j = 0)
    (rec : ∀ j, f j - f (j-1) - f (j-3) + f (j-4) = 0) (i : ℤ) : f i = 0 := by
  suffices ∀ n : ℕ, ∀ j : ℤ, j < floor+n → f j = 0 from
    this (i-floor+1).toNat i (by omega)
  intro n
  induction n with
  | zero => intro j hj; exact first j (by omega)
  | succ n ih =>
    intro j hj
    have a := ih (j-1) (by omega)
    have b := ih (j-3) (by omega)
    have c := ih (j-4) (by omega)
    have := rec j
    omega

theorem area (r s p q holes : ℕ) (a : r ≤ p*p) (b : r=s+holes) (c : s ≤ q*q)
    (quota : p+q ≤ 2) (nonzero : 0 < s) : p=1 ∧ q=1 ∧ holes=0 ∧ r=1 ∧ s=1 := by
  have a1 : p ≠ 0 := by intro h; subst p; simp at a; omega
  have a2 : q ≠ 0 := by intro h; subst q; simp at c; omega
  have hp : p=1 := by omega
  have hq : q=1 := by omega
  subst p; subst q; simp at *; omega

theorem small (l p q : ℕ) (axis : l=p+q)
    (pos : p > 0) (bd : l ≤ 2) : (p=1 ∧ q=1) ∨ (q=0 ∧ (p=1 ∨ p=2)) := by
  omega

/-- The rows of the folded resolution for the square of the maximal ideal. -/
def row (d δ a : ℤ) : Prop :=
  (δ=d ∧ a=0) ∨ ((δ= -2 ∨ δ=d-1) ∧ (a= -2 ∨ a= -4 ∨ a= -5 ∨ a= -6 ∨ a= -7))

def paired (d δ a : ℤ) : Prop :=
  (∃ b : ℤ, b<a ∧ row d (δ+1) b) ∨ (∃ b : ℤ, a<b ∧ row d (δ-1) b)

theorem terminal (d : ℤ) (even : d%2=0)
    (survive : ∀ δ a, row d δ a → ¬ paired d δ a → δ%2=0)
    (unique : ∀ δ a η b, row d δ a → row d η b →
       ¬ paired d δ a → ¬ paired d η b → a=b) : False := by
  have top : row d d 0 := Or.inl ⟨rfl,rfl⟩
  have lo : ∀ δ, δ= -2 ∨ δ=d-1 → row d δ (-7) := by
    unfold row; intro δ o; omega
  by_cases hn : d ≤ -2
  · have h := survive (d-1) (-7) (lo _ (Or.inr rfl)) (by
      rintro (⟨b,p,q⟩ | ⟨b,p,q⟩) <;> unfold row at q <;> omega)
    omega
  · have h := unique d 0 (-2) (-7) top (lo _ (Or.inl rfl))
      (by rintro (⟨b,p,q⟩ | ⟨b,p,q⟩) <;> unfold row at q <;> omega)
      (by rintro (⟨b,p,q⟩ | ⟨b,p,q⟩) <;> unfold row at q <;> omega)
    omega

theorem bounds (l p hp hm : ℤ) (pos : 3 ≤ hp) (neg : 3 ≤ hm)
    (sum : l = hp+hm) (diff : p = hp-hm) :
    6 ≤ l ∧ 6+p ≤ l ∧ 6-p ≤ l := by
  omega

end Jones.PlaneDefect

#print axioms Jones.PlaneDefect.koszul
#print axioms Jones.PlaneDefect.adjust
#print axioms Jones.PlaneDefect.shear
#print axioms Jones.PlaneDefect.shear_two
#print axioms Jones.PlaneDefect.missing_middle
#print axioms Jones.PlaneDefect.string_bound
#print axioms Jones.PlaneDefect.hilbert
#print axioms Jones.PlaneDefect.area
#print axioms Jones.PlaneDefect.small
#print axioms Jones.PlaneDefect.terminal
#print axioms Jones.PlaneDefect.bounds
