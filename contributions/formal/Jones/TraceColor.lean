import Jones.BraidPower
import Jones.Shadow.Twist

/-!
# Two-strand rows and Fox colours

The same signed word specifies an ordered product in TL₂ and a diagram in
the Fox colouring syntax. Closing a row identifies its output list with its
input list. All claims here concern these explicit constructions.
-/

namespace Jones.TL₂

open Shadow

variable {R : Type*} [CommRing R] (A : Rˣ)

/-- Read the crossings in row order. A true bit selects the positive crossing. -/
def rowValue (w : List Bool) : TL₂ (delta A) :=
  (w.map fun b => if b then positive A else negative A).prod

theorem rowValue_braid (w : List Bool) : rowValue A w = braid A (total w) := by
  induction w with
  | nil =>
    simp only [rowValue, List.map_nil, List.prod_nil, total, List.sum_nil, braid_zero]
    rfl
  | cons b w ih =>
    have ht : total (b :: w) = Shadow.sign b + total w := by simp [total]
    rw [ht, braid_add, ← ih]
    cases b <;> simp [Shadow.sign, rowValue]

theorem row_trace_monomial_iff [CharZero R] (hδ : delta A = 0) (w : List Bool) :
    (∃ k : ℤ, tr (rowValue A w) = (↑(A ^ k) : R) ∨
      tr (rowValue A w) = - (↑(A ^ k) : R)) ↔ (total w).natAbs = 1 := by
  rw [rowValue_braid, trace_monomial_iff A hδ]

section Colours

variable {F : Type} [CommRing F]

/-- The output is a simultaneous translation by the exponent times the input
difference. The support flag also records precisely the nonzero input pairs. -/
theorem paint_row_iff (w : List Bool) (x y : F) (o : List F) (z : Prop) :
    Paint (row w) [x,y] o z ↔
      o = [x + (total w : F) * (x - y), y + (total w : F) * (x - y)] ∧
      (z ↔ x ≠ 0 ∨ y ≠ 0) := by
  induction w generalizing x y o z with
  | nil =>
    simp only [row, total, List.map_nil, List.sum_nil, Int.cast_zero, zero_mul, add_zero]
    constructor
    · rintro ⟨_,_,_,_,p,q,⟨u,rfl,rfl,hp⟩,⟨v,rfl,rfl,hq⟩,hi,rfl,hz⟩
      simp at hi
      obtain ⟨rfl,rfl⟩ := hi
      exact ⟨rfl,hz.trans (or_congr hp hq)⟩
    · rintro ⟨rfl,hz⟩
      exact ⟨[x],[y],[x],[y],x ≠ 0,y ≠ 0,⟨x,rfl,rfl,Iff.rfl⟩,
        ⟨y,rfl,rfl,Iff.rfl⟩,rfl,rfl,hz⟩
  | cons b w ih =>
    let a := x + (Shadow.sign b : F) * (x - y)
    let c := y + (Shadow.sign b : F) * (x - y)
    have hc (m : List F) (p : Prop) :
        Paint (.cross b) [x,y] m p ↔ m = [a,c] ∧ (p ↔ x ≠ 0 ∨ y ≠ 0) := by
      cases b <;> simp [Paint, a, c, Shadow.sign] <;> ring_nf <;> simp
    have ht : total (b :: w) = Shadow.sign b + total w := by simp [total]
    have he : [a + (total w : F) * (a-c), c + (total w : F) * (a-c)] =
        [x + (total (b :: w) : F) * (x-y), y + (total (b :: w) : F) * (x-y)] := by
      simp [a,c,ht]
      constructor <;> ring
    have hs : ((x ≠ 0 ∨ y ≠ 0) ∨ (a ≠ 0 ∨ c ≠ 0)) ↔ x ≠ 0 ∨ y ≠ 0 := by
      by_cases hx : x = 0
      · by_cases hy : y = 0
        · simp [a,c,hx,hy]
        · simp [hy]
      · simp [hx]
    rw [row, Paint]
    constructor
    · rintro ⟨m,p,q,hc₁,hw,hz⟩
      obtain ⟨rfl,hp⟩ := (hc m p).mp hc₁
      obtain ⟨ho,hq⟩ := (ih a c o q).mp hw
      exact ⟨ho.trans he,hz.trans ((or_congr hp hq).trans hs)⟩
    · rintro ⟨ho,hz⟩
      exact ⟨[a,c],x ≠ 0 ∨ y ≠ 0,a ≠ 0 ∨ c ≠ 0,(hc _ _).mpr ⟨rfl,Iff.rfl⟩,
        (ih a c o _).mpr ⟨ho.trans he.symm,Iff.rfl⟩,hz.trans hs.symm⟩

/-- A closed pair is coloured exactly when its difference is killed by the
signed exponent. No domain or characteristic assumption on F is needed. -/
theorem paint_closed_row_iff (w : List Bool) (x y : F) (z : Prop) :
    Paint (row w) [x,y] [x,y] z ↔
      (total w : F) * (x - y) = 0 ∧ (z ↔ x ≠ 0 ∨ y ≠ 0) := by
  rw [paint_row_iff]
  simp

theorem equal_of_closed_row {w : List Bool} (ht : (total w).natAbs = 1)
    {x y : F} {z : Prop} (hp : Paint (row w) [x,y] [x,y] z) : x = y := by
  have h := ((paint_closed_row_iff w x y z).mp hp).1
  have hs := Int.natAbs_eq (total w)
  rw [ht, Nat.cast_one] at hs
  rcases hs with hs | hs
  · simpa [hs, sub_eq_zero] using h
  · symm
    simpa [hs, sub_eq_zero] using h

theorem equal_of_row_trace_monomial [CharZero R] (hδ : delta A = 0) {w : List Bool}
    (hm : ∃ k : ℤ, tr (rowValue A w) = (↑(A ^ k) : R) ∨
      tr (rowValue A w) = - (↑(A ^ k) : R))
    {x y : F} {z : Prop} (hp : Paint (row w) [x,y] [x,y] z) : x = y :=
  equal_of_closed_row ((row_trace_monomial_iff A hδ w).mp hm) hp

end Colours

/-- The converse uses just one ring, ℤ modulo the absolute exponent.
When the exponent is zero, ZMod 0 gives the integers. -/
theorem row_trace_iff_colour_rigidity [CharZero R] (hδ : delta A = 0) (w : List Bool) :
    (∃ k : ℤ, tr (rowValue A w) = (↑(A ^ k) : R) ∨
      tr (rowValue A w) = - (↑(A ^ k) : R)) ↔
    ∀ (F : Type) [CommRing F] (x y : F) (z : Prop),
      Paint (row w) [x,y] [x,y] z → x = y := by
  rw [row_trace_monomial_iff A hδ w]
  constructor
  · exact fun ht _ _ _ _ _ hp => equal_of_closed_row ht hp
  · intro h
    by_contra hn
    let n := (total w).natAbs
    have : Nontrivial (ZMod n) := ZMod.nontrivial_iff.mpr hn
    have hz : (total w : ZMod n) = 0 :=
      (ZMod.intCast_zmod_eq_zero_iff_dvd _ _).mpr (Int.natAbs_dvd.mpr (dvd_refl _))
    apply one_ne_zero (α := ZMod n)
    apply h (ZMod n) 1 0 True
    rw [paint_closed_row_iff]
    simp [hz]

#print axioms rowValue_braid
#print axioms row_trace_monomial_iff
#print axioms paint_row_iff
#print axioms paint_closed_row_iff
#print axioms equal_of_closed_row
#print axioms equal_of_row_trace_monomial
#print axioms row_trace_iff_colour_rigidity

end Jones.TL₂
