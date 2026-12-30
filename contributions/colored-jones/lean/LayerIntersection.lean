import Mathlib.Algebra.Group.Subgroup.Ker
import Mathlib.Algebra.Group.Hom.End
import Mathlib.Tactic.Abel
import Mathlib.Tactic.NormNum

/-!
# Cancellation through additive layers

`Strict h S` expresses `S ∩ hR = hS`. `CommonSymbols` is the
surjectivity statement for the common symbols of two subgroups.
The truncated theorems allow noninjective `h`: only the stated bounds
on the kernels of its iterates are used. No ring-ideal or skein
interpretation is built into these additive statements.
-/
namespace Jones.LayerIntersection

variable {R : Type*} [AddCommGroup R]

def Strict (h : R →+ R) (S : AddSubgroup R) : Prop :=
  S ⊓ h.range = S.map h

def CommonSymbols (h : R →+ R) (A B : AddSubgroup R) : Prop :=
  ∀ a ∈ A, ∀ b ∈ B, a - b ∈ h.range →
    ∃ c, c ∈ A ∧ c ∈ B ∧ a - c ∈ h.range

/-- The additive endomorphism `h` iterated `j` times. -/
def iter (h : R →+ R) : ℕ → R →+ R
  | 0 => AddMonoidHom.id R
  | j + 1 => (iter h j).comp h

@[simp] theorem iter_zero (h : R →+ R) (u : R) : iter h 0 u = u := rfl

@[simp] theorem iter_succ (h : R →+ R) (j : ℕ) (u : R) :
    iter h (j + 1) u = iter h j (h u) := rfl

theorem stable_of_strict (h : R →+ R) (S : AddSubgroup R)
    (hS : Strict h S) {u : R} (hu : u ∈ S) : h u ∈ S := by
  have hm : h u ∈ S.map h := AddSubgroup.mem_map.mpr ⟨u, hu, rfl⟩
  rw [← hS] at hm
  exact hm.1

theorem lift_of_strict (h : R →+ R) (S : AddSubgroup R)
    (hS : Strict h S) {u : R} (hu : u ∈ S) (hr : u ∈ h.range) :
    ∃ a ∈ S, h a = u := by
  have hm : u ∈ S ⊓ h.range := ⟨hu, hr⟩
  rw [hS] at hm
  exact AddSubgroup.mem_map.mp hm

/-- Common-symbol lifting makes the sum strict, without injectivity of `h`. -/
theorem sum_strict (h : R →+ R) (A B : AddSubgroup R)
    (hA : Strict h A) (hB : Strict h B) (hcommon : CommonSymbols h A B) :
    Strict h (A ⊔ B) := by
  apply le_antisymm
  · intro u hu
    obtain ⟨a, ha, b, hb, hab⟩ := AddSubgroup.mem_sup.mp hu.1
    have habr : a - (-b) ∈ h.range := by
      rw [sub_neg_eq_add, hab]
      exact hu.2
    obtain ⟨c, hcA, hcB, hac⟩ := hcommon a ha (-b) (B.neg_mem hb) habr
    obtain ⟨a', ha', hha⟩ := lift_of_strict h A hA (A.sub_mem ha hcA) hac
    have hbc : b + c ∈ h.range := by
      have hsub := h.range.sub_mem hu.2 hac
      have heq : u - (a - c) = b + c := by rw [← hab]; abel
      rwa [heq] at hsub
    obtain ⟨b', hb', hhb⟩ := lift_of_strict h B hB (B.add_mem hb hcB) hbc
    apply AddSubgroup.mem_map.mpr
    refine ⟨a' + b', (A ⊔ B).add_mem
      (AddSubgroup.mem_sup_left ha') (AddSubgroup.mem_sup_right hb'), ?_⟩
    rw [map_add, hha, hhb]
    have heq : a - c + (b + c) = a + b := by abel
    rw [heq, hab]
  · intro u hu
    obtain ⟨a, ha, rfl⟩ := AddSubgroup.mem_map.mp hu
    obtain ⟨a', ha', b', hb', hab⟩ := AddSubgroup.mem_sup.mp ha
    refine ⟨?_, ⟨a, rfl⟩⟩
    rw [← hab, map_add]
    exact (A ⊔ B).add_mem
      (AddSubgroup.mem_sup_left (stable_of_strict h A hA ha'))
      (AddSubgroup.mem_sup_right (stable_of_strict h B hB hb'))

/-- Injectivity upgrades strictness to ordinary saturation. -/
theorem saturated_of_strict (h : R →+ R) (S : AddSubgroup R)
    (hS : Strict h S) (hinj : Function.Injective h) {u : R}
    (hu : h u ∈ S) : u ∈ S := by
  obtain ⟨a, ha, hea⟩ := lift_of_strict h S hS hu ⟨u, rfl⟩
  exact hinj hea ▸ ha

theorem sum_saturated (h : R →+ R) (A B : AddSubgroup R)
    (hA : Strict h A) (hB : Strict h B) (hcommon : CommonSymbols h A B)
    (hinj : Function.Injective h) {u : R} (hu : h u ∈ A ⊔ B) :
    u ∈ A ⊔ B :=
  saturated_of_strict h (A ⊔ B) (sum_strict h A B hA hB hcommon) hinj hu

theorem iter_stable (h : R →+ R) (S : AddSubgroup R)
    (hS : Strict h S) (j : ℕ) {u : R} (hu : u ∈ S) : iter h j u ∈ S := by
  induction j generalizing u with
  | zero => exact hu
  | succ j ih => exact ih (stable_of_strict h S hS hu)

/-- Strictness lifts through all truncated layers provided the earlier
iterate kernels lie in the first layer. -/
theorem iter_lift (h : R →+ R) (S : AddSubgroup R) (hS : Strict h S)
    (N : ℕ) (hker : ∀ i < N, (iter h i).ker ≤ h.range)
    (j : ℕ) (hj : j ≤ N) {u : R} (hu : iter h j u ∈ S) :
    ∃ a ∈ S, iter h j a = iter h j u := by
  have aux : ∀ j, j ≤ N → ∀ u, iter h j u ∈ S →
      ∃ a ∈ S, iter h j a = iter h j u := by
    intro j
    induction j with
    | zero => intro _ u hu; exact ⟨u, hu, rfl⟩
    | succ j ih =>
      intro hj u hu
      obtain ⟨a, ha, hea⟩ := ih (by omega) (h u) hu
      have hk : a - h u ∈ (iter h j).ker := by
        rw [AddMonoidHom.mem_ker, map_sub, hea, sub_self]
      have har : a ∈ h.range := by
        have hm := h.range.add_mem (hker j (by omega) hk)
          (show h u ∈ h.range from ⟨u, rfl⟩)
        simpa only [sub_add_cancel] using hm
      obtain ⟨b, hb, hba⟩ := lift_of_strict h S hS ha har
      refine ⟨b, hb, ?_⟩
      simpa only [iter_succ, hba] using hea
  exact aux j hj u hu

/-- The associated-layer cancellation statement, including the truncated
noninjective case. Here `S + h^(j+1)R` is expressed as a subgroup supremum. -/
theorem truncated_layer_iff (h : R →+ R) (S : AddSubgroup R) (hS : Strict h S)
    (N : ℕ) (hker : ∀ i < N, (iter h i).ker ≤ h.range)
    (j : ℕ) (hj : j < N) (u : R) :
    iter h j u ∈ S ⊔ (iter h (j + 1)).range ↔ u ∈ S ⊔ h.range := by
  constructor
  · intro hu
    obtain ⟨a, ha, b, hb, hab⟩ := AddSubgroup.mem_sup.mp hu
    obtain ⟨v, hv⟩ := hb
    have heq : iter h j (u - h v) = a := by
      rw [map_sub]
      have hsum : a + iter h j (h v) = iter h j u := by
        rw [← hv, iter_succ] at hab
        exact hab
      exact sub_eq_iff_eq_add.mpr (by simpa only [add_comm] using hsum.symm)
    obtain ⟨c, hc, hec⟩ := iter_lift h S hS N hker j hj.le (heq ▸ ha)
    have hk : u - h v - c ∈ (iter h j).ker := by
      rw [AddMonoidHom.mem_ker, map_sub, hec, sub_self]
    have hur : u - c ∈ h.range := by
      have hm := h.range.add_mem (hker j hj hk)
        (show h v ∈ h.range from ⟨v, rfl⟩)
      have he : u - h v - c + h v = u - c := by abel
      rwa [he] at hm
    exact AddSubgroup.mem_sup.mpr ⟨c, hc, u - c, hur, by abel⟩
  · intro hu
    obtain ⟨a, ha, b, hb, hab⟩ := AddSubgroup.mem_sup.mp hu
    obtain ⟨v, hv⟩ := hb
    apply AddSubgroup.mem_sup.mpr
    refine ⟨iter h j a, iter_stable h S hS j ha, iter h (j + 1) v,
      ⟨v, rfl⟩, ?_⟩
    simp only [iter_succ, hv, ← map_add, hab]

theorem iter_injective (h : R →+ R) (hinj : Function.Injective h) (j : ℕ) :
    Function.Injective (iter h j) := by
  induction j with
  | zero => exact Function.injective_id
  | succ j ih => exact ih.comp hinj

/-- Every layer of the quotient by a strict subgroup is cancellable
when `h` is injective on the ambient additive group. -/
theorem injective_layer_iff (h : R →+ R) (S : AddSubgroup R) (hS : Strict h S)
    (hinj : Function.Injective h) (j : ℕ) (u : R) :
    iter h j u ∈ S ⊔ (iter h (j + 1)).range ↔ u ∈ S ⊔ h.range := by
  apply truncated_layer_iff h S hS (j + 1) (fun i _ => ?_) j (by omega) u
  intro a ha
  have hz : a = 0 := iter_injective h hinj i (by
    simpa only [map_zero] using (AddMonoidHom.mem_ker.mp ha))
  rw [hz]
  exact h.range.zero_mem

/-- The requested layer theorem for the sum, with truncated torsion allowed. -/
theorem sum_truncated_layer_iff (h : R →+ R) (A B : AddSubgroup R)
    (hA : Strict h A) (hB : Strict h B) (hcommon : CommonSymbols h A B)
    (N : ℕ) (hker : ∀ i < N, (iter h i).ker ≤ h.range)
    (j : ℕ) (hj : j < N) (u : R) :
    iter h j u ∈ (A ⊔ B) ⊔ (iter h (j + 1)).range ↔
      u ∈ (A ⊔ B) ⊔ h.range :=
  truncated_layer_iff h (A ⊔ B) (sum_strict h A B hA hB hcommon) N hker j hj u

theorem sum_injective_layer_iff (h : R →+ R) (A B : AddSubgroup R)
    (hA : Strict h A) (hB : Strict h B) (hcommon : CommonSymbols h A B)
    (hinj : Function.Injective h) (j : ℕ) (u : R) :
    iter h j u ∈ (A ⊔ B) ⊔ (iter h (j + 1)).range ↔
      u ∈ (A ⊔ B) ⊔ h.range :=
  injective_layer_iff h (A ⊔ B) (sum_strict h A B hA hB hcommon) hinj j u

#print axioms sum_strict
#print axioms sum_saturated
#print axioms iter_lift
#print axioms truncated_layer_iff
#print axioms sum_truncated_layer_iff
#print axioms sum_injective_layer_iff

end Jones.LayerIntersection
