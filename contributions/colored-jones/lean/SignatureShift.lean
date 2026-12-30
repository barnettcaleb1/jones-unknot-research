import Mathlib.GroupTheory.Index
import Mathlib.Tactic.Ring

/-!
# Simultaneous lifting of integer coefficients at a fixed group value

The group value may be a prescribed deck transformation. Exactness at
earlier coordinates is a subgroup condition. A new integer coordinate
is additive only on that subgroup. Congruences of this coordinate are
tested in finite quotients of the original group.
-/

namespace Jones.SignatureShift

/-- A coset of a subgroup of the integers is closed for congruences. -/
theorem integerStep (P : ℤ → Prop)
    (affine : ∀ a b c k, P a → P b → P c → P (c - k * (a - b)))
    (approach : ∀ n : ℤ, n ≠ 0 → ∃ a, P a ∧ n ∣ a) : P 0 := by
  obtain ⟨a, ha, _⟩ := approach 1 one_ne_zero
  by_cases hz : a = 0
  · exact hz ▸ ha
  obtain ⟨b, hb, hb'⟩ := approach ((a.natAbs:ℤ) + 1) (by omega)
  have hne : a - b ≠ 0 := by
    intro h
    have hba : b = a := by omega
    rw [hba] at hb'
    rcases lt_or_gt_of_ne hz with hneg | hpos
    · have := Int.le_of_dvd (show 0 < -a by omega) (show (a.natAbs:ℤ) + 1 ∣ -a by
        obtain ⟨k,hk⟩ := hb'
        exact ⟨-k, by rw [mul_neg, ← hk]⟩)
      omega
    · have := Int.le_of_dvd hpos hb'
      omega
  obtain ⟨c, hc, k, hk⟩ := approach (a - b) hne
  have h := affine a b c k ha hb hc
  rwa [hk, mul_comm k, sub_self] at h

variable {G D : Type*} [Group G] [Group D]

/-- Arithmetic of the central step. The modular hypothesis follows
from the finite-index theorem applied after adjoining each nonzero
power of the central generator. -/
theorem exactPower (H : Subgroup D) (z : D) (r : ℤ)
    (h : ∀ n : ℤ, n ≠ 0 → ∃ k : ℤ, z ^ (r + n*k) ∈ H) : z ^ r ∈ H := by
  have h0 : z ^ (r + (0:ℤ)) ∈ H := by
    apply integerStep (fun a => z ^ (r + a) ∈ H)
    · intro a b c k ha hb hc
      have he : r + (c - k * (a - b)) = (r + c) - ((r+a) - (r+b))*k := by ring
      rw [he, zpow_sub, zpow_mul, zpow_sub]
      exact H.mul_mem hc (H.inv_mem (H.zpow_mem (H.mul_mem ha (H.inv_mem hb)) k))
    · intro n hn
      obtain ⟨k,hk⟩ := h n hn
      exact ⟨n*k, hk, dvd_mul_right _ _⟩
  simpa using h0

def Reaches (f : G →* D) (d : D) (H : Subgroup G) : Prop :=
  ∀ C : Subgroup G, C.FiniteIndex → ∃ x ∈ H, x ∈ C ∧ f x = d

/-- One step in the integral coefficient list. -/
theorem refine {f : G →* D} {d : D} {H L : Subgroup G}
    (start : Reaches f d H) (p : G → ℤ)
    (add : ∀ x ∈ H, ∀ y ∈ H, p (x*y) = p x + p y)
    (zero : ∀ x, x ∈ L ↔ x ∈ H ∧ p x = 0)
    (finite : ∀ n : ℤ, n ≠ 0 → ∃ F : Subgroup G, F.FiniteIndex ∧
      ∀ x ∈ H, x ∈ F → n ∣ p x) : Reaches f d L := by
  intro C hC
  let u : H →* Multiplicative ℤ :=
    { toFun := fun x => Multiplicative.ofAdd (p x.val)
      map_one' := by
        have h := add 1 H.one_mem 1 H.one_mem
        rw [one_mul] at h
        exact congrArg Multiplicative.ofAdd (show p 1 = 0 by omega)
      map_mul' := fun x y => congrArg Multiplicative.ofAdd (add _ x.property _ y.property) }
  have get : ∃ x : H, x.val ∈ C ∧ f x.val = d ∧ (u x).toAdd = 0 := by
    apply integerStep (fun a => ∃ x : H, x.val ∈ C ∧ f x.val = d ∧ (u x).toAdd = a)
    · rintro a b c k ⟨x,hx,hfx,rfl⟩ ⟨y,hy,hfy,rfl⟩ ⟨w,hw,hfw,rfl⟩
      refine ⟨w / (x / y)^k, ?_, ?_, ?_⟩
      · exact C.div_mem hw (C.zpow_mem (C.div_mem hx hy) k)
      · simp [hfw, hfx, hfy]
      · simp [map_div, map_zpow, sub_eq_add_neg]
    · intro n hn
      obtain ⟨F,hF,hp⟩ := finite n hn
      obtain ⟨x,hx,⟨xc,xf⟩,fx⟩ := start (C ⊓ F) (by infer_instance)
      exact ⟨p x, ⟨⟨x,hx⟩,xc,fx,rfl⟩,hp x hx xf⟩
  obtain ⟨x,xc,fx,z⟩ := get
  exact ⟨x.val, (zero x.val).mpr ⟨x.property,z⟩, xc, fx⟩

/-- The target is unchanged when all coordinates are set to zero. -/
theorem simultaneous (f : G →* D) (z : D) (r : ℤ)
    (H : ℕ → Subgroup G) (p : ℕ → G → ℤ)
    (deck : ∀ C : Subgroup G, C.FiniteIndex → ∀ n : ℤ, n ≠ 0 →
      ∃ k : ℤ, z ^ (r + n*k) ∈ ((H 0 ⊓ C).map f))
    (add : ∀ i, ∀ x ∈ H i, ∀ y ∈ H i, p i (x*y) = p i x + p i y)
    (zero : ∀ i x, x ∈ H (i+1) ↔ x ∈ H i ∧ p i x = 0)
    (finite : ∀ i, ∀ n : ℤ, n ≠ 0 → ∃ F : Subgroup G, F.FiniteIndex ∧
      ∀ x ∈ H i, x ∈ F → n ∣ p i x)
    (N : ℕ) : Reaches f (z ^ r) (H N) := by
  induction N with
  | zero =>
    intro C hC
    obtain ⟨x,⟨hx,xc⟩,fx⟩ := exactPower _ z r (deck C hC)
    exact ⟨x,hx,xc,fx⟩
  | succ i ih => exact refine ih (p i) (add i) (zero i) (finite i)

end Jones.SignatureShift

#print axioms Jones.SignatureShift.integerStep
#print axioms Jones.SignatureShift.exactPower
#print axioms Jones.SignatureShift.refine
#print axioms Jones.SignatureShift.simultaneous
