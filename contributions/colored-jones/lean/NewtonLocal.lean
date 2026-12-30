import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.LinearCombination

/-!
# The inner Newton operators at one lattice site

The variables `m, z, p` are the backward, current and forward values.
The conjugation uses three neighboring values of the diagonal multiplier
at a positive site. At index zero the reflected boundary convention changes
its backward ratio, so the half twist formula does not apply there.
-/
namespace Jones.NewtonLocal

variable {F : Type*} [Field F]

/-- Regularity of the two coefficients after cancelling the Newton factors. -/
structure Regular (a x : F) : Prop where
  ha : a ≠ 0
  hx : x ≠ 0
  hd : x - x⁻¹ ≠ 0
  hp : 1 + a*x ≠ 0
  hm : 1 + a*x⁻¹ ≠ 0

/-- Coefficient of the forward difference for the operator of index −1. -/
def forward (a x : F) := -a / ((1 + a*x) * (x - x⁻¹))

/-- Inner Newton operator of index −1. -/
def Bminus (a x m z p : F) :=
  forward a x * (p-z) + forward a x⁻¹ * (m-z)

/-- Inner Newton operator of index 0. -/
def Bzero (a x m z p : F) :=
  x * forward a x * (p-z) + x⁻¹ * forward a x⁻¹ * (m-z)

variable {a x : F}

theorem Regular.invert (h : Regular a x) : Regular a⁻¹ x⁻¹ := by
  obtain ⟨ha,hx,hd,hp,hm⟩ := h
  refine ⟨inv_ne_zero ha, inv_ne_zero hx, ?_, ?_, ?_⟩
  · rw [inv_inv, ← neg_sub]
    exact neg_ne_zero.mpr hd
  · rw [show 1 + a⁻¹ * x⁻¹ = (1 + a*x)/(a*x) by field_simp; ring]
    exact div_ne_zero hp (mul_ne_zero ha hx)
  · rw [inv_inv, show 1 + a⁻¹ * x = (1 + a*x⁻¹)/(a*x⁻¹) by field_simp; ring]
    exact div_ne_zero hm (mul_ne_zero ha (inv_ne_zero hx))

/-- Inverting the lattice at fixed index interchanges the two operators. -/
theorem mirror (h : Regular a x) (m z p : F) :
    Bminus a⁻¹ x⁻¹ m z p = -a⁻¹ * Bzero a x m z p ∧
    Bzero a⁻¹ x⁻¹ m z p = -a⁻¹ * Bminus a x m z p := by
  have ha := h.ha
  have hx := h.hx
  have hf : forward a⁻¹ x⁻¹ = -a⁻¹ * x * forward a x := by
    unfold forward
    rw [inv_inv, ← neg_sub, show 1 + a⁻¹ * x⁻¹ = (1+a*x)/(a*x) by field_simp; ring]
    field_simp [h.hp, h.hd]
  have hb : forward a⁻¹ x = -a⁻¹ * x⁻¹ * forward a x⁻¹ := by
    unfold forward
    rw [inv_inv, ← neg_sub x⁻¹ x, show 1 + a⁻¹ * x = (1+a*x⁻¹)/(a*x⁻¹) by field_simp; ring]
    field_simp [h.hm, h.hd]
  unfold Bminus Bzero
  rw [inv_inv, hf, hb]
  constructor <;> field_simp <;> ring

/-- Conjugation by the diagonal half twist, with its two local ratios. -/
theorem halfTwist (h : Regular a x) (m z p : F) {Hm H Hp : F} (hn : H ≠ 0)
    (hm : Hm / H = -a * x⁻¹) (hp : Hp / H = -a * x) :
    Bminus a x (Hm*m) (H*z) (Hp*p) / H = -a * Bzero a x m z p ∧
    Bzero a x (Hm*m) (H*z) (Hp*p) / H =
      a * (z + Bminus a x m z p - (x+x⁻¹)*Bzero a x m z p) := by
  have hx := h.hx
  have hf : (1+a*x) * forward a x = -a / (x-x⁻¹) := by
    unfold forward
    rw [mul_div_assoc', div_mul_eq_div_div, mul_div_cancel_left₀ _ h.hp]
  have hb : (1+a*x⁻¹) * forward a x⁻¹ = a / (x-x⁻¹) := by
    unfold forward
    rw [inv_inv, ← neg_sub x⁻¹ x, mul_div_assoc', div_mul_eq_div_div,
      mul_div_cancel_left₀ _ h.hm, neg_div, div_neg_eq_neg_div]
  have hsum : (1+a*x)*forward a x + (1+a*x⁻¹)*forward a x⁻¹ = 0 := by
    rw [hf, hb, neg_div, neg_add_cancel]
  have hwt : x*((1+a*x)*forward a x) + x⁻¹*((1+a*x⁻¹)*forward a x⁻¹) = -a := by
    rw [hf, hb, mul_div_assoc', mul_div_assoc', ← add_div, div_eq_iff h.hd]
    ring
  rw [(div_eq_iff hn).mp hm, (div_eq_iff hn).mp hp]
  unfold Bminus Bzero
  constructor
  · rw [div_eq_iff hn]
    linear_combination -H*z*hsum
  · rw [div_eq_iff hn]
    linear_combination -H*z*hwt +
      H*a*(forward a x*(p-z)+forward a x⁻¹*(m-z)) * (mul_inv_cancel₀ hx)

#print axioms Regular.invert
#print axioms mirror
#print axioms halfTwist

end Jones.NewtonLocal
