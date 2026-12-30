import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Even

/-! Finite sampling. Index (i,j) reads dimension 2j+2 at stage i.
The geometric input associates to each nonzero vector a sequence of
leading polynomials of bounded initial degree. We prove that any R distinct
observations are bijective for a space of dimension R, and fewer cannot work. -/
namespace Jones.Probes
open Polynomial

variable {F V : Type} [Field F] [AddCommGroup V] [Module F V]

def readout (measure : ℕ × ℕ → V →ₗ[F] F) {r : ℕ}
    (obs : Fin r → ℕ × ℕ) : V →ₗ[F] (Fin r → F) :=
  LinearMap.pi fun i => measure (obs i)

def Leads (measure : ℕ × ℕ → V →ₗ[F] F) (R : ℕ) : Prop :=
  ∀ v : V, v ≠ 0 → ∃ p : ℕ → ℚ[X],
    (∀ i, p i ≠ 0) ∧
    (∀ i, 0 < (p i).natDegree) ∧
    (p 0).natDegree ≤ R ∧
    (∀ i, ∀ j < (p (i+1)).natDegree, (p i).eval (Even.oddPt j) = 0) ∧
    (∀ i j, measure (i,j) v = 0 → (p i).eval (Even.evenPt j) = 0)

theorem any_samples {R : ℕ} {measure : ℕ × ℕ → V →ₗ[F] F}
    (h : Leads measure R) (obs : Fin R → ℕ × ℕ) (distinct : Function.Injective obs) :
    Function.Injective (readout measure obs) := by
  intro x y he
  by_contra hn
  obtain ⟨p,hp,hpos,bd,ho,hm⟩ := h (x-y) (sub_ne_zero.mpr hn)
  let S := Finset.univ.image obs
  let d := S.sup Prod.fst + 1
  let T := fun i => S.filter (fun z => z.1 = i)
  let E := fun i => (T i).image Prod.snd
  have hev : ∀ i, ∀ j ∈ E i, (p i).eval (Even.evenPt j) = 0 := by
    intro i j hj
    obtain ⟨⟨a,b⟩,hab,rfl⟩ := Finset.mem_image.mp hj
    obtain ⟨hs,ha⟩ := Finset.mem_filter.mp hab
    change a = i at ha
    subst a
    obtain ⟨u,_,hu⟩ := Finset.mem_image.mp hs
    apply hm
    change (measure (i,b)) (x-y) = 0
    rw [← hu, map_sub]
    exact sub_eq_zero.mpr (congrFun he u)
  have card : ∀ i, (E i).card = (T i).card := by
    intro i
    apply Finset.card_image_of_injOn
    intro a ha b hb heq
    apply Prod.ext _ heq
    exact ((Finset.mem_filter.mp ha).2).trans ((Finset.mem_filter.mp hb).2.symm)
  have ct : (∑ i ∈ Finset.range d, (E i).card) = R := by
    simp_rw [card]
    unfold T
    rw [Finset.sum_card_fiberwise_eq_card_filter S _ Prod.fst]
    have hmem : ∀ a ∈ S, a.1 ∈ Finset.range d := by
      intro a ha
      exact Finset.mem_range.mpr (Nat.lt_succ_of_le (Finset.le_sup (f := Prod.fst) ha))
    rw [Finset.filter_true_of_mem hmem, Finset.card_image_of_injective _ distinct]
    simp
  have := Even.tower p E hp ho hev d
  have := hpos d
  omega

theorem sharp [FiniteDimensional F V] {R : ℕ} (dim : Module.finrank F V = R)
    {measure : ℕ × ℕ → V →ₗ[F] F} (h : Leads measure R) (obs : Fin R → ℕ × ℕ)
    (distinct : Function.Injective obs) : Function.Bijective (readout measure obs) := by
  have inj := any_samples h obs distinct
  refine ⟨inj, (LinearMap.injective_iff_surjective_of_finrank_eq_finrank ?_).mp inj⟩
  simp [dim, Module.finrank_fintype_fun_eq_card]

theorem too_few {r : ℕ} (h : r < Module.finrank F V)
    (measure : ℕ × ℕ → V →ₗ[F] F) (obs : Fin r → ℕ × ℕ) :
    ¬Function.Injective (readout measure obs) := by
  intro hi
  have le := LinearMap.finrank_le_finrank_of_injective hi
  rw [Module.finrank_fintype_fun_eq_card, Fintype.card_fin] at le
  omega

#print axioms any_samples
#print axioms sharp
#print axioms too_few
end Jones.Probes
