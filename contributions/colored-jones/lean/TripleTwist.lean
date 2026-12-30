import Mathlib.GroupTheory.Commutator.Basic
import Mathlib.Tactic.Group
import Mathlib.Tactic.Ring
import Mathlib.Algebra.Group.Commute.Basic

/-! For generators of odd order, killing the full twists on triples
identifies the four generators of the five-strand braid group. -/
namespace Jones.TripleTwist
variable {G : Type*} [Group G]

def Braid (x y : G) : Prop := x*y*x = y*x*y

def OddPower (x : G) : Prop := ∃ n : ℕ, x^(2*n+1) = 1

theorem square (x y : G) (h : Braid x y) (t : (x*y)^3 = 1) :
    y*x^2*y = (x^2)⁻¹ := by
  have w : x*(y*x^2*y)*x = 1 := by
    calc
      _ = x*y*x*(x*y*x) := by simp only [pow_two, mul_assoc]
      _ = x*y*x*(y*x*y) := congrArg (x*y*x * ·) h
      _ = (x*y)^3 := by simp only [pow_succ, pow_zero, one_mul, mul_assoc]
      _ = 1 := t
  calc
    _ = x⁻¹ * (x*(y*x^2*y)*x) * x⁻¹ := by group
    _ = (x^2)⁻¹ := by rw [w]; group

theorem central (x y u : G) (h : Braid x y)
    (fix : Commute x u) (flip : y*u*y⁻¹ = u⁻¹) : u = u⁻¹ := by
  have f : x * u * x⁻¹ = u := by rw [fix.eq]; group
  have g : x * u⁻¹ * x⁻¹ = u⁻¹ := by rw [fix.inv_right.eq]; group
  have v : y * u⁻¹ * y⁻¹ = u := by
    calc
      _ = (y*u*y⁻¹)⁻¹ := by group
      _ = u := by rw [flip,inv_inv]
  unfold Braid at h
  calc
    u = y * (x * (y*u*y⁻¹) * x⁻¹) * y⁻¹ := by rw [flip,g,v]
    _ = y*x*y * u * (y*x*y)⁻¹ := by group
    _ = x*y*x * u * (x*y*x)⁻¹ := by rw [← h]
    _ = x * (y * (x*u*x⁻¹) * y⁻¹) * x⁻¹ := by group
    _ = u⁻¹ := by rw [f,flip,g]

theorem distant (x y z : G) (h : Braid x y) (j : Braid z y)
    (c : Commute x z) (t : (x*y)^3 = 1) (s : (z*y)^3 = 1)
    (ox : OddPower x) (oz : OddPower z) : x = z := by
  let u := x^2 * (z^2)⁻¹
  have f : y * u * y⁻¹ = u⁻¹ := by
    calc
      _ = (y*x^2*y) * (y*z^2*y)⁻¹ := by unfold u; group
      _ = (x^2)⁻¹ * z^2 := by rw [square x y h t, square z y j s, inv_inv]
      _ = z^2 * (x^2)⁻¹ := (c.pow_pow 2 2).inv_left.eq
      _ = u⁻¹ := by unfold u; group
  have hu : u = u⁻¹ := central x y u h
    (((Commute.refl x).pow_right 2).mul_right (c.pow_right 2).inv_right) f
  let d := x*z⁻¹
  have eq : d^2 = u := by
    unfold d u
    rw [c.inv_right.mul_pow, inv_pow]
  have one : d^4 = 1 := by
    calc
      _ = d^2 * d^2 := by group
      _ = u * u := by rw [eq]
      _ = u * u⁻¹ := congrArg (u * ·) hu
      _ = 1 := mul_inv_cancel _
  obtain ⟨a,ha⟩ := ox
  obtain ⟨b,hb⟩ := oz
  let m := (2*a+1)*(2*b+1)
  have odd : d^m = 1 := by
    unfold d m
    rw [c.inv_right.mul_pow, inv_pow, pow_mul, ha, one_pow, Nat.mul_comm,
        pow_mul, hb, one_pow, inv_one, one_mul]
  have id : d = 1 := by
    have e : m*m = 4*((2*a*b+a+b)*(2*a*b+a+b+1))+1 := by unfold m; ring
    have w : d^(m*m) = 1 := by rw [pow_mul, odd, one_pow]
    rw [e, pow_succ, pow_mul, one, one_pow, one_mul] at w
    exact w
  exact mul_inv_eq_one.mp id

theorem collapse (x y z w : G)
    (h : Braid x y) (j : Braid y z) (k : Braid z w)
    (cxz : Commute x z) (cxw : Commute x w) (cyw : Commute y w)
    (t : (x*y)^3 = 1) (s : (z*y)^3 = 1)
    (p : (y*z)^3 = 1) (r : (w*z)^3 = 1)
    (ox : OddPower x) (oy : OddPower y) (oz : OddPower z) (ow : OddPower w) :
    x = y ∧ y = z ∧ z = w := by
  have a := distant x y z h (Eq.symm j) cxz t s ox oz
  have b := distant y z w j (Eq.symm k) cyw p r oy ow
  rw [← b] at cxw
  have c : x = y := by
    have u : x*y*x = x*y*y := by
      rw [show x*y*x = y*x*y from h, ← cxw.eq]
    exact mul_left_cancel u
  exact ⟨c, c.symm.trans a, a.symm.trans (c.trans b)⟩

section
open scoped commutatorElement
open Subgroup

/-- A perfect piece of the finite image can be prescribed while the
source moves arbitrarily far down a commutator filtration. -/
theorem retain {B : Type*} [Group B] (ρ : B →* G)
    (P : Subgroup G) (F : ℕ → Subgroup B)
    (perfect : P ≤ ⁅P,P⁆)
    (first : P ≤ (F 0).map ρ)
    (step : ∀ i, ⁅F i,F i⁆ ≤ F (i+1)) (i : ℕ) :
    P ≤ (F i).map ρ := by
  induction i with
  | zero => exact first
  | succ i ih =>
    exact perfect.trans ((commutator_le_map_commutator ih ih).trans
      (map_mono (step i)))

/-- Lifting a word from a quotient in which the four braid generators
coincide. The input mod the normal image is the adjusted block exchange. -/
theorem exchange (x y z w : G)
    (h : Braid x y) (j : Braid y z) (k : Braid z w)
    (cxz : Commute x z) (cxw : Commute x w) (cyw : Commute y w)
    (t : (x*y)^3 = 1) (s : (z*y)^3 = 1)
    (p : (y*z)^3 = 1) (r : (w*z)^3 = 1)
    (ox : OddPower x) (oy : OddPower y) (oz : OddPower z) (ow : OddPower w) :
    (y*x*z*y)*(x^4)⁻¹ = 1 := by
  obtain ⟨a,b,c⟩ := collapse x y z w h j k cxz cxw cyw t s p r ox oy oz ow
  rw [← b, ← a]
  group

end

#print axioms retain
#print axioms exchange
#print axioms square
#print axioms central
#print axioms distant
#print axioms collapse
end Jones.TripleTwist
