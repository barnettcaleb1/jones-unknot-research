import Mathlib.LinearAlgebra.Pi
import Mathlib.RingTheory.Ideal.Basic

/-!
# Odd torsion, extension of functionals, and the common image

Write the free cycle module in coordinates Z = I → R. The input
'lineDual' says that every functional vanishing on the saturation
S = ker f is a multiple of the Laurent coordinate f. Two relatively
prime values of f suffice in a factorial domain.

The presentation of the common image as restricted functionals
modulo restrictions from A and the identifications with knot Floer
homology are separate inputs. The dichotomy uses only the fact that
the two ideals cannot be proper and comaximal simultaneously.
-/
namespace Jones.OddExtension

variable {R A I : Type*} [CommRing R] [AddCommGroup A] [Module R A]

/-- The restriction map on duals is surjective. -/
def extendsAll {Z : Type*} [AddCommGroup Z] [Module R Z] (i : Z →ₗ[R] A) : Prop :=
  ∀ p : Z →ₗ[R] R, ∃ g : A →ₗ[R] R, ∀ z, g (i z) = p z

variable (i : (I → R) →ₗ[R] A) (f : (I → R) →ₗ[R] R)

def lineDual : Prop :=
  ∀ p : (I → R) →ₗ[R] R, (∀ z, f z = 0 → p z = 0) →
    ∃ a : R, ∀ z, p z = f z * a

/-- In the polynomial application the two values are powers of U and V. -/
theorem lineDualOfRelPrime [IsDomain R] [DecompositionMonoid R]
    (x y : I → R) (hx : f x ≠ 0) (hxy : IsRelPrime (f x) (f y)) :
    lineDual f := by
  intro p hp
  have cross (z : I → R) : f x * p z = f z * p x := by
    have h := hp (f x • z - f z • x)
      (by rw [map_sub, map_smul, map_smul, smul_eq_mul, smul_eq_mul, mul_comm, sub_self])
    rw [map_sub, map_smul, map_smul, smul_eq_mul, smul_eq_mul, sub_eq_zero] at h
    exact h
  obtain ⟨a,ha⟩ := hxy.dvd_of_dvd_mul_left (show f x ∣ f y * p x from ⟨p y,(cross y).symm⟩)
  refine ⟨a,fun z => mul_left_cancel₀ hx ?_⟩
  rw [cross, ha, mul_left_comm]

/-- A scalar annihilates the image exactly when it extends all the
restricted functionals in this presentation. -/
def kills (r : R) : Prop :=
  ∀ p : (I → R) →ₗ[R] R, ∃ g : A →ₗ[R] R, ∀ z, f z = 0 → g (i z) = r * p z

/-- The ideal of scalars for which the multiple of f extends. -/
def mirrorIdeal : Ideal R where
  carrier := {r | ∃ g : A →ₗ[R] R, ∀ z, g (i z) = r * f z}
  zero_mem' := ⟨0, by simp⟩
  add_mem' := by
    rintro a b ⟨g,hg⟩ ⟨h,hh⟩
    exact ⟨g + h, fun z => by rw [LinearMap.add_apply, hg, hh, add_mul]⟩
  smul_mem' := by
    rintro a b ⟨g,hg⟩
    exact ⟨a • g, fun z => by rw [LinearMap.smul_apply, hg, smul_eq_mul,
      smul_eq_mul, mul_assoc]⟩

/-- Extend coordinate functionals and factor the discrepancy on cycles. -/
theorem scalar (h : lineDual f) (r : R) (hr : kills i f r) :
    ∃ (F : A →ₗ[R] (I → R)) (b : I → R),
      (∀ z, r • z - F (i z) = f z • b) ∧
      (∀ z, f (F (i z)) = (r - f b) * f z) := by
  have lift (j : I) := hr (LinearMap.proj (φ := fun _ : I => R) j)
  choose g hg using lift
  let F : A →ₗ[R] (I → R) := LinearMap.pi g
  have coord (j : I) : ∃ a : R, ∀ z, r * z j - F (i z) j = f z * a := by
    let p : (I → R) →ₗ[R] R := LinearMap.proj j
    apply h (r • p - (g j).comp i)
    intro z hz
    change r * z j - g j (i z) = 0
    exact sub_eq_zero.mpr (hg j z hz).symm
  choose b hb using coord
  have err (z : I → R) : r • z - F (i z) = f z • b := by
    funext j
    exact hb j z
  refine ⟨F,b,err,fun z => ?_⟩
  have e := congrArg f (err z)
  rw [map_sub, map_smul, map_smul, smul_eq_mul, smul_eq_mul] at e
  rw [sub_mul, mul_comm (f b), ← e, sub_sub_cancel]

theorem annihilator (h : lineDual f) (r : R) (hr : kills i f r) :
    r ∈ LinearMap.range f ⊔ mirrorIdeal i f := by
  obtain ⟨F,b,_,ext⟩ := scalar i f h r hr
  exact Submodule.mem_sup.mpr
    ⟨f b, ⟨b,rfl⟩, r - f b, ⟨f.comp F, ext⟩, add_sub_cancel _ _⟩

/-- If f is onto, project the lift onto the saturation. If f extends,
correct the lift on all cycles by the extension times b. -/
theorem dichotomy (h : lineDual f)
    (proper : (1 : R) ∈ LinearMap.range f ⊔ mirrorIdeal i f →
      (1 : R) ∈ LinearMap.range f ∨ (1 : R) ∈ mirrorIdeal i f) :
    kills i f 1 ↔ extendsAll i ∨ extendsAll (i.comp (LinearMap.ker f).subtype) := by
  constructor
  · intro hr
    obtain ⟨F,b,err,_⟩ := scalar i f h 1 hr
    have val (z : I → R) : F (i z) = z - f z • b := by
      rw [← err z, one_smul, sub_sub_cancel]
    rcases proper (annihilator i f h 1 hr) with ⟨z₀,h₀⟩ | ⟨g,hg⟩
    · right
      let P := F - (f.comp F).smulRight z₀
      have hit (a : A) : P a ∈ LinearMap.ker f := by
        change f (F a - f (F a) • z₀) = 0
        rw [map_sub, map_smul, h₀, smul_eq_mul, mul_one, sub_self]
      intro p
      refine ⟨p.comp (P.codRestrict _ hit),fun z => ?_⟩
      apply congrArg p
      apply Subtype.ext
      change F (i z.val) - f (F (i z.val)) • z₀ = z.val
      have hz : f z.val = 0 := z.property
      rw [val, hz, zero_smul, sub_zero, hz, zero_smul, sub_zero]
    · left
      intro p
      refine ⟨p.comp (F + g.smulRight b),fun z => ?_⟩
      change p (F (i z) + g (i z) • b) = p z
      rw [val, hg, one_mul, sub_add_cancel]
  · rintro (hz | hs) p
    · obtain ⟨g,hg⟩ := hz p
      exact ⟨g,fun z _ => by rw [hg, one_mul]⟩
    · obtain ⟨g,hg⟩ := hs (p.comp (LinearMap.ker f).subtype)
      exact ⟨g,fun z hz => by
        rw [one_mul]
        exact hg ⟨z,hz⟩⟩

#print axioms lineDualOfRelPrime
#print axioms scalar
#print axioms annihilator
#print axioms dichotomy
end Jones.OddExtension
