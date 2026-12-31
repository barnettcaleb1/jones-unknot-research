import Mathlib.GroupTheory.PGroup

/-!
# Lifting conjugacy across a finite kernel

This applies even when the group upstairs has order divisible by the
prime twice. Only the cardinality of the kernel is relevant.
-/

namespace Jones.FibonacciLift

/-- One orbit has length one if the prime does not divide the cardinality. -/
theorem fixed {α : Type*} (u : Equiv.Perm α) (p : ℕ) [Fact p.Prime]
    (h : u ^ p = 1) (size : ¬p ∣ Nat.card α) : ∃ a, u a = a := by
  have hG : IsPGroup p (Subgroup.zpowers u) := by
    apply IsPGroup.of_card_dvd_pow (n := 1)
    rw [Nat.card_zpowers, pow_one]
    exact orderOf_dvd_iff_pow_eq_one.mpr h
  obtain ⟨a,ha⟩ := hG.nonempty_fixed_point_of_prime_not_dvd_card α size
  exact ⟨a, MulAction.mem_fixedPoints.mp ha ⟨u,Subgroup.mem_zpowers u⟩⟩

variable {G Q : Type*} [Group G] [Group Q]

/-- The two lifts have common image, and their p-th powers agree and
commute with the kernel. Then they are conjugate by a kernel element. -/
theorem lift_conjugacy (π : G →* Q) (x y : G) (p : ℕ) [Fact p.Prime]
    (size : ¬p ∣ Nat.card π.ker) (image : π x = π y)
    (power : x ^ p = y ^ p)
    (central : ∀ a : π.ker, Commute (x ^ p) (a : G)) :
    ∃ a : π.ker, x * (a : G) = (a : G) * y := by
  let u : Equiv.Perm π.ker := {
    toFun a := ⟨x * a.val * y⁻¹, by
      rw [MonoidHom.mem_ker, map_mul, map_mul, map_inv,
        MonoidHom.mem_ker.mp a.property, image, mul_one, mul_inv_cancel]⟩
    invFun a := ⟨x⁻¹ * a.val * y, by
      rw [MonoidHom.mem_ker, map_mul, map_mul, map_inv,
        MonoidHom.mem_ker.mp a.property, image, mul_one, inv_mul_cancel]⟩
    left_inv a := Subtype.ext (by
      change x⁻¹ * (x * a.val * y⁻¹) * y = a.val
      simp [mul_assoc])
    right_inv a := Subtype.ext (by
      change x * (x⁻¹ * a.val * y) * y⁻¹ = a.val
      simp [mul_assoc]) }
  have step (n : ℕ) (a : π.ker) :
      ((u ^ n) a).val = x ^ n * a.val * (y ^ n)⁻¹ := by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [pow_succ', Equiv.Perm.mul_apply]
      change x * ((u ^ n) a).val * y⁻¹ = _
      rw [ih, pow_succ', pow_succ' y, mul_inv_rev]
      simp only [mul_assoc]
  have hu : u ^ p = 1 := by
    apply Equiv.ext
    intro a
    apply Subtype.ext
    change ((u ^ p) a).val = a.val
    rw [step, (central a).eq, power, mul_assoc, mul_inv_cancel, mul_one]
  obtain ⟨a,ha⟩ := fixed u p hu size
  exact ⟨a,mul_inv_eq_iff_eq_mul.mp (congrArg Subtype.val ha)⟩

#print axioms fixed
#print axioms lift_conjugacy

end Jones.FibonacciLift
