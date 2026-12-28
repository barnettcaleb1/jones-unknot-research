import Mathlib.Data.Fintype.Pigeonhole
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.ZMod.Basic
import Mathlib.GroupTheory.OrderOfElement

/-!
Short representatives of a nonzero multiple in a finite product of residue
rings. No primality assumption is needed, and the multiplier need not be a
unit. Identifying the residue vector and bounding its additive order are
separate inputs.
-/
namespace Jones.Power

variable {N L r : ℕ}

/-- Coordinates in one interval of the subdivision differ by less than N/L. -/
theorem same_interval (hN : 0 < N) {x y : ℕ} (h : x * L / N = y * L / N) :
    |(x : ℤ) - (y : ℤ)| * (L : ℤ) < (N : ℤ) := by
  have hx := Nat.div_add_mod (x * L) N
  have hy := Nat.div_add_mod (y * L) N
  rw [h] at hx
  have hxm := Nat.mod_lt (x * L) hN
  have hym := Nat.mod_lt (y * L) hN
  rw [← abs_of_nonneg (Int.natCast_nonneg L), ← abs_mul, sub_mul,
    ← Nat.cast_mul, ← Nat.cast_mul, abs_lt]
  omega

/-- The first L^r + 1 points of the cyclic orbit meet some box twice.
The positive difference of their indices gives a nonzero multiple. -/
theorem short_multiple (hN : 0 < N) (hL : 0 < L) (β : Fin r → ZMod N)
    (hβ : L ^ r < addOrderOf β) :
    ∃ (u : ℕ) (v : Fin r → ℤ), 0 < u ∧ u ≤ L ^ r ∧ v ≠ 0 ∧
      (∀ i, (v i : ZMod N) = u • β i) ∧
      (∀ i, |v i| * (L : ℤ) < (N : ℤ)) := by
  let : NeZero N := ⟨hN.ne'⟩
  let x (a : Fin (L ^ r + 1)) (i : Fin r) := (a.val • β i).val
  let box (a : Fin (L ^ r + 1)) (i : Fin r) : Fin L :=
    ⟨x a i * L / N, by
      apply (Nat.div_lt_iff_lt_mul hN).mpr
      rw [Nat.mul_comm L N]
      exact Nat.mul_lt_mul_of_pos_right (ZMod.val_lt _) hL⟩
  obtain ⟨a, b, hab, he⟩ : ∃ a b, b < a ∧ box a = box b := by
    obtain ⟨a, b, hne, eq⟩ := Fintype.exists_ne_map_eq_of_card_lt box (by simp)
    rcases lt_or_gt_of_ne hne with h | h
    · exact ⟨b, a, h, eq.symm⟩
    · exact ⟨a, b, h, eq⟩
  let u := a.val - b.val
  let v (i : Fin r) := (x a i : ℤ) - (x b i : ℤ)
  have hpos : 0 < u := Nat.sub_pos_of_lt hab
  have hle : u ≤ L ^ r := le_trans (Nat.sub_le _ _) (Nat.le_of_lt_succ a.isLt)
  have hv (i : Fin r) : (v i : ZMod N) = u • β i := by
    dsimp [v, x, u]
    rw [Int.cast_sub, Int.cast_natCast, Int.cast_natCast,
      ZMod.natCast_zmod_val, ZMod.natCast_zmod_val, sub_nsmul _ hab.le, sub_eq_add_neg]
  refine ⟨u, v, hpos, hle, ?_, hv, ?_⟩
  · intro hz
    apply nsmul_ne_zero_of_lt_addOrderOf hpos.ne' (lt_of_le_of_lt hle hβ)
    funext i
    rw [Pi.smul_apply, ← hv, hz, Pi.zero_apply, Int.cast_zero, Pi.zero_apply]
  · intro i
    exact same_interval hN (congrArg Fin.val (congrFun he i))

end Jones.Power
#print axioms Jones.Power.same_interval
#print axioms Jones.Power.short_multiple
