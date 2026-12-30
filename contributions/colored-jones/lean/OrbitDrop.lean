import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

/-!
# A nilpotent coefficient that lowers a filtration

The rank test uses no Jordan form. The intended D is a Hasse
operator on functions on a translation orbit.
-/
namespace Jones.OrbitDrop
open Module LinearMap
variable {K V : Type*} [Field K] [AddCommGroup V] [Module K V]
  [FiniteDimensional K V] (D : Module.End K V)

theorem window (S T : Submodule K V) (drop : S.map D ≤ T) :
    finrank K S ≤ finrank K T + finrank K D.ker := by
  have h := (D.domRestrict S).finrank_range_add_finrank_ker
  rw [← h, range_domRestrict]
  refine Nat.add_le_add (Submodule.finrank_mono drop) ?_
  rw [← Submodule.finrank_map_subtype_eq S]
  apply Submodule.finrank_mono
  rintro _ ⟨y, hy, rfl⟩
  exact hy

theorem rank_bound (n : ℕ) :
    finrank K V ≤ finrank K (range (D ^ n)) + n * finrank K D.ker := by
  induction n with
  | zero => rw [pow_zero, Module.End.one_eq_id, LinearMap.range_id]; simp
  | succ n ih =>
    have step := window D (range (D ^ n)) (range (D ^ (n+1)))
      (by rw [pow_succ', Module.End.mul_eq_comp, range_comp])
    rw [Nat.succ_mul]
    omega

theorem regular {p : ℕ} (hp : 0 < p) (nil : D^p = 0)
    (small : p * finrank K D.ker ≤ finrank K V) :
    p * finrank K D.ker = finrank K V ∧ range (D ^ (p-1)) = D.ker := by
  have sub : range (D ^ (p-1)) ≤ D.ker := by
    rw [range_le_ker_iff, ← Module.End.mul_eq_comp, ← pow_succ',
      Nat.sub_add_cancel hp, nil]
  have le := Submodule.finrank_mono sub
  have h := rank_bound D (p-1)
  have e : p * finrank K D.ker = (p-1) * finrank K D.ker + finrank K D.ker := by
    rw [← Nat.succ_mul, show (p - 1).succ = p by omega]
  exact ⟨by omega, Submodule.eq_of_le_of_finrank_eq sub (by omega)⟩

omit [FiniteDimensional K V] in
theorem lower_power (F : ℤ → Submodule K V) (b : ℤ)
    (drop : ∀ a, (F a).map D ≤ F (a-b)) (n : ℕ) (a : ℤ) :
    (F a).map (D ^ n) ≤ F (a - n*b) := by
  induction n with
  | zero => rw [pow_zero, Module.End.one_eq_id]; simp
  | succ n ih =>
    rw [pow_succ', Module.End.mul_eq_comp, Nat.cast_succ, add_mul, one_mul, ← sub_sub]
    rintro _ ⟨z, hz, rfl⟩
    exact drop _ ⟨(D^n) z, ih ⟨z,hz,rfl⟩, rfl⟩

theorem band (F : ℤ → Submodule K V) (b : ℤ)
    (drop : ∀ a, (F a).map D ≤ F (a-b)) (n : ℕ) (a : ℤ) :
    finrank K (F a) ≤ finrank K (F (a - n*b)) + n * finrank K D.ker := by
  have h := window (D^n) (F a) (F (a - n*b)) (lower_power D F b drop n a)
  have h' := rank_bound D n
  have h'' := (D^n).finrank_range_add_finrank_ker
  omega

#print axioms window
#print axioms rank_bound
#print axioms regular
#print axioms lower_power
#print axioms band
end Jones.OrbitDrop
