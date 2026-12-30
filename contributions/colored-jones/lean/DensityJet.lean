import Mathlib.RingTheory.Ideal.Operations
import Mathlib.Algebra.Module.LinearMap.Basic

/-!
# Uniqueness of a formal family of supported eigenfunctionals

A coefficient at its first possible nonzero order factors through the classical
symbol map. Local support means each sufficiently high power has some lift
killed by the coefficient. Only the ring at order zero is commutative.
-/
namespace Jones.DensityJet

variable {R : Type*} [CommRing R]

theorem through_powers (m I : Ideal R) (h : m ≤ I ⊔ m ^ 2) (p : ℕ) :
    m ≤ I ⊔ m ^ (p + 1) := by
  induction p with
  | zero => simpa only [Nat.zero_add, pow_one] using (le_sup_right : m ≤ I ⊔ m)
  | succ j ih =>
    apply h.trans
    apply sup_le le_sup_left
    rw [pow_two]
    apply (Ideal.mul_mono ih le_rfl).trans
    rw [Ideal.sup_mul, pow_succ m (j+1)]
    exact sup_le_sup Ideal.mul_le_left le_rfl

variable {K M : Type*} [Field K] [Algebra K R] [AddCommGroup M] [Module K M]

theorem coeff_zero (m : Ideal R) (x : R)
    (cot : m ≤ Ideal.span {x} ⊔ m ^ 2)
    (π : M →ₗ[K] R) (onto : Function.Surjective π)
    (e : M) (res : ∀ y : M, ∃ c : K, π (y - c • e) ∈ m)
    (X : M → M) (action : ∀ y, π (X y) = x * π y)
    (f : M →ₗ[K] K) (symb : ∀ y, π y = 0 → f y = 0)
    (base : f e = 0) (eig : ∀ y, f (X y) = 0)
    (jet : ∃ p : ℕ, ∀ a ∈ m ^ (p + 1), ∃ z, π z = a ∧ f z = 0) :
    ∀ y, f y = 0 := by
  obtain ⟨p, hp⟩ := jet
  intro y
  obtain ⟨c, hc⟩ := res y
  obtain ⟨a, ha, b, hb, hab⟩ := Submodule.mem_sup.mp
    (through_powers m (Ideal.span {x}) cot p hc)
  obtain ⟨r, hr⟩ := Ideal.mem_span_singleton.mp ha
  obtain ⟨z, rfl, hz⟩ := hp b hb
  obtain ⟨u, rfl⟩ := onto r
  have hh := symb ((y - c • e) - (X u + z)) (by
    rw [map_sub, map_add, action, ← hr, hab, sub_self])
  simpa only [map_sub, map_add, map_smul, base, smul_zero, eig, hz,
    add_zero, sub_zero] using hh


/-- A power series vanishes if it vanishes on the base generator,
kills the centered coordinate and has finite jet support order by order. -/
theorem all_coeffs_zero (m : Ideal R) (x : R)
    (cot : m ≤ Ideal.span {x} ⊔ m ^ 2)
    (π : M →ₗ[K] R) (onto : Function.Surjective π)
    (e : M) (res : ∀ y : M, ∃ c : K, π (y - c • e) ∈ m)
    (X : M → M) (action : ∀ y, π (X y) = x * π y)
    (h : M → M) (ker : ∀ y, π y = 0 → ∃ z, y = h z)
    (f : ℕ → M →ₗ[K] K)
    (first : ∀ y, f 0 (h y) = 0) (next : ∀ n y, f (n + 1) (h y) = f n y)
    (base : ∀ n, f n e = 0) (eig : ∀ n y, f n (X y) = 0)
    (jet : ∀ n, ∃ p : ℕ, ∀ a ∈ m ^ (p + 1), ∃ z, π z = a ∧ f n z = 0) :
    ∀ n y, f n y = 0 := by
  intro n
  induction n with
  | zero =>
    refine coeff_zero m x cot π onto e res X action _ ?_ (base 0) (eig 0) (jet 0)
    intro y hy
    obtain ⟨z, rfl⟩ := ker y hy
    exact first z
  | succ n ih =>
    refine coeff_zero m x cot π onto e res X action _ ?_ (base _) (eig _) (jet _)
    intro y hy
    obtain ⟨z, rfl⟩ := ker y hy
    exact (next n z).trans (ih z)

end Jones.DensityJet

#print axioms Jones.DensityJet.through_powers
#print axioms Jones.DensityJet.coeff_zero
#print axioms Jones.DensityJet.all_coeffs_zero
