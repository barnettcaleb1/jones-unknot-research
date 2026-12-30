import OrbitDigit
import OrbitDrop

/-!
# Recovery on a nonconstant translation orbit

E encodes vectors as polynomials of degree below the field size.
D corresponds to the Hasse operator for the highest base-p digit.
Only low-degree input needs a multiplication lift, so the product there
is an ordinary polynomial even for a space of polynomial functions.
-/

namespace Jones.OrbitRecovery
open Module LinearMap Polynomial
variable {p e : ℕ} {k V : Type*} [Field k] [AddCommGroup V] [Module k V]
    (D : Module.End k V) (E : V →ₗ[k] k[X])
    (inj : Function.Injective E)
    (hi : ∀ x, (E x).natDegree < p * p^e)
    (compat : ∀ x, E (D x) = hasseDeriv (p^e) (E x))

include compat in
theorem transport (x : V) (n : ℕ) :
    E ((D^n) x) = (hasseDeriv (p^e))^[n] (E x) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [pow_succ', Module.End.mul_eq_comp, LinearMap.comp_apply, compat, ih,
      Function.iterate_succ_apply']

variable [Fact p.Prime] [CharP k p]
include inj hi compat

theorem killed (x : V) (hx : x ≠ 0) (n : ℕ) :
    (D^n) x = 0 ↔ (E x).natDegree < n * p^e := by
  have hE : E x ≠ 0 := fun h => hx (inj (h.trans (map_zero E).symm))
  rw [← inj.eq_iff, transport D E compat, map_zero]
  exact OrbitDigit.vanishes_iff hE (hi x) n

theorem nil : D ^ p = 0 := by
  ext x
  by_cases h : x = 0
  · simp [h]
  · exact (killed D E inj hi compat x h p).mpr (hi x)

variable (P : k[X]) (L : Module.End k V)
    (nz : P ≠ 0) (deg : P.natDegree = (p-1) * p^e)
    (liftP : ∀ x ∈ D.ker, E (L x) = P * E x)
include nz deg liftP

theorem nonzero_lift (x : V) (hx : x ∈ D.ker) (hne : x ≠ 0) :
    (D ^ (p-1)) (L x) ≠ 0 := by
  have hE : E x ≠ 0 := fun h => hne (inj (h.trans (map_zero E).symm))
  have hL : L x ≠ 0 := by
    intro h
    have h' := liftP x hx
    rw [h, map_zero] at h'
    exact mul_ne_zero nz hE h'.symm
  rw [ne_eq, killed D E inj hi compat _ hL, liftP x hx, natDegree_mul nz hE, deg]
  omega

variable [FiniteDimensional k V]

theorem no_residual : range (D^(p-1)) = D.ker := by
  have sub : range (D^(p-1)) ≤ D.ker := by
    rw [range_le_ker_iff, ← Module.End.mul_eq_comp, ← pow_succ',
      Nat.sub_add_cancel (Fact.out : p.Prime).pos, nil D E inj hi compat]
  let f : D.ker →ₗ[k] range (D^(p-1)) :=
    (D^(p-1)).rangeRestrict.comp (L.comp D.ker.subtype)
  have hf : Function.Injective f := by
    rw [← LinearMap.ker_eq_bot, LinearMap.ker_eq_bot']
    intro x hx
    by_contra h
    have hn : (x : V) ≠ 0 := fun he => h (Subtype.ext he)
    exact nonzero_lift D E inj hi compat P L nz deg liftP x x.property hn
      (congrArg Subtype.val hx)
  exact Submodule.eq_of_le_of_finrank_eq sub
    (Nat.le_antisymm (Submodule.finrank_mono sub) (finrank_le_finrank_of_injective hf))

theorem orbit_band (F : ℤ → Submodule k V) (b : ℤ)
    (drop : ∀ a, (F a).map D ≤ F (a-b)) (n : ℕ) (a : ℤ) :
    finrank k (F a) ≤ finrank k (F (a - n*b)) + n * finrank k (range (D^(p-1))) := by
  rw [no_residual D E inj hi compat P L nz deg liftP]
  exact OrbitDrop.band D F b drop n a

#print axioms transport
#print axioms killed
#print axioms nil
#print axioms nonzero_lift
#print axioms no_residual
#print axioms orbit_band
end Jones.OrbitRecovery
