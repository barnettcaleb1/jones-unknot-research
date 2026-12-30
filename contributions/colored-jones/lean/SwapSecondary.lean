import Mathlib.LinearAlgebra.Quotient.Basic
import Mathlib.LinearAlgebra.TensorProduct.Basic
import Mathlib.Algebra.CharP.Basic

/-!
# Secondary differential for a swap

N and X are commuting square-zero operators. When X induces zero on
ker N / im N, lift X a = N y and send [a] to [X y]. The construction
of this linear differential works over any field. In characteristic
two it takes a tensor diagonal to the diagonal of the differential.
The identifications of the operators with geometric maps are inputs.
-/

noncomputable section
namespace Jones.SwapSecondary
open TensorProduct

structure Pair (k V : Type*) [Field k] [AddCommGroup V] [Module k V] where
  N : Module.End k V
  X : Module.End k V
  nn : ∀ v, N (N v) = 0
  xx : ∀ v, X (X v) = 0
  commute : ∀ v, N (X v) = X (N v)
  vanish : ∀ v ∈ N.ker, X v ∈ N.range

namespace Pair
variable {k V : Type*} [Field k] [AddCommGroup V] [Module k V] (P : Pair k V)

def boundaries : Submodule k P.N.ker := P.N.range.comap P.N.ker.subtype
abbrev Tate := P.N.ker ⧸ P.boundaries

theorem image_cycle (v : V) : P.N v ∈ P.N.ker := P.nn v

theorem output_cycle {a y : V} (h : P.N y = P.X a) : P.X y ∈ P.N.ker := by
  rw [LinearMap.mem_ker, P.commute, h, P.xx]

/-- Both the input representative and its lift may be varied. -/
theorem independent {a b y z : V} (hab : a - b ∈ P.N.range)
    (hy : P.N y = P.X a) (hz : P.N z = P.X b) :
    P.X y - P.X z ∈ P.N.range := by
  obtain ⟨t, ht⟩ := hab
  have h : y - z - P.X t ∈ P.N.ker := by
    rw [LinearMap.mem_ker, map_sub, map_sub, hy, hz, P.commute, ht, map_sub, sub_self]
  have h' := P.vanish _ h
  rwa [map_sub, P.xx, sub_zero, map_sub] at h'

def value (y : V) {a : V} (h : P.N y = P.X a) : P.Tate :=
  P.boundaries.mkQ ⟨P.X y, P.output_cycle h⟩

theorem value_eq {a b y z : V} (hab : a - b ∈ P.N.range)
    (hy : P.N y = P.X a) (hz : P.N z = P.X b) :
    P.value y hy = P.value z hz := by
  apply (Submodule.Quotient.eq P.boundaries).mpr
  exact P.independent hab hy hz

def preimage (a : P.N.ker) : V := (LinearMap.mem_range.mp (P.vanish a a.property)).choose

theorem preimage_spec (a : P.N.ker) : P.N (P.preimage a) = P.X a :=
  (LinearMap.mem_range.mp (P.vanish a a.property)).choose_spec

def onCycles : P.N.ker →ₗ[k] P.Tate where
  toFun a := P.value _ (P.preimage_spec a)
  map_add' a b := by
    have h : P.N (P.preimage a + P.preimage b) = P.X (a + b : P.N.ker) := by
      rw [map_add, P.preimage_spec, P.preimage_spec, Submodule.coe_add, map_add]
    rw [P.value_eq (by rw [sub_self]; exact P.N.range.zero_mem) (P.preimage_spec (a+b)) h]
    unfold value
    rw [← map_add]
    apply congrArg P.boundaries.mkQ
    exact Subtype.ext (map_add P.X _ _)
  map_smul' c a := by
    have h : P.N (c • P.preimage a) = P.X (c • a : P.N.ker) := by
      rw [map_smul, P.preimage_spec, Submodule.coe_smul, map_smul]
    rw [P.value_eq (by rw [sub_self]; exact P.N.range.zero_mem) (P.preimage_spec (c • a)) h]
    change _ = c • P.value _ (P.preimage_spec a)
    unfold value
    rw [← map_smul]
    apply congrArg P.boundaries.mkQ
    exact Subtype.ext (map_smul P.X _ _)

theorem descends : P.boundaries ≤ P.onCycles.ker := by
  intro a ha
  rw [LinearMap.mem_ker, ← map_zero P.onCycles]
  apply P.value_eq _ (P.preimage_spec a) (P.preimage_spec 0)
  rw [Submodule.coe_zero, sub_zero]
  exact ha

def secondary : Module.End k P.Tate := P.boundaries.liftQ P.onCycles P.descends

theorem evaluate (a : P.N.ker) {y : V} (h : P.N y = P.X a) :
    P.secondary (P.boundaries.mkQ a) = P.value y h := by
  exact P.value_eq (by rw [sub_self]; exact P.N.range.zero_mem) (P.preimage_spec a) h

theorem square (x : P.Tate) : P.secondary (P.secondary x) = 0 := by
  obtain ⟨a, rfl⟩ := P.boundaries.mkQ_surjective x
  rw [P.evaluate a (P.preimage_spec a)]
  let b : P.N.ker := ⟨P.X (P.preimage a), P.output_cycle (P.preimage_spec a)⟩
  have h : P.N 0 = P.X b := by
    change P.N 0 = P.X (P.X _)
    rw [map_zero, P.xx]
  change P.secondary (P.boundaries.mkQ b) = 0
  rw [P.evaluate b h, ← map_zero P.boundaries.mkQ]
  apply congrArg P.boundaries.mkQ
  exact Subtype.ext (map_zero P.X)

end Pair

section Tensor
variable {k W : Type*} [Field k] [CharP k 2] [AddCommGroup W] [Module k W]
    (P : Pair k (W ⊗[k] W))
    (swap : ∀ a b : W, P.N (a ⊗ₜ[k] b) = a ⊗ₜ[k] b + b ⊗ₜ[k] a)

include swap in
theorem diagonal_cycle (a : W) : a ⊗ₜ[k] a ∈ P.N.ker := by
  have h : (2 : k) = 0 := by simpa using CharP.cast_eq_zero k 2
  rw [LinearMap.mem_ker, swap, ← two_smul k, h, zero_smul]

include swap in
def diagonal (a : W) : P.Tate :=
  P.boundaries.mkQ ⟨a ⊗ₜ[k] a, diagonal_cycle P swap a⟩

variable (R : Module.End k W) (rr : ∀ a, R (R a) = 0)
    (sum : ∀ a b : W, P.X (a ⊗ₜ[k] b) = R a ⊗ₜ[k] b + a ⊗ₜ[k] R b)

include swap rr sum in
theorem secondary_diagonal (a : W) :
    P.secondary (diagonal P swap a) = diagonal P swap (R a) := by
  have h : P.N (R a ⊗ₜ[k] a) = P.X (a ⊗ₜ[k] a) := by rw [swap, sum]
  unfold diagonal
  rw [P.evaluate _ h]
  apply congrArg P.boundaries.mkQ
  apply Subtype.ext
  change P.X (R a ⊗ₜ[k] a) = R a ⊗ₜ[k] R a
  rw [sum, rr, zero_tmul, zero_add]

end Tensor

#print axioms Pair.image_cycle
#print axioms Pair.output_cycle
#print axioms Pair.independent
#print axioms Pair.value_eq
#print axioms Pair.preimage_spec
#print axioms Pair.onCycles
#print axioms Pair.descends
#print axioms Pair.evaluate
#print axioms Pair.square
#print axioms diagonal_cycle
#print axioms secondary_diagonal

end Jones.SwapSecondary
