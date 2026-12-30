import PowerSums

/-!
Connected-sum observations lead to monomials with repeated values.
The finite grouping and interpolation below assume the observations
and the specified action of twisting on each group.
-/
namespace Jones.Infection
open Finset

variable {F ι β : Type*} [CommRing F] [IsDomain F] [Fintype ι]

/-- On distinct nodes the only coefficient allowed is one at the unit node. -/
theorem response (z c : ι → F) (one : ι) (h₁ : z one = 1)
    (nz : ∀ i, z i ≠ 0) (distinct : Function.Injective z)
    (tests : ∀ j < Fintype.card ι, ∑ i, c i * z i ^ j = 1)
    (w : ι → F) (unit : w one = 1) :
    ∑ i, c i * w i = 1 := by
  classical
  let f : ι → F := fun i => if i = one then 1 else 0
  have point (u : ι → F) : (∑ i, f i * u i) = u one := by
    simp [f]
  have zero : ∀ i, c i - f i = 0 := by
    apply PowerSums.coefficients_zero z (fun i => c i - f i) 0 1 nz
    · simpa using distinct
    intro j hj
    simp only [Nat.mul_one, Nat.zero_add, sub_mul, sum_sub_distrib]
    rw [tests j hj, point (fun i => z i ^ j), h₁, one_pow, sub_self]
  have eq : c = f := funext fun i => sub_eq_zero.mp (zero i)
  rw [eq, point, unit]

/-- Collect repeated values by an arbitrary labeling. The twist multiplier
must be constant within each label and equal to one at the unit label. -/
theorem grouped [Fintype β] (label : β → ι) (z : ι → F) (c : β → F)
    (one : ι) (h₁ : z one = 1) (nz : ∀ i, z i ≠ 0)
    (distinct : Function.Injective z)
    (tests : ∀ j < Fintype.card ι, ∑ b, c b * z (label b) ^ j = 1)
    (w : ι → F) (unit : w one = 1) :
    ∑ b, c b * w (label b) = 1 := by
  classical
  let C : ι → F := fun i => ∑ b, if label b = i then c b else 0
  have collect (u : ι → F) : (∑ i, C i * u i) = ∑ b, c b * u (label b) := by
    simp only [C, sum_mul]
    rw [sum_comm]
    simp
  rw [← collect]
  apply response z C one h₁ nz distinct _ w unit
  intro j hj
  rw [collect (fun i => z i ^ j)]
  exact tests j hj

#print axioms response
#print axioms grouped
end Jones.Infection
