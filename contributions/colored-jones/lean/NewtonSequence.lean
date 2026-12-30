import ExceptionalRows
import NewtonLocal
import Mathlib.Algebra.Module.Equiv.Basic
import Mathlib.Algebra.Module.Pi

/-!
# The half twist on actual sequence operators

Use a two-sided lattice and annihilation on the positive tail. Every
finite row uses a bounded shift. The arbitrary negative-index extension
therefore disappears from the test. The separate triangular inversion
on the paper side still has to remove finite errors first.
-/
namespace Jones.NewtonSequence
open Jones.NewtonLocal Jones.ExceptionalRows

variable {F S : Type*} [Field F] [CommRing S]

abbrev Op (F : Type*) [Field F] := Module.End F (ℤ → F)

def scalar (a : F) : Op F := a • (1 : Op F)

def coord (C : F → S → Prop) (D : Op F) (y : S) : Prop :=
  ∃ b, D = scalar b ∧ C b y

def kills (g : ℤ → F) (D : Op F) : Prop := ∃ N : ℤ, ∀ i ≥ N, D g i = 0

def generators (a : F) (x : ℤ → F) : Point (Op F) where
  k := {
    toFun := fun g i => (x i + (x i)⁻¹) * g i
    map_add' := by intros; funext; simp [mul_add]
    map_smul' := by intros; funext; simp [mul_left_comm] }
  u := {
    toFun := fun g i => Bminus a (x i) (g (i-1)) (g i) (g (i+1))
    map_add' := by intros; funext; simp only [Pi.add_apply, Bminus]; ring
    map_smul' := by intros; funext; simp [Bminus]; ring }
  v := {
    toFun := fun g i => Bzero a (x i) (g (i-1)) (g i) (g (i+1))
    map_add' := by intros; funext; simp only [Pi.add_apply, Bzero]; ring
    map_smul' := by intros; funext; simp [Bzero]; ring }

def diag (H : ℤ → F) (hn : ∀ i, H i ≠ 0) : (ℤ → F) ≃ₗ[F] (ℤ → F) where
  toFun g i := H i * g i
  map_add' := by intros; funext; simp [mul_add]
  map_smul' := by intros; funext; simp [mul_left_comm]
  invFun g i := g i / H i
  left_inv := by intro g; funext i; exact mul_div_cancel_left₀ _ (hn i)
  right_inv := by intro g; funext i; exact mul_div_cancel₀ _ (hn i)

def act (H : ℤ → F) (hn : ∀ i, H i ≠ 0) : Op F ≃+* Op F :=
  (diag H hn).symm.conjRingEquiv

variable {a : F} {x H : ℤ → F} (hn : ∀ i, H i ≠ 0)

theorem at_site (D : Op F) (g : ℤ → F) (i : ℤ) :
    act H hn D g i = D (fun n => H n * g n) i / H i := rfl

theorem scalars (c : F) : act H hn (scalar c) = scalar c := by
  ext g i
  rw [at_site]
  change c * (H i * g i) / H i = c * g i
  field_simp [hn i]

theorem kill_transport (g : ℤ → F) (D : Op F) :
    kills (fun i => H i * g i) D ↔ kills g (act H hn D) := by
  unfold kills
  simp only [at_site, div_eq_zero_iff, hn, or_false]

theorem on_k :
    act H hn (generators a x).k = (generators a x).k := by
  ext g i
  rw [at_site]
  change (x i + (x i)⁻¹) * (H i * g i) / H i = (x i + (x i)⁻¹) * g i
  field_simp [hn i]


variable (hx : ∀ i, Regular a (x i))
    (hm : ∀ i, H (i-1) / H i = -a * (x i)⁻¹)
    (hp : ∀ i, H (i+1) / H i = -a * x i)

include hn hx hm hp
theorem on_pair :
    act H hn (generators a x).u = -(scalar a * (generators a x).v) ∧
    act H hn (generators a x).v =
      scalar a * (1 + (generators a x).u - (generators a x).k * (generators a x).v) := by
  constructor
  · ext g i
    have b := (halfTwist (hx i) (g (i-1)) (g i) (g (i+1)) (hn i) (hm i) (hp i)).1
    rw [neg_mul] at b
    exact b
  · ext g i
    exact (halfTwist (hx i) (g (i-1)) (g i) (g (i+1)) (hn i) (hm i) (hp i)).2

/-- Test at every order using the same word algebra on the same lattice.
C is a relation pairing the allowed scalar coefficients with their reductions. -/
theorem half_twist_invariance (C : F → S → Prop) (ha : C a 1) (hb : C a⁻¹ 1)
    (g : ℤ → F) (r : ℕ) :
    depth (coord C) (generators a x) (kills g) r ↔
    depth (coord C) (generators a x) (kills (fun i => H i * g i)) r := by
  obtain ⟨hu, hv⟩ := on_pair hn hx hm hp
  have hd : Data (coord C) (generators a x) (act H hn) (scalar a) (scalar a⁻¹) := by
    refine ⟨?_, ⟨_, rfl, ha⟩, ⟨_, rfl, hb⟩, ?_, on_k hn, hu⟩
    · intro D y
      constructor
      · rintro ⟨b, he, hy⟩
        exact ⟨b, (act H hn).injective (he.trans (scalars hn b).symm), hy⟩
      · rintro ⟨b, rfl, hy⟩
        exact ⟨b, scalars hn b, hy⟩
    · ext z i
      change a⁻¹ * (a * z i) = z i
      exact inv_mul_cancel_left₀ (hx 0).ha _
  exact twist_depth hd hv (kill_transport hn g) r

#print axioms kill_transport
#print axioms on_pair
#print axioms half_twist_invariance
omit hn hx hm hp
def lattice (a : F) (i : ℤ) := a ^ (2*i+1)
def multiplier (a : F) (i : ℤ) := (-1 : F) ^ i * a ^ (i*(i+1))

theorem multiplier_ne (ha : a ≠ 0) (i : ℤ) : multiplier a i ≠ 0 :=
  mul_ne_zero (zpow_ne_zero _ (neg_ne_zero.mpr one_ne_zero)) (zpow_ne_zero _ ha)

theorem ratios (ha : a ≠ 0) (i : ℤ) :
    multiplier a (i-1) / multiplier a i = -a * (lattice a i)⁻¹ ∧
    multiplier a (i+1) / multiplier a i = -a * lattice a i := by
  unfold multiplier lattice
  rw [mul_div_mul_comm, mul_div_mul_comm ((-1 : F)^(i+1))]
  simp only [← zpow_sub₀ (neg_ne_zero.mpr (one_ne_zero : (1:F) ≠ 0)), ← zpow_sub₀ ha]
  rw [show i - 1 - i = -1 by ring, show i + 1 - i = 1 by ring,
      show (i-1)*(i-1+1)-i*(i+1) = 1 + -(2*i+1) by ring,
      show (i+1)*(i+1+1)-i*(i+1) = 1 + (2*i+1) by ring,
      zpow_add₀ ha, zpow_add₀ ha 1 (2*i+1)]
  rw [zpow_neg, zpow_neg]
  simp

theorem lattice_twist (C : F → S → Prop) (ha : C a 1) (hb : C a⁻¹ 1)
    (ok : ∀ i, Regular a (lattice a i)) (g : ℤ → F) (r : ℕ) :
    depth (coord C) (generators a (lattice a)) (kills g) r ↔
    depth (coord C) (generators a (lattice a)) (kills (fun i => multiplier a i * g i)) r :=
  half_twist_invariance (multiplier_ne (ok 0).ha) ok (fun i => (ratios (ok 0).ha i).1)
    (fun i => (ratios (ok 0).ha i).2) C ha hb g r

#print axioms lattice_twist
variable (f : F ≃+* F)

local instance : RingHomInvPair f.toRingHom f.symm.toRingHom :=
  ⟨by ext; simp, by ext; simp⟩

def reflectSeq : (ℤ → F) ≃ₛₗ[f.toRingHom] (ℤ → F) where
  toFun g i := f (g i)
  invFun g i := f.symm (g i)
  left_inv _ := by funext; simp
  right_inv _ := by funext; simp
  map_add' := by intros; funext; simp
  map_smul' := by intros; funext; simp

def reflectOp : Op F ≃+* Op F := (reflectSeq f).conjRingEquiv

theorem reflect_at (D : Op F) (g : ℤ → F) (i : ℤ) :
    reflectOp f D g i = f (D (fun n => f.symm (g n)) i) := rfl

theorem reflect_scale (b : F) : reflectOp f (scalar b) = scalar (f b) := by
  ext g i
  rw [reflect_at]
  change f (b * f.symm (g i)) = f b * g i
  simp

/-- Reflect coefficients at fixed indices. Only the lattice and a are inverted. -/
theorem mirror_invariance (C : F → S → Prop) (ha : C a 1) (hb : C a⁻¹ 1)
    (hc : ∀ c y, C (f c) y ↔ C c y) (fa : f a = a⁻¹)
    (ok : ∀ i, Regular a (lattice a i)) (g : ℤ → F) (r : ℕ) :
    depth (coord C) (generators a (lattice a)) (kills g) r ↔
    depth (coord C) (generators a (lattice a)) (kills (fun i => f.symm (g i))) r := by
  let d := generators a (lattice a)
  have fx (i : ℤ) : f (lattice a i) = (lattice a i)⁻¹ := by
    unfold lattice
    rw [map_zpow₀, fa, inv_zpow]
  have hk : reflectOp f d.k = d.k := by
    ext z i
    change f ((lattice a i + (lattice a i)⁻¹) * f.symm (z i)) =
      (lattice a i + (lattice a i)⁻¹) * z i
    simp [fx, add_comm]
  have hu : reflectOp f d.u = -(scalar a⁻¹ * d.v) := by
    ext z i
    rw [reflect_at]
    have b := (NewtonLocal.mirror (ok i) (z (i-1)) (z i) (z (i+1))).1
    simp only [Bminus, forward, neg_mul, inv_inv] at b
    change f (Bminus a (lattice a i) _ _ _) = -(a⁻¹ * Bzero a (lattice a i) _ _ _)
    simp only [Bminus, forward, map_add, map_mul, map_sub, map_div₀, map_inv₀, map_one,
      map_neg, f.apply_symm_apply, fa, fx, inv_inv]
    exact b
  have hv : reflectOp f d.v = -(scalar a⁻¹ * d.u) := by
    ext z i
    rw [reflect_at]
    have b := (NewtonLocal.mirror (ok i) (z (i-1)) (z i) (z (i+1))).2
    simp only [Bzero, forward, neg_mul, inv_inv] at b
    change f (Bzero a (lattice a i) _ _ _) = -(a⁻¹ * Bminus a (lattice a i) _ _ _)
    simp only [Bzero, forward, map_add, map_mul, map_sub, map_div₀, map_inv₀, map_one,
      map_neg, f.apply_symm_apply, fa, fx, inv_inv]
    exact b
  have hd : Data (coord C) d (reflectOp f) (scalar a⁻¹) (scalar a) := by
    refine ⟨?_, ⟨_, rfl, hb⟩, ⟨_, rfl, ha⟩, ?_, hk, hu⟩
    · intro D y
      constructor
      · rintro ⟨b, he, hy⟩
        refine ⟨f.symm b, (reflectOp f).injective ?_, (hc _ _).mp ?_⟩
        · rw [he, reflect_scale, RingEquiv.apply_symm_apply]
        · simpa
      · rintro ⟨b, rfl, hy⟩
        exact ⟨_, reflect_scale f b, (hc _ _).mpr hy⟩
    · ext z i
      change a * (a⁻¹ * z i) = z i
      exact mul_inv_cancel_left₀ (ok 0).ha _
  apply mirror_depth hd hv
  intro D
  unfold kills
  simp only [reflect_at, map_eq_zero_iff f f.injective]

#print axioms mirror_invariance
end Jones.NewtonSequence
