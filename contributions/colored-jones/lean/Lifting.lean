import Mathlib.Algebra.Group.Subgroup.Basic
import Mathlib.Algebra.Group.Subgroup.Ker
import Mathlib.Data.Int.GCD
import Mathlib.Data.Nat.Prime.Basic

/-!
# Realizing a finite jet after taking a power

F n is the subgroup of errors still allowed after n steps. The map c n
is the next coefficient on this subgroup. The ambient group contains
formal quotients. Only the actual submonoid M represents constructions.
Its elements are never inverted to realize a correction.

Each coefficient is assumed realizable after scaling by some power of B.
For example B = 6 permits exactly the primes 2 and 3 in denominators.
The filtration, the generators of each layer and their geometric origin
are inputs. The result is finite in jet order.
-/
namespace Jones.Lifting

variable {G A : Type*} [CommGroup G] [AddCommGroup A]
  {F : ℕ → Subgroup G} {c : ℕ → G → A} {M : Submonoid G}
  {B N : ℕ} {x : G}

/-- The coefficient need only be additive on the indicated subgroup. -/
structure Layers (F : ℕ → Subgroup G) (c : ℕ → G → A) : Prop where
  add : ∀ n, ∀ u ∈ F n, ∀ v ∈ F n, c n (u * v) = c n u + c n v
  deeper : ∀ n, ∀ u ∈ F n, c n u = 0 → u ∈ F (n + 1)

theorem Layers.one (L : Layers F c) (n : ℕ) : c n 1 = 0 := by
  have h := L.add n 1 (F n).one_mem 1 (F n).one_mem
  rw [one_mul] at h
  exact (add_left_cancel ((add_zero _).trans h)).symm

theorem Layers.power (L : Layers F c) (n : ℕ) {u : G} (hu : u ∈ F n) (k : ℕ) :
    c n (u ^ k) = k • c n u := by
  induction k with
  | zero => rw [pow_zero, L.one, zero_nsmul]
  | succ k ih => rw [pow_succ, L.add n _ ((F n).pow_mem hu k) _ hu, ih, succ_nsmul]

/-- The additive submonoid of leading values of actual elements. -/
def Layers.image (L : Layers F c) (M : Submonoid G) (n : ℕ) : AddSubmonoid A where
  carrier := {a | ∃ y ∈ M, y ∈ F n ∧ c n y = a}
  zero_mem' := ⟨1, M.one_mem, (F n).one_mem, L.one n⟩
  add_mem' := by
    rintro a b ⟨u, hu, fu, rfl⟩ ⟨v, hv, fv, rfl⟩
    exact ⟨u * v, M.mul_mem hu hv, (F n).mul_mem fu fv, L.add n u fu v fv⟩

/-- Supply concerns actual nonnegative constructions in each layer. -/
def Sufficient (L : Layers F c) (M : Submonoid G) (B N : ℕ) : Prop :=
  ∀ n < N, ∀ u ∈ F n, ∃ i : ℕ, (B ^ i) • c n u ∈ L.image M n

/-- Allow whichever positive multiplier the layer construction supplies,
provided that it divides a power of B. No exponent is fixed in advance. -/
theorem sufficient_of_divisors (L : Layers F c)
    (supply : ∀ n < N, ∀ u ∈ F n, ∃ s i : ℕ, s ∣ B ^ i ∧ s • c n u ∈ L.image M n) :
    Sufficient L M B N := by
  intro n hn u hu
  obtain ⟨s, i, ⟨k, hk⟩, hs⟩ := supply n hn u hu
  refine ⟨i, ?_⟩
  rw [hk, mul_nsmul]
  exact (L.image M n).nsmul_mem hs k

theorem correct (L : Layers F c) {n i : ℕ} {u : G} (hu : u ∈ F n)
    (hi : (B ^ i) • c n u ∈ L.image M n) :
    ∃ v ∈ M, u ^ (B ^ i) / v ∈ F (n + 1) := by
  obtain ⟨v, hv, fv, eq⟩ := hi
  have h := (F n).div_mem ((F n).pow_mem hu (B ^ i)) fv
  refine ⟨v, hv, L.deeper n _ h ?_⟩
  apply add_right_cancel (b := c n v)
  rw [← L.add n _ h _ fv, div_mul_cancel, L.power n hu, zero_add, eq]

/-- At each stage a single element of M suffices. Its choice and the
exponent can depend on the required precision. -/
theorem lift (L : Layers F c) (supply : Sufficient L M B N)
    (start : ∃ a ∈ M, x / a ∈ F 0) :
    ∃ i : ℕ, ∃ a ∈ M, x ^ (B ^ i) / a ∈ F N := by
  induction N with
  | zero =>
    obtain ⟨a, ha, h⟩ := start
    exact ⟨0, a, ha, by simpa using h⟩
  | succ n ih =>
    obtain ⟨i, a, ha, h⟩ := ih (fun j hj => supply j (by omega))
    obtain ⟨k, hk⟩ := supply n (by omega) _ h
    obtain ⟨v, hv, hnext⟩ := correct L h hk
    refine ⟨i + k, a ^ (B ^ k) * v, M.mul_mem (M.pow_mem ha _) hv, ?_⟩
    rw [pow_add, pow_mul, div_mul_eq_div_div, ← div_pow]
    exact hnext


variable {H : Type*} [Group H]

/-- At an observation where the target has order prime to B, take
a further natural power of the constructed element to recover the target. -/
theorem observe (L : Layers F c) (supply : Sufficient L M B N)
    (start : ∃ a ∈ M, x / a ∈ F 0)
    (ρ : G →* H) (forget : F N ≤ ρ.ker) {m : ℕ}
    (hm : 1 < m) (hB : Nat.Coprime B m) (hx : (ρ x) ^ m = 1) :
    ∃ a ∈ M, ρ a = ρ x := by
  obtain ⟨i, a, ha, h⟩ := lift L supply start
  have e := MonoidHom.mem_ker.mp (forget h)
  rw [map_div, map_pow, div_eq_one] at e
  obtain ⟨r, _, hr⟩ := Nat.exists_mul_mod_eq_one_of_coprime (hB.pow_left i) hm
  have ec := Nat.mod_add_div (B ^ i * r) m
  rw [hr] at ec
  refine ⟨a ^ r, M.pow_mem ha _, ?_⟩
  rw [map_pow, ← e, ← pow_mul, ← ec, pow_add, pow_mul, hx, one_pow, pow_one, mul_one]

theorem prime_power (L : Layers F c) (supply : Sufficient L M 6 N)
    (start : ∃ a ∈ M, x / a ∈ F 0)
    (ρ : G →* H) (forget : F N ≤ ρ.ker) {p a : ℕ}
    (hp : p.Prime) (big : 5 ≤ p) (hx : (ρ x) ^ (p ^ a) = 1) :
    ∃ y ∈ M, ρ y = ρ x := by
  by_cases ha : a = 0
  · rw [ha, pow_zero, pow_one] at hx
    exact ⟨1, M.one_mem, by rw [map_one, hx]⟩
  have h2 : p.Coprime 2 := hp.coprime_iff_not_dvd.mpr (fun h => by
    have := Nat.le_of_dvd (by decide : 0 < 2) h
    omega)
  have h3 : p.Coprime 3 := hp.coprime_iff_not_dvd.mpr (fun h => by
    have := Nat.le_of_dvd (by decide : 0 < 3) h
    omega)
  have h6 : Nat.Coprime 6 p := (h2.mul_right h3).symm
  exact observe L supply start ρ forget (Nat.one_lt_pow ha hp.one_lt) (h6.pow_right a) hx

/-- A filtration of the observed group by layers killed by m gives
a uniform exponent on its initial subgroup at any fixed precision. -/
theorem exponent {m : ℕ} (L : Layers F c) (kill : ∀ u : A, m • u = 0)
    (hx : x ∈ F 0) (n : ℕ) : x ^ (m ^ n) ∈ F n := by
  induction n with
  | zero => simpa using hx
  | succ n ih =>
    rw [pow_succ, pow_mul]
    exact L.deeper n _ ((F n).pow_mem ih m) ((L.power n ih m).trans (kill _))

/-- In a reduced finite jet, each individual coefficient may be taken
modulo p^a. The filtration gives the requisite torsion bound p^(a*d)
at depth d. Depth d may differ from N in the source. -/
theorem coefficient_reduction {R D : Type*} [CommGroup R] [AddCommGroup D]
    (L : Layers F c) (supply : Sufficient L M 6 N)
    (start : ∃ a ∈ M, x / a ∈ F 0)
    (ρ : G →* R) (forget : F N ≤ ρ.ker)
    {p a d : ℕ} (hp : p.Prime) (big : 5 ≤ p)
    {S : ℕ → Subgroup R} {b : ℕ → R → D} (reduced : Layers S b)
    (kill : ∀ u : D, (p ^ a) • u = 0) (terminal : S d = ⊥) (hx : ρ x ∈ S 0) :
    ∃ y ∈ M, ρ y = ρ x := by
  apply prime_power L supply start ρ forget (a := a * d) hp big
  have h := exponent reduced kill hx d
  rw [terminal, Subgroup.mem_bot] at h
  rwa [pow_mul]

#print axioms sufficient_of_divisors
#print axioms correct
#print axioms lift
#print axioms observe
#print axioms prime_power
#print axioms exponent
#print axioms coefficient_reduction
end Jones.Lifting
