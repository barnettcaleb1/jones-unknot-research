import Mathlib.Algebra.Field.Basic

/-!
# Exact breadth of a folded two-coordinate recurrence

The input is a field with two end degrees and blocks with specified degrees.
The topology of the covering construction stays outside this proof.
Use integral degree units throughout. For the A-variable take h = 2(q-1)
and m = 4q|k|, so the output is four times the Jones span.
-/

namespace Jones.CyclicFold

structure Degree (K : Type*) [Field K] where
  val : K → ℤ
  one : val 1 = 0
  mul : ∀ {a b}, a ≠ 0 → b ≠ 0 → val (a*b) = val a + val b
  dom : ∀ {a b}, a ≠ 0 → b ≠ 0 → val a < val b →
    a+b ≠ 0 ∧ val (a+b) = val b

variable {K : Type*} [Field K]

theorem Degree.left (D : Degree K) {a b : K} (ha : a ≠ 0) (hb : b ≠ 0)
    (lt : D.val b < D.val a) : a+b ≠ 0 ∧ D.val (a+b) = D.val a := by
  rw [add_comm]
  exact D.dom hb ha lt

/-- D is the favorable end for the new block and E is the other end. -/
structure Step (h : ℤ) (D E : Degree K) (e c : K) (m : ℤ) : Prop where
  pos : 0 < h
  long : 2*h < m
  e0 : e ≠ 0
  c0 : c ≠ 0
  de : D.val e = m
  ee : E.val e = -m
  dc : D.val c = m-h
  ec : E.val c = -h

/-- A nonempty string. The ordered degrees index the sign of the last block.
The cost S is the sum of m, less 2h for each adjacent pair of equal signs. -/
inductive Run (h : ℤ) : Degree K → Degree K → K → K → ℤ → Prop where
  | start {D E : Degree K} {e c : K} {m : ℤ} (step : Step h D E e c m) :
      Run h D E 1 c m
  | same {D E : Degree K} {e c a b : K} {m S : ℤ}
      (prev : Run h D E a b S) (step : Step h D E e c m) :
      Run h D E b (e*a+c*b) (S+m-2*h)
  | flip {D E : Degree K} {e c a b : K} {m S : ℤ}
      (prev : Run h E D a b S) (step : Step h D E e c m) :
      Run h D E b (e*a+c*b) (S+m)

structure Gaps (h : ℤ) (D E : Degree K) (a b : K) (S : ℤ) : Prop where
  a0 : a ≠ 0
  b0 : b ≠ 0
  pos : 0 < h
  high : h < D.val b - D.val a
  low : E.val b - E.val a = -h
  cost : D.val b + E.val b + 2*h = S
  lower : 2*h < S

variable {h S : ℤ} {D E : Degree K} {a b : K}

theorem Run.gaps (run : Run h D E a b S) : Gaps h D E a b S := by
  induction run with
  | @start D E e c m t =>
    refine ⟨one_ne_zero, t.c0, t.pos, ?_, ?_, ?_, t.long⟩
    · rw [D.one, t.dc]
      have := t.long
      omega
    · rw [E.one, t.ec]
      omega
    · rw [t.dc, t.ec]
      omega
  | @same D E e c a b m S _ t ih =>
    have hd := ih.high
    have he := ih.low
    have hp := ih.pos
    have hl := t.long
    have hc := ih.cost
    have bound := ih.lower
    have ea := mul_ne_zero t.e0 ih.a0
    have cb := mul_ne_zero t.c0 ih.b0
    obtain ⟨nz,vd⟩ := D.dom ea cb (by
      rw [D.mul t.e0 ih.a0, D.mul t.c0 ih.b0, t.de, t.dc]
      omega)
    obtain ⟨_,ve⟩ := E.dom ea cb (by
      rw [E.mul t.e0 ih.a0, E.mul t.c0 ih.b0, t.ee, t.ec]
      omega)
    rw [D.mul t.c0 ih.b0, t.dc] at vd
    rw [E.mul t.c0 ih.b0, t.ec] at ve
    exact ⟨ih.b0, nz, hp, by omega, by omega, by omega, by omega⟩
  | @flip D E e c a b m S _ t ih =>
    have he := ih.high
    have hd := ih.low
    have hp := ih.pos
    have hl := t.long
    have hc := ih.cost
    have bound := ih.lower
    have ea := mul_ne_zero t.e0 ih.a0
    have cb := mul_ne_zero t.c0 ih.b0
    obtain ⟨nz,vd⟩ := D.left ea cb (by
      rw [D.mul t.c0 ih.b0, D.mul t.e0 ih.a0, t.dc, t.de]
      omega)
    obtain ⟨_,ve⟩ := E.dom ea cb (by
      rw [E.mul t.e0 ih.a0, E.mul t.c0 ih.b0, t.ee, t.ec]
      omega)
    rw [D.mul t.e0 ih.a0, t.de] at vd
    rw [E.mul t.c0 ih.b0, t.ec] at ve
    exact ⟨ih.b0, nz, hp, by omega, by omega, by omega, by omega⟩

/-- Closure adds exactly 2h to the breadth of b. The two ends are
strictly dominated by opposite summands, in every characteristic. -/
theorem Run.close (run : Run h D E a b S) {Z : K}
    (nz : Z ≠ 0) (zd : D.val Z = h) (ze : E.val Z = h) :
    Z*a+b ≠ 0 ∧ D.val (Z*a+b) = D.val b ∧
    E.val (Z*a+b) = h + E.val a ∧
    D.val (Z*a+b) + E.val (Z*a+b) = S ∧ 0 < S := by
  have g := run.gaps
  have hd := g.high
  have he := g.low
  have hp := g.pos
  have hc := g.cost
  have bound := g.lower
  have za := mul_ne_zero nz g.a0
  obtain ⟨ok,vd⟩ := D.dom za g.b0 (by rw [D.mul nz g.a0, zd]; omega)
  obtain ⟨_,ve⟩ := E.left za g.b0 (by rw [E.mul nz g.a0, ze]; omega)
  rw [E.mul nz g.a0, ze] at ve
  exact ⟨ok, vd, ve, by omega, by omega⟩

/-- A signed block supplies its two nonzero field entries, its magnitude,
and the degree hypotheses with the two ends in the appropriate order. -/
structure Block (h : ℤ) (D E : Degree K) where
  sign : Bool
  e : K
  c : K
  m : ℤ
  step : Step h (if sign then D else E) (if sign then E else D) e c m

/-- Apply the actual linear recurrence, starting with the pair after
the first block. -/
def advance (a b : K) : List (Block h D E) → K × K
  | [] => (a,b)
  | t :: ts => advance b (t.e*a + t.c*b) ts

/-- Sign repetitions in the tail, including the boundary with sign s. -/
def adjacent (s : Bool) : List (Block h D E) → ℤ
  | [] => 0
  | t :: ts => (if t.sign = s then 1 else 0) + adjacent t.sign ts

theorem span_tail (ts : List (Block h D E)) {s : Bool}
    (run : Run h (if s then D else E) (if s then E else D) a b S)
    {Z : K} (nz : Z ≠ 0) (zd : D.val Z = h) (ze : E.val Z = h) :
    let out := Z * (advance a b ts).1 + (advance a b ts).2
    out ≠ 0 ∧ D.val out + E.val out =
      S + (ts.map Block.m).sum - 2*h*adjacent s ts ∧
      0 < D.val out + E.val out := by
  induction ts generalizing s a b S with
  | nil =>
    simp [advance, adjacent]
    cases s with
    | false =>
      obtain ⟨ho,_,_,hw,hp⟩ := run.close nz ze zd
      simp at hw
      exact ⟨ho, by omega, by omega⟩
    | true =>
      obtain ⟨ho,_,_,hw,hp⟩ := run.close nz zd ze
      simp at hw
      exact ⟨ho, hw, by omega⟩
  | cons t ts ih =>
    simp only [advance, List.map_cons, List.sum_cons, adjacent]
    by_cases hs : t.sign = s
    · subst s
      obtain ⟨ho,hw,hp⟩ := ih (s := t.sign) (run.same t.step)
      simp [Int.mul_add]
      exact ⟨ho, by omega, hp⟩
    · have swapped : Run h (if t.sign then E else D) (if t.sign then D else E) a b S := by
        cases s <;> cases ht : t.sign <;> simp_all
      obtain ⟨ho,hw,hp⟩ := ih (s := t.sign) (swapped.flip t.step)
      simp [hs]
      exact ⟨ho, by omega, hp⟩

/-- In the integral units assigned to m and h the span of any nonempty
word is the sum of the magnitudes minus 2h per adjacency of equal signs. -/
theorem word_span (x : Block h D E) (xs : List (Block h D E))
    {Z : K} (nz : Z ≠ 0) (zd : D.val Z = h) (ze : E.val Z = h) :
    let out := Z * (advance 1 x.c xs).1 + (advance 1 x.c xs).2
    out ≠ 0 ∧ D.val out + E.val out =
      ((x :: xs).map Block.m).sum - 2*h*adjacent x.sign xs ∧
      0 < D.val out + E.val out := by
  simpa only [List.map_cons, List.sum_cons] using
    (span_tail xs (s := x.sign) (.start x.step) nz zd ze)

#print axioms Run.gaps
#print axioms Run.close
#print axioms word_span
end Jones.CyclicFold
