import Mathlib.Algebra.Group.Conj
import Mathlib.Algebra.Order.Archimedean.Real.Basic
import Mathlib.GroupTheory.Commutator.Basic
import Mathlib.Tactic.Linarith

/-!
Small elements in a unitary group. For operator norm distance from the identity,
the hypotheses on products, powers and commutators follow by expanding products
of differences. The construction of the representation and these analytic
inputs remain outside the formal argument.
-/
namespace Jones.Small
open scoped commutatorElement

variable {G : Type*} [Group G]

/-- The estimates used for distance from the identity. -/
structure Bounds (d : G → ℝ) : Prop where
  nonneg : ∀ a, 0 ≤ d a
  separates : ∀ a, d a = 0 → a = 1
  inv : ∀ a, d a⁻¹ = d a
  conj : ∀ a b, d (b * a * b⁻¹) = d a
  triangle : ∀ a b, d (a * b) ≤ d a + d b
  contract : ∀ a b, d ⁅a,b⁆ ≤ 2 * d a * d b
  double : ∀ a, 2 * d a - d a ^ 2 ≤ d (a ^ 2)

variable {d : G → ℝ}

/-- No nontrivial cyclic subgroup can stay in this ball. -/
theorem powers {z : G} (H : Bounds d) (hz : ∀ n : ℕ, d (z ^ n) < 1 / 2) : z = 1 := by
  apply H.separates
  by_contra h
  have pos := lt_of_le_of_ne (H.nonneg z) (Ne.symm h)
  have grow : ∀ n : ℕ, (3 / 2 : ℝ) ^ n * d z ≤ d (z ^ (2 ^ n : ℕ)) := by
    intro n
    induction n with
    | zero => simp
    | succ n ih =>
      rw [pow_succ, pow_succ, pow_mul]
      specialize hz (2 ^ n)
      have nn := H.nonneg (z ^ (2 ^ n : ℕ))
      nlinarith [H.double (z ^ (2 ^ n : ℕ))]
  obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt ((1/2) / d z) (show (1 : ℝ) < 3/2 by norm_num)
  exact (hz (2 ^ n)).not_ge (((div_lt_iff₀ pos).mp hn).le.trans (grow n))

/-- Remove the last of two successive trivializing commutators. -/
theorem peel {a b : G} (H : Bounds d) (ha : d a < 1 / 4)
    (h : ⁅⁅a,b⁆,b⁆ = 1) : ⁅a,b⁆ = 1 := by
  have hcomm := commutatorElement_eq_one_iff_commute.mp h
  apply powers H
  intro n
  have eq : ⁅a,b ^ n⁆ = ⁅a,b⁆ ^ n := by
    rw [commutatorElement_def, ← conj_pow,
      show a * b * a⁻¹ = ⁅a,b⁆ * b by simp [commutatorElement_def],
      hcomm.mul_pow, mul_inv_cancel_right]
  rw [← eq, commutatorElement_def, mul_assoc a, mul_assoc a]
  have bound := H.triangle a (b ^ n * a⁻¹ * (b ^ n)⁻¹)
  rw [H.conj, H.inv] at bound
  linarith

/-- Successive right commutators with b, starting at a. -/
def iter (a b : G) : ℕ → G
  | 0 => a
  | n + 1 => iter ⁅a,b⁆ b n

/-- Small elements commute as soon as their right commutators terminate. -/
theorem commute_of_termination (H : Bounds d) {a b : G}
    (ha : d a < 1 / 4) (hb : d b < 1 / 4) {n : ℕ}
    (h : iter a b n = 1) : Commute a b := by
  induction n generalizing a with
  | zero =>
    change a = 1 at h
    rw [h]
    exact Commute.one_left _
  | succ n ih =>
    have hc : d ⁅a,b⁆ < 1 / 4 := by
      nlinarith [H.nonneg a, H.contract a b]
    exact commutatorElement_eq_one_iff_commute.mp (peel H ha (ih hc h).commutator_eq)

/-- Every small element of the normal subgroup commutes with the generators
when the corresponding iterates terminate. Here u is the small element [x,g].
The final application of peel allows g to have arbitrary size and order. -/
theorem central_test (H : Bounds d) {S : Set G} (hs : ∀ s ∈ S, d s < 1 / 4)
    {x g : G} (hx : d x < 1 / 8) (hg : g ∈ Subgroup.closure S)
    (stop : ∀ s ∈ S, ∃ n, iter s ⁅x,g⁆ n = 1) : Commute x g := by
  have small : d ⁅x,g⁆ < 1 / 4 := by
    rw [commutatorElement_def, mul_assoc x, mul_assoc x]
    have bound := H.triangle x (g * x⁻¹ * g⁻¹)
    rw [H.conj, H.inv] at bound
    linarith
  have contain : Subgroup.closure S ≤ Subgroup.centralizer {⁅x,g⁆} := by
    apply (Subgroup.closure_le _).mpr
    intro s h
    obtain ⟨n, hterminate⟩ := stop s h
    exact Subgroup.mem_centralizer_singleton_iff.mpr
      (commute_of_termination H (hs s h) small hterminate).eq
  have commute : Commute g ⁅x,g⁆ := Subgroup.mem_centralizer_singleton_iff.mp (contain hg)
  exact commutatorElement_eq_one_iff_commute.mp
    (peel H (by linarith : d x < 1 / 4) commute.symm.commutator_eq)

/-- If the group is generated inside the 1/8 ball then every normal subgroup
with terminating right commutators is central. This applies to nilpotent
normal subgroups by termination of their lower central series. -/
theorem central (H : Bounds d) {S : Set G} (hs : ∀ s ∈ S, d s < 1 / 8)
    (gen : Subgroup.closure S = ⊤) (N : Subgroup G) [norm : N.Normal]
    (stop : ∀ a ∈ N, ∀ b ∈ N, ∃ n, iter a b n = 1) :
    N ≤ Subgroup.center G := by
  have enters {a b : G} (hb : b ∈ N) : ⁅a,b⁆ ∈ N :=
    N.mul_mem (norm.conj_mem b hb a) (N.inv_mem hb)
  intro g hg
  have contain : Subgroup.closure S ≤ Subgroup.centralizer {g} := by
    apply (Subgroup.closure_le _).mpr
    intro x hx
    apply Subgroup.mem_centralizer_singleton_iff.mpr
    apply Commute.eq
    apply central_test H (S := S) (fun s h => by linarith [hs s h])
      (hs x hx) (by rw [gen]; exact Subgroup.mem_top _)
    intro s _
    obtain ⟨n, hn⟩ := stop ⁅s,⁅x,g⁆⁆ (enters (enters hg)) ⁅x,g⁆ (enters hg)
    exact ⟨n + 1, hn⟩
  rw [gen] at contain
  apply Subgroup.mem_center_iff.mpr
  intro y
  exact Subgroup.mem_centralizer_singleton_iff.mp (contain (Subgroup.mem_top y))

#print axioms Jones.Small.central_test
#print axioms Jones.Small.central

#print axioms Jones.Small.powers
#print axioms Jones.Small.peel
#print axioms Jones.Small.commute_of_termination

end Jones.Small
