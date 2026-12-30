import Jones.Diagram
import Jones.Shadow.Counts
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.List.OfFn
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Tactic.Ring

/-! The two boxes of the twist shadow. A nonconstant Fox colouring is exhibited
at the actual determinant, avoiding tests over any preselected set of primes. -/
namespace Shadow
open Diagram
def row : List Bool → Diagram
  | [] => par wire wire
  | b :: bs => seq (cross b) (row bs)

def buttons {n : ℕ} (S : Finset (Fin n)) : List Bool :=
  List.ofFn fun j => decide (j ∈ S)

def total (w : List Bool) : ℤ := (w.map sign).sum
theorem total_buttons {n : ℕ} (S : Finset (Fin n)) :
    total (buttons S) = 2 * (S.card : ℤ) - n := by
  have h (i : Fin n) : sign (decide (i ∈ S)) = (if i ∈ S then (2:ℤ) else 0) - 1 := by
    by_cases hc : i ∈ S <;> simp [hc, sign]
  simp only [total, buttons, List.map_ofFn, List.sum_ofFn, Function.comp_apply, h]
  rw [Finset.sum_sub_distrib, Finset.sum_ite_mem]
  simp
  ring

def twist (x : TwistChoice) : Diagram :=
  seq (par cup wire) (seq (par wire (row (buttons x.2.2)))
    (seq (par (row [!x.1, !x.2.1]) wire) (par wire cap)))

section
variable {A : Type} [CommRing A]
private theorem row_paint (w : List Bool) (x y : A) :
    ∃ p, Paint (row w) [x, y]
      [x + (total w : A) * (x-y), y + (total w : A) * (x-y)] p := by
  induction w generalizing x y with
  | nil =>
    simp only [row, total, List.map_nil, List.sum_nil, Int.cast_zero, zero_mul, add_zero]
    exact ⟨_,[x],[y],[x],[y], x ≠ 0, y ≠ 0, ⟨x,rfl,rfl,Iff.rfl⟩,
      ⟨y,rfl,rfl,Iff.rfl⟩,rfl,rfl,Iff.rfl⟩
  | cons b w ih =>
    let a := x + (sign b : A) * (x-y)
    let c := y + (sign b : A) * (x-y)
    obtain ⟨p,hp⟩ := ih a c
    have he : Paint (cross b) [x,y] [a,c] (x ≠ 0 ∨ y ≠ 0) := by
      refine ⟨x,y,rfl,?_,Iff.rfl⟩
      cases b <;> simp [a,c,sign] <;> ring
    have h : total (b::w) = sign b + total w := by simp [total]
    have h' : [a + (total w : A) * (a-c), c + (total w : A) * (a-c)] =
              [x + (total (b::w) : A) * (x-y), y + (total (b::w) : A) * (x-y)] := by
      simp [a,c,h]; constructor <;> ring
    rw [← h']
    exact ⟨_,[a,c],_,_,he,hp,Iff.rfl⟩

theorem marked_paint (x : TwistChoice) [Nontrivial A] (hz : (det x : A) = 0) :
    Paint (twist x) [(0:A)] [0] True := by
  let v : A := ((2 * (x.2.2.card : ℤ) - 41 : ℤ) : A)
  obtain ⟨p,hp⟩ := row_paint (buttons x.2.2) (1:A) 0
  rw [total_buttons] at hp
  simp only [Nat.cast_ofNat, sub_zero, mul_one, zero_add] at hp
  obtain ⟨q,hq⟩ := row_paint [!x.1, !x.2.1] (1:A) (1+v)
  have ht : total [!x.1, !x.2.1] = -(sign x.1 + sign x.2.1) := by
    cases x.1 <;> cases x.2.1 <;> norm_num [total, sign]
  have hc : 1 + ((sign x.1 : A) + (sign x.2.1 : A)) * v = 0 := by
    simpa only [det, Int.cast_add, Int.cast_mul, Int.cast_one, v] using hz
  have hx : 1 + (total [!x.1, !x.2.1] : A) * (1 - (1+v)) = 0 := by
    rw [ht, Int.cast_neg, Int.cast_add, ← hc]; ring
  have hy : 1 + v + (total [!x.1, !x.2.1] : A) * (1 - (1+v)) = v := by
    calc
      _ = (1 + (total [!x.1, !x.2.1] : A) * (1 - (1+v))) + v := by ring
      _ = _ := by rw [hx,zero_add]
  rw [hx,hy] at hq
  have w (z : A) : Paint wire [z] [z] (z ≠ 0) := ⟨z,rfl,rfl,Iff.rfl⟩
  have f : Paint (par cup wire) [0] [1,1,(0:A)] True :=
    ⟨[],[0],[1,1],[0],True,_,⟨1,rfl,rfl,by simp⟩,w 0,rfl,rfl,by simp⟩
  have g : Paint (par wire (row (buttons x.2.2))) [1,1,(0:A)] [1,1+v,v] (1 ≠ (0:A) ∨ p) :=
    ⟨[1],[1,0],[1],[1+v,v],_,_,w 1,hp,rfl,rfl,Iff.rfl⟩
  have k : Paint (par (row [!x.1,!x.2.1]) wire) [1,1+v,v] [0,v,v] (q ∨ v ≠ 0) :=
    ⟨[1,1+v],[v],[0,v],[v],_,_,hq,w v,rfl,rfl,Iff.rfl⟩
  have z : Paint (par wire cap) [0,v,v] [0] ((0:A) ≠ 0 ∨ v ≠ 0) :=
    ⟨[0],[v,v],[0],[],_,_,w 0,⟨v,rfl,rfl,Iff.rfl⟩,rfl,rfl,Iff.rfl⟩
  exact ⟨_,True,_,f,⟨_,_,_,g,⟨_,_,_,k,z,Iff.rfl⟩,Iff.rfl⟩,by simp⟩
end

def FoxTrivial (d : Diagram) : Prop :=
  ∀ n : ℕ, ¬ Paint d [(0 : ZMod n)] [0] True

theorem twist_bound (x : TwistChoice) (h : FoxTrivial (twist x)) :
    (det x).natAbs = 1 := by
  by_contra hf
  have : Nontrivial (ZMod (det x).natAbs) := ZMod.nontrivial_iff.mpr hf
  exact h _ (marked_paint x ((ZMod.intCast_zmod_eq_zero_iff_dvd _ _).mpr
    (Int.natAbs_dvd.mpr (dvd_refl _))))
end Shadow

#print axioms Shadow.twist_bound
