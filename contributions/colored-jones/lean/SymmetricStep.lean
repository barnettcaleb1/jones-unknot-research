import Mathlib.Algebra.Algebra.Rat
import Mathlib.Algebra.Module.Submodule.Basic
import Mathlib.Algebra.BigOperators.Module
import Mathlib.Algebra.Algebra.Equiv
import Mathlib.RingTheory.Nilpotent.Basic

/-! One averaging step in a possibly noncommutative rational algebra.
The filtration estimates and the intertwining maps are inputs. -/
namespace Jones.SymmetricStep

variable {G R : Type*} [Fintype G] [Ring R] [Algebra ℚ R]

noncomputable def avg (f : G → R) : R :=
  (Fintype.card G : ℚ)⁻¹ • ∑ g, f g

theorem avg_sub (f k : G → R) :
    avg (fun g => f g - k g) = avg f - avg k := by
  rw [avg, Finset.sum_sub_distrib, smul_sub]
  rfl

theorem avg_mul (f : G → R) (d : R) :
    avg (fun g => f g * d) = avg f * d := by
  rw [avg, avg, smul_mul_assoc, Finset.sum_mul]

theorem mul_avg (d : R) (f : G → R) :
    avg (fun g => d * f g) = d * avg f := by
  rw [avg, avg, mul_smul_comm, Finset.mul_sum]

theorem avg_mem (I : Submodule ℚ R) (f : G → R) (h : ∀ g, f g ∈ I) :
    avg f ∈ I :=
  I.smul_mem _ (I.sum_mem fun g _ => h g)

variable [Nonempty G]

theorem avg_const (d : R) : avg (fun _ : G => d) = d := by
  have h : (Fintype.card G : ℚ) ≠ 0 :=
    Nat.cast_ne_zero.mpr Fintype.card_ne_zero
  rw [avg, Finset.sum_const, Finset.card_univ,
    ← Nat.cast_smul_eq_nsmul ℚ, smul_smul, inv_mul_cancel₀ h, one_smul]

theorem avg_near (I : Submodule ℚ R) (F : G → R) (d : R)
    (h : ∀ g, F g - d ∈ I) : avg F - d ∈ I := by
  have hm := avg_mem I (fun g => F g - d) h
  rwa [avg_sub F (fun _ => d), avg_const] at hm

/-- The error is a covariance. No commutation between the two factors is needed. -/
theorem covariance (d : R) (D F : G → R) (h : ∀ g, F g * d = D g * F g) :
    avg F * d - avg D * avg F =
      avg (fun g => (D g - avg D) * (F g - 1)) := by
  have hz : avg (fun g => D g - avg D) = 0 := by
    rw [avg_sub D (fun _ => avg D), avg_const, sub_self]
  have hpoint : (fun g => (D g - avg D) * (F g - 1)) =
      (fun g => (F g * d - avg D * F g) - (D g - avg D)) := by
    funext g
    rw [mul_sub, mul_one, sub_mul, h]
  rw [hpoint, avg_sub, hz, sub_zero, avg_sub, avg_mul, mul_avg]

/-- At a filtration step I ⊇ J, conjugating by the averaged unit reaches
the averaged target modulo J. Only the indicated right multiplications matter. -/
theorem symmetric_step (I J : Submodule ℚ R) (d : R) (D F : G → R)
    (h : ∀ g, F g * d = D g * F g)
    (hD : ∀ g, D g - d ∈ I)
    (hF : ∀ g, ∀ x ∈ I, x * (F g - 1) ∈ J)
    (U : Rˣ) (hU : (U : R) = avg F)
    (hJ : ∀ x ∈ J, x * (↑(U⁻¹) : R) ∈ J) :
    (U : R) * d * (↑(U⁻¹) : R) - avg D ∈ J := by
  have hd := avg_near I D d hD
  have herror : (U : R) * d - avg D * (U : R) ∈ J := by
    rw [hU, covariance d D F h]
    apply avg_mem
    intro g
    apply hF
    simpa only [sub_sub_sub_cancel_right] using I.sub_mem (hD g) hd
  have hm := hJ _ herror
  rwa [sub_mul, mul_assoc (avg D), Units.mul_inv, mul_one] at hm

/-- One convenient way to obtain a unit in a nilpotent filtration. -/
theorem avg_isUnit (N : Submodule ℚ R) (F : G → R)
    (hN : ∀ x ∈ N, IsNilpotent x) (hF : ∀ g, F g - 1 ∈ N) :
    IsUnit (avg F) := by
  have hu := (hN _ (avg_near N F 1 hF)).isUnit_add_one
  rwa [sub_add_cancel] at hu

omit [Nonempty G] in
/-- The average of exact intertwiners of a fixed pair still intertwines. -/
theorem avg_intertwines (d e : R) (F : G → R) (h : ∀ g, F g * d = e * F g) :
    avg F * d = e * avg F := by
  rw [← avg_mul, ← mul_avg]
  exact congrArg avg (funext h)

omit [Nonempty G] in
/-- Reindexing plus rational linearity fixes the orbit average. -/
theorem orbit_fixed [Group G] (ρ : G →* (R ≃ₐ[ℚ] R)) (x : R) (h : G) :
    ρ h (avg (fun g => ρ g x)) = avg (fun g => ρ g x) := by
  rw [avg, map_smul, map_sum]
  apply congrArg (fun z : R => (Fintype.card G : ℚ)⁻¹ • z)
  have hs : (∑ g : G, ρ (h * g) x) = ∑ g : G, ρ g x :=
    Equiv.sum_comp (Equiv.mulLeft h) (fun g => ρ g x)
  simpa only [map_mul, AlgEquiv.mul_apply] using hs

omit [Nonempty G] in
/-- Uniqueness up to invariant conjugacy. Two fixed elements related by a
near-identity intertwiner are conjugate by a fixed unit, still near identity. -/
theorem invariant_conjugacy [Group G] (ρ : G →* (R ≃ₐ[ℚ] R))
    (N : Submodule ℚ R) (hN : ∀ x ∈ N, IsNilpotent x)
    (d e f : R) (hd : ∀ g, ρ g d = d) (he : ∀ g, ρ g e = e)
    (hf : f * d = e * f) (hnear : ∀ g, ρ g f - 1 ∈ N) :
    ∃ U : Rˣ, (U : R) - 1 ∈ N ∧ (∀ g, ρ g (U : R) = (U : R)) ∧
      (U : R) * d * (↑(U⁻¹) : R) = e := by
  let F : G → R := fun g => ρ g f
  have h : ∀ g, F g * d = e * F g := by
    intro g
    simpa only [map_mul, hd, he] using congrArg (ρ g) hf
  obtain ⟨U, hU⟩ := avg_isUnit N F hN hnear
  refine ⟨U, ?_, ?_, ?_⟩
  · rw [hU]
    exact avg_near N F 1 hnear
  · intro g
    rw [hU]
    exact orbit_fixed ρ f g
  · have hUD : (U : R) * d = e * (U : R) := by
      rw [hU, avg_intertwines d e F h]
    rw [hUD, mul_assoc, Units.mul_inv, mul_one]

end Jones.SymmetricStep

#print axioms Jones.SymmetricStep.covariance
#print axioms Jones.SymmetricStep.symmetric_step
#print axioms Jones.SymmetricStep.avg_isUnit
#print axioms Jones.SymmetricStep.avg_intertwines

#print axioms Jones.SymmetricStep.orbit_fixed
#print axioms Jones.SymmetricStep.invariant_conjugacy
