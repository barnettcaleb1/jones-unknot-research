import Mathlib.Tactic.NoncommRing
import Mathlib.RingTheory.Nilpotent.Basic

/-!
# Straightening a semilinear comparison

The involution on coefficients is modelled by a ring endomorphism σ
with σ² = id. A chosen element h with h+h=1 is automatically central
and fixed by σ. The grading argument that makes the augmentation kernel
nil is an input to the last theorem.
-/

namespace Jones.SwapGauge

variable {A B : Type*} [Ring A] [Ring B]
variable {h : A} {σ : A →+* A} {D F : A}

theorem double_inj (half : h + h = 1) {x y : A} (e : x + x = y + y) : x = y := by
  have c := congrArg (fun a => h * a) e
  change h * (x + x) = h * (y + y) at c
  rwa [mul_add, mul_add, ← add_mul, ← add_mul, half, one_mul, one_mul] at c

theorem central (half : h + h = 1) (x : A) : Commute h x := by
  apply double_inj half
  rw [← add_mul, ← mul_add, half, one_mul, mul_one]

theorem fixed (half : h + h = 1) (σ : A →+* A) : σ h = h := by
  apply double_inj half
  rw [← map_add, half, map_one]

def err (σ : A →+* A) (h F : A) : A := h * (σ F * F - 1)

def step (σ : A →+* A) (h F : A) : A := F * (1 - err σ h F)

theorem norm_eq (half : h + h = 1) (σ : A →+* A) (F : A) :
    σ F * F = 1 + (err σ h F + err σ h F) := by
  unfold err
  rw [← add_mul, half, one_mul, add_sub_cancel]

theorem step_intertwines (half : h + h = 1) (inv : Function.Involutive σ)
    (eqn : σ D * F = F * D) : σ D * step σ h F = step σ h F * D := by
  have e : D * σ F = σ F * σ D := by
    simpa only [map_mul, inv D] using congrArg σ eqn
  have c : Commute D (σ F * F) := by
    show D * (σ F * F) = σ F * F * D
    rw [← mul_assoc, e, mul_assoc, eqn, mul_assoc]
  have b : Commute D (err σ h F) :=
    (central half D).symm.mul_right (c.sub_right (Commute.one_right _))
  rw [step, ← mul_assoc, eqn, mul_assoc, ((Commute.one_right _).sub_right b).eq, mul_assoc]

theorem error_step (half : h + h = 1) (inv : Function.Involutive σ) (F : A) :
    err σ h (step σ h F) =
    err σ h F ^ 2 * (h * (err σ h F + err σ h F - 3)) := by
  have e : σ F * σ (err σ h F) = err σ h F * σ F := by
    rw [err, map_mul, fixed half, map_sub, map_mul, inv F, map_one,
      ← mul_assoc (σ F) h, (central half (σ F)).symm.eq]
    noncomm_ring
  have a : σ (step σ h F) = (1 - err σ h F) * σ F := by
    rw [step, map_mul, map_sub, map_one, mul_sub, e, sub_mul, one_mul, mul_one]
  have b : σ (step σ h F) * step σ h F =
      (1 - err σ h F) * (σ F * F) * (1 - err σ h F) := by
    rw [a, step, mul_assoc, mul_assoc, mul_assoc]
  change h * (σ (step σ h F) * step σ h F - 1) = _
  rw [b, norm_eq half σ F, ← mul_assoc _ h, (central half (err σ h F ^ 2)).symm.eq]
  noncomm_ring

theorem error_power (half : h + h = 1) (inv : Function.Involutive σ) {n : ℕ}
    (nil : err σ h F ^ (2*n) = 0) : err σ h (step σ h F) ^ n = 0 := by
  let x := err σ h F
  have c : Commute x (h * (x + x - 3)) :=
    (central half x).symm.mul_right (((Commute.refl x).add_right
      (Commute.refl x)).sub_right (Commute.ofNat_right _ _))
  rw [error_step half inv, (c.pow_left 2).mul_pow, ← pow_mul, nil, zero_mul]

theorem normalize (half : h + h = 1) (inv : Function.Involutive σ)
    (π : A →+* B) (aug : ∀ x, π (σ x) = π x) (eqn : σ D * F = F * D)
    (red : π F = 1) (n : ℕ) (nil : err σ h F ^ (2^n) = 0) :
    ∃ G : A, σ G * G = 1 ∧ σ D * G = G * D ∧ π G = 1 := by
  induction n generalizing F with
  | zero =>
    rw [pow_zero, pow_one] at nil
    refine ⟨F, ?_, eqn, red⟩
    rw [norm_eq half, nil, add_zero, add_zero]
  | succ n ih =>
    rw [pow_succ'] at nil
    apply ih (step_intertwines half inv eqn) _ (error_power half inv nil)
    simp [step, err, aug, red]

def change (h G : A) := h * (1 + G)

theorem fixed_change (half : h + h = 1) {G : A} (unit : σ G * G = 1) :
    σ (change h G) * G = change h G := by
  rw [change, map_mul, map_add, map_one, fixed half, mul_assoc, add_mul,
    one_mul, unit, add_comm]

theorem fixed_conjugate {G Z W : A} (unit : W * Z = 1) (e : Z * W = 1)
    (inter : σ D * G = G * D) (join : σ Z * G = Z) :
    σ (Z * D * W) = Z * D * W := by
  have b : σ W = G * W := by
    calc
      _ = σ W * (Z * W) := by rw [e, mul_one]
      _ = (σ W * σ Z) * G * W := by rw [mul_assoc, mul_assoc, ← mul_assoc (σ Z), join]
      _ = G * W := by rw [← map_mul, unit, map_one, one_mul]
  rw [map_mul, map_mul, b, mul_assoc, ← mul_assoc (σ D), inter,
    ← mul_assoc, ← mul_assoc, join]

theorem straighten (half : h + h = 1) (inv : Function.Involutive σ)
    (π : A →+* B) (aug : ∀ x, π (σ x) = π x)
    (nil : ∀ x, π x = 0 → IsNilpotent x)
    (eqn : σ D * F = F * D) (red : π F = 1) :
    ∃ Z W : A, π Z = 1 ∧ W * Z = 1 ∧ Z * W = 1 ∧ σ (Z * D * W) = Z * D * W := by
  obtain ⟨n, hn⟩ := nil (err σ h F) (by simp [err, aug, red])
  obtain ⟨G, unit, inter, r⟩ := normalize half inv π aug eqn red n
    (pow_eq_zero_of_le Nat.lt_two_pow_self.le hn)
  have rs : π (change h G) = 1 := by
    rw [change, map_mul, map_add, map_one, r, mul_add, mul_one, ← map_add, half, map_one]
  have hz := (nil (change h G - 1) (by rw [map_sub, rs, map_one, sub_self])).isUnit_one_add
  rw [add_sub_cancel] at hz
  obtain ⟨z, zdef⟩ := hz
  refine ⟨z, ↑z⁻¹, zdef ▸ rs, z.inv_val, z.val_inv, ?_⟩
  exact fixed_conjugate z.inv_val z.val_inv inter (by rw [zdef]; exact fixed_change half unit)

#print axioms error_step
#print axioms normalize
#print axioms fixed_change
#print axioms fixed_conjugate
#print axioms straighten

end Jones.SwapGauge
