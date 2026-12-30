import CapTransfer
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Ring

/-!
# Sign change in the cap and simultaneous square splitting

Use s for the inverse unrolling parameter. The sign comparison needs
a null homotopy commuting with the dot. The square calculation concerns
any two anticommuting square-zero operators. The existence of these
operators and the grading choices for the homotopy are geometric inputs.
-/
namespace Jones.CapSigns

section Signs
variable {R X : Type*} [CommRing R] [AddCommGroup X] [Module R X]
  (P d H b : X →ₗ[R] X) (s : R)

def changeSign : X →ₗ[R] X := LinearMap.id - (2*s) • H
def unroll : X →ₗ[R] X := P.comp (d - s • b)

theorem intertwine (hom : ∀ x, d (H x) + H (d x) = b x)
    (slide : ∀ x, H (b x) = b (H x)) (signH : ∀ x, H (P x) = -P (H x))
    (x : X) :
    changeSign H s (unroll P d b s x) = unroll P d b (-s) (changeSign H s x) := by
  change P (d x - s • b x) - (2*s) • H (P (d x - s • b x)) =
    P (d (x - (2*s) • H x) - (-s) • b (x - (2*s) • H x))
  rw [signH, smul_neg, sub_neg_eq_add, ← map_smul P, ← map_add P]
  apply congrArg P
  rw [map_sub, map_smul, slide, map_sub d, map_smul, map_sub b, map_smul, neg_smul,
      smul_sub, smul_sub, smul_comm (2*s) s]
  rw [← hom x]
  simp only [two_mul, add_smul, smul_add]
  abel

theorem opposite (hom : ∀ x, d (H x) + H (d x) = b x)
    (slide : ∀ x, H (b x) = b (H x)) (signH : ∀ x, H (P x) = -P (H x))
    (n : ℕ) (nil : ∀ x, H^[n] x = 0) :
    ∃ inv : X →ₗ[R] X, (∀ x, inv (changeSign H s x) = x) ∧
      (∀ x, changeSign H s (inv x) = x) ∧
      (∀ x, changeSign H s (unroll P d b s x) = unroll P d b (-s) (changeSign H s x)) ∧
      (∀ x, inv (unroll P d b (-s) x) = unroll P d b s (inv x)) := by
  let j := CapTransfer.of_nilpotent H (2*s) n nil
  have left (x : X) : j.inv (changeSign H s x) = x := j.left _
  have right (x : X) : changeSign H s (j.inv x) = x := j.right _
  have link := intertwine P d H b s hom slide signH
  refine ⟨j.inv, left, right, link, fun x => ?_⟩
  have h := congrArg j.inv (link (j.inv x))
  rw [left, right] at h
  exact h.symm

end Signs

section Square
variable {K V : Type*} [Field K] [AddCommGroup V] [Module K V]
  (A B : V →ₗ[K] V)

theorem strip (anti : ∀ v, A (B v) = -B (A v)) {e f : V}
    (a : A e = f) (b : B e = 0) : B f = 0 := by
  have h := anti e
  simpa [a,b] using h.symm

abbrev Box (K : Type*) := K × K × K × K

def alongA (x : Box K) : Box K := (0,x.1,0,-x.2.2.1)
def alongB (x : Box K) : Box K := (0,0,x.1,x.2.1)

def embed (e : V) : Box K →ₗ[K] V where
  toFun x := x.1 • e + x.2.1 • A e + x.2.2.1 • B e + x.2.2.2 • B (A e)
  map_add' := by intros; simp [add_smul]; abel
  map_smul' := by intros; simp [smul_add, smul_smul]

def retract (f : Module.Dual K V) : V →ₗ[K] Box K where
  toFun v := (f (B (A v)), f (B v), -f (A v), f v)
  map_add' := by intros; simp [add_comm]
  map_smul' := by intros; simp

variable (aa : ∀ v, A (A v) = 0) (bb : ∀ v, B (B v) = 0)
  (anti : ∀ v, A (B v) = -B (A v))

include aa bb anti in
theorem square (e : V) (ne : B (A e) ≠ 0) :
    ∃ r : V →ₗ[K] Box K, (∀ u, r (embed A B e u) = u) ∧
      (∀ u, A (embed A B e u) = embed A B e (alongA u)) ∧
      (∀ u, B (embed A B e u) = embed A B e (alongB u)) ∧
      (∀ v, r (A v) = alongA (r v)) ∧
      (∀ v, r (B v) = alongB (r v)) := by
  obtain ⟨f,hf⟩ := Module.Projective.exists_dual_eq_one K ne
  let g := f - f (A e) • (f.comp B) + f (B e) • (f.comp A)
    - f e • (f.comp (B.comp A))
  have ge : g e = 0 := by simp [g, hf]; ring
  have ga : g (A e) = 0 := by simp [g, aa, hf]
  have gb : g (B e) = 0 := by simp [g, anti, bb, hf]
  have gw : g (B (A e)) = 1 := by simp [g, anti, aa, bb, hf]
  refine ⟨retract A B g, ?_, ?_, ?_, ?_, ?_⟩
  · intro u
    simp [retract, embed, anti, aa, bb, ge, ga, gb, gw]
  · intro u
    simp [embed, alongA, anti, aa]
  · intro u
    simp [embed, alongB, bb]
  · intro v
    simp [retract, alongA, aa]
  · intro v
    simp [retract, alongB, anti, bb]

end Square

#print axioms intertwine
#print axioms opposite
#print axioms strip
#print axioms square
end Jones.CapSigns
