import Std

/-!
# Recovering either entry of each Newton pair

The calculation uses zero-based pair indices. Pair `b` consists of the
coefficients at `2*b+1` and `2*b+2`. In the manuscript this is pair `b+1`.

The inputs to rootRecovery are the choice of roots, distinctness of the nodes,
reflection of the interpolation values, and the scaling from the cleared
polynomial numerators. The topological source of these data is external.
-/

namespace Jones.Recovery

open Lean.Grind

variable {K : Type} [Field K]

/-- Sum of the first `n` nodes. -/
def nodeSum (z : Nat → K) : Nat → K
  | 0 => 0
  | n + 1 => nodeSum z n + z n

/-- Root-of-unity nodes with `q = v*v` and `u = v⁻¹`. -/
def rootNode (v u : K) (i : Nat) := v * (v*v)^i + u * (u*u)^i

/-- Telescoping avoids ordering the real nodes inside the scalar field. -/
theorem rootSum (v u : K) (hu : v*u = 1) (n : Nat) :
    (v-u) * nodeSum (rootNode v u) n = (v*v)^n - (u*u)^n := by
  induction n with
  | zero => simp only [nodeSum, Semiring.pow_zero]; grind
  | succ n ih =>
    rw [nodeSum, rootNode, Semiring.pow_succ, Semiring.pow_succ]
    grind

/-- The choice of primitive root requires only the absence of smaller
positive periods. For `n = 2*b+2`, use `b < s`. -/
theorem rootPivot (v u : K) (hu : v*u = 1) (s : Nat)
    (order : ∀ k, 0 < k → k < 4*s+2 → (v*v)^k ≠ 1) (n : Nat)
    (pos : 0 < n) (bound : n ≤ 2*s) :
    nodeSum (rootNode v u) n ≠ 0 := by
  intro he
  have h := rootSum v u hu n
  rw [he] at h
  have cancel (i : Nat) : (v*v)^i * (u*u)^i = 1 := by
    induction i with
    | zero => simp only [Semiring.pow_zero, Semiring.mul_one]
    | succ i ih =>
      rw [Semiring.pow_succ, Semiring.pow_succ]
      grind
  apply order (n+n) (by omega) (by omega)
  rw [Semiring.pow_add]
  have := cancel n
  grind

/-- Coefficient at `X^k` in the monic Newton basis polynomial of index `n`.
The recursion multiplies by `X - z n`. -/
def basis (z : Nat → K) : Nat → Nat → K
  | 0, 0 => 1
  | 0, _ + 1 => 0
  | n + 1, 0 => -(z n * basis z n 0)
  | n + 1, k + 1 => basis z n k - z n * basis z n (k + 1)

theorem above (z : Nat → K) (n k : Nat) (h : n < k) : basis z n k = 0 := by
  induction n generalizing k with
  | zero => cases k with
    | zero => omega
    | succ => rfl
  | succ n ih => cases k with
    | zero => omega
    | succ k =>
      rw [basis, ih k (by omega), ih (k+1) (by omega)]
      grind

theorem monic (z : Nat → K) (n : Nat) : basis z n n = 1 := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [basis, ih, above z n (n+1) (by omega)]
    grind

theorem subleading (z : Nat → K) (n : Nat) :
    basis z (n+1) n = -nodeSum z (n+1) := by
  induction n with
  | zero =>
    rw [basis, monic, nodeSum, nodeSum]
    grind
  | succ n ih =>
    rw [basis, ih, monic]
    conv => rhs; rw [nodeSum]
    grind

/-- Coefficient at degree `k` of the Newton sum through index `n`, inclusive. -/
def coeff (z T : Nat → K) : Nat → Nat → K
  | 0, k => T 0 * basis z 0 k
  | n + 1, k => coeff z T n k + T (n+1) * basis z (n+1) k

theorem coeff_above (z T : Nat → K) (n k : Nat) (h : n < k) :
    coeff z T n k = 0 := by
  induction n with
  | zero =>
    rw [coeff, above z 0 k h]
    grind
  | succ n ih =>
    rw [coeff, above z (n+1) k h, ih (by omega)]
    grind

/-- The highest odd coefficient of a truncation has two terms. -/
theorem lastOdd (z T : Nat → K) (b : Nat) :
    coeff z T (2*b+2) (2*b+1) =
      T (2*b+1) - nodeSum z (2*b+2) * T (2*b+2) := by
  rw [coeff, coeff, coeff_above z T (2*b) (2*b+1) (by omega),
    monic, subleading]
  grind

/-- A chosen member of each pair may differ from one pair to the next. -/
def One {R : Type} (T U : Nat → R) (b : Nat) : Prop :=
  T (2*b+1) = U (2*b+1) ∨ T (2*b+2) = U (2*b+2)

def Both {R : Type} (T U : Nat → R) (b : Nat) : Prop :=
  T (2*b+1) = U (2*b+1) ∧ T (2*b+2) = U (2*b+2)

theorem lastPair (z T U : Nat → K) (b : Nat)
    (pivot : nodeSum z (2*b+2) ≠ 0)
    (odd : coeff z T (2*b+2) (2*b+1) = coeff z U (2*b+2) (2*b+1))
    (known : One T U b) : Both T U b := by
  rw [lastOdd, lastOdd] at odd
  rcases known with h | h
  · have hmul : nodeSum z (2*b+2) * (T (2*b+2) - U (2*b+2)) = 0 := by grind
    have hsub := (Field.of_mul_eq_zero hmul).resolve_left pivot
    exact ⟨h, by grind⟩
  · exact ⟨by grind, h⟩

/-- Any tail of the pairs up to a given level is recovered in descending order. -/
theorem finiteRecovery (z T U : Nat → K) (a s : Nat)
    (pivot : ∀ b, a ≤ b → b < s → nodeSum z (2*b+2) ≠ 0)
    (odd : ∀ b, a ≤ b → b < s →
      coeff z T (2*s) (2*b+1) = coeff z U (2*s) (2*b+1))
    (known : ∀ b, a ≤ b → b < s → One T U b) :
    ∀ b, a ≤ b → b < s → Both T U b := by
  induction s with
  | zero => intro b _ h; omega
  | succ s ih =>
    intro b h₁ h₂
    have hs : a ≤ s := by omega
    have top := odd s hs (by omega)
    rw [Nat.mul_succ] at top
    have pair := lastPair z T U s (pivot s hs (by omega)) top (known s hs (by omega))
    by_cases eq : b = s
    · exact eq.symm ▸ pair
    · refine ih (fun i hi hj => pivot i hi (by omega)) ?_
        (fun i hi hj => known i hi (by omega)) b h₁ (by omega)
      intro i hi hj
      have he := odd i hi (by omega)
      rw [Nat.mul_succ, coeff, coeff, coeff, coeff, pair.1, pair.2] at he
      grind

/-! ## Interpolation across infinitely many levels

The finite input uses scaled values. At index `j`, clear Laurent powers and
the rational denominator of the coefficient difference to get an ordinary
polynomial `p j`. The nonzero scaling includes the denominator correction and
the conversion to Newton coordinates. -/

/-- Ordinary polynomial in increasing degree order. -/
def eval : List K → K → K
  | [], _ => 0
  | c :: cs, x => c + x * eval cs x

/-- Synthetic division after subtracting the value at `y`. -/
def divided (y : K) : List K → List K
  | [] => []
  | [_] => []
  | _ :: d :: cs => eval (d :: cs) y :: divided y (d :: cs)

theorem divided_length (y : K) (cs : List K) :
    (divided y cs).length = cs.length - 1 := by
  induction cs with
  | nil => rfl
  | cons c cs ih =>
    cases cs with
    | nil => rfl
    | cons d cs =>
      rw [divided, List.length_cons, ih]
      simp

theorem divided_identity (cs : List K) (x y : K) :
    eval cs x - eval cs y = (x-y) * eval (divided y cs) x := by
  induction cs with
  | nil => simp only [divided, eval]; grind
  | cons c cs ih =>
    cases cs with
    | nil => simp only [divided, eval]; grind
    | cons d cs =>
      simp only [divided, eval] at ih ⊢
      grind

/-! ## Reflection at a finite set of distinct nodes -/

def AllZero : List K → Prop
  | [] => True
  | a :: cs => a = 0 ∧ AllZero cs

private theorem fromDivided (cs : List K) (y : K) (hy : eval cs y = 0)
    (hd : AllZero (divided y cs)) : AllZero cs := by
  induction cs with
  | nil => trivial
  | cons c cs ih =>
    rw [AllZero]
    cases cs with
    | nil =>
      rw [eval, eval] at hy
      exact ⟨by grind, trivial⟩
    | cons d cs =>
      rw [divided, AllZero] at hd
      rw [eval] at hy
      exact ⟨by grind, ih hd.1 hd.2⟩

/-- A polynomial with at most `n` coefficients vanishing at `n` distinct
points has every coefficient zero. -/
theorem finiteZeros (n : Nat) (cs : List K) (q : Nat → K)
    (len : cs.length ≤ n)
    (inj : ∀ i j, i < n → j < n → q i = q j → i = j)
    (zeros : ∀ i, i < n → eval cs (q i) = 0) : AllZero cs := by
  induction n generalizing cs q with
  | zero =>
    cases cs with
    | nil => trivial
    | cons => simp at len
  | succ n ih =>
    have h := zeros 0 (by omega)
    apply fromDivided cs (q 0) h
    apply ih (divided (q 0) cs) (fun i => q (i+1))
    · rw [divided_length]; omega
    · intro i j hi hj e
      have := inj (i+1) (j+1) (by omega) (by omega) e
      omega
    · intro i hi
      have e := divided_identity cs (q (i+1)) (q 0)
      rw [zeros (i+1) (by omega), h] at e
      have hf : (q (i+1) - q 0) * eval (divided (q 0) cs) (q (i+1)) = 0 := by grind
      apply (Field.of_mul_eq_zero hf).resolve_left
      intro contra
      have := inj (i+1) 0 (by omega) (by omega) (by grind)
      omega

/-- First `n` coefficients of a function in ascending degree order. -/
def table (c : Nat → K) : Nat → List K
  | 0 => []
  | n+1 => c 0 :: table (fun j => c (j+1)) n

/-- Coefficients of `P(X) - P(-X)` when `plus = false`. -/
def reflected (plus : Bool) : List K → List K
  | [] => []
  | c :: cs => (if plus then c+c else 0) :: reflected (!plus) cs

private theorem reflLength (cs : List K) (p : Bool) :
    (reflected p cs).length = cs.length := by
  induction cs generalizing p with
  | nil => rfl
  | cons c cs ih => rw [reflected, List.length_cons, ih, List.length_cons]

private theorem reflEval (cs : List K) (x : K) :
    eval (reflected false cs) x = eval cs x - eval cs (-x) ∧
    eval (reflected true cs) x = eval cs x + eval cs (-x) := by
  induction cs with
  | nil => simp only [reflected, eval]; grind
  | cons c cs ih =>
    simp only [reflected, Bool.not_true, Bool.not_false, ite_true, Bool.false_eq_true,
      ite_false, eval]
    grind

omit [Field K] in
private theorem tableLength (c : Nat → K) (n : Nat) :
    (table c n).length = n := by
  induction n generalizing c with
  | zero => rfl
  | succ n ih => rw [table, List.length_cons, ih]

private theorem oddFromReflected (c : Nat → K) (n b : Nat)
    (char : (1:K) + 1 ≠ 0)
    (len : 2*b+1 < n) (h : AllZero (reflected false (table c n))) :
    c (2*b+1) = 0 := by
  induction b generalizing c n with
  | zero =>
    match n with
    | 0 | 1 => omega
    | n+2 =>
      simp only [table, reflected, AllZero, Bool.not_false, ite_true] at h
      have hd : (1+1) * c 1 = 0 := by grind
      exact (Field.of_mul_eq_zero hd).resolve_left char
  | succ b ih =>
    match n with
    | 0 | 1 => omega
    | n+2 =>
      rw [table, table, reflected, reflected, AllZero, AllZero] at h
      have step := ih (fun i => c (i+1+1)) n (by omega) h.2.2
      rw [show 2*(b+1)+1 = 2*b+1+1+1 by omega]
      exact step

/-- Reflection of the degree ≤ 2s Newton interpolant at 2s+1 distinct
nodes forces all its odd coefficients to vanish. -/
theorem reflectionForcesOdd (z T : Nat → K) (s : Nat) (char : (1:K) + 1 ≠ 0)
    (inj : ∀ i j, i < 2*s+1 → j < 2*s+1 → z i = z j → i = j)
    (mirror : ∀ i, i < 2*s+1 →
      eval (table (coeff z T (2*s)) (2*s+1)) (z i) =
      eval (table (coeff z T (2*s)) (2*s+1)) (-(z i))) :
    ∀ b, b < s → coeff z T (2*s) (2*b+1) = 0 := by
  intro b hb
  apply oddFromReflected _ (2*s+1) b char (by omega)
  apply finiteZeros (2*s+1) _ z _ inj
  · intro i hi
    rw [(reflEval _ _).1, mirror i hi]
    grind
  · rw [reflLength, tableLength]; exact Nat.le_refl _

/-- Vanishing on an injective tail suffices, with no degree bound given in advance. -/
theorem tailZero (q : Nat → K) (inj : ∀ i j, q i = q j → i = j)
    (cs : List K) (S : Nat) (zeros : ∀ s, S ≤ s → eval cs (q s) = 0) :
    ∀ x, eval cs x = 0 := by
  have h : AllZero cs := by
    apply finiteZeros cs.length _ (fun i => q (S+i)) (Nat.le_refl _)
    · intro i j _ _ he
      have := inj (S+i) (S+j) he
      omega
    · intro i _
      exact zeros (S+i) (by omega)
  clear zeros
  intro x
  induction cs with
  | nil => rfl
  | cons c cs ih =>
    rw [AllZero] at h
    rw [eval, h.1, ih h.2]
    grind

/-- `p j` is the numerator of the difference at index `j` after clearing
denominators. -/
def ZeroAt (p : Nat → List K) (j : Nat) : Prop := ∀ x, eval (p j) x = 0

/-- At sufficiently large levels, assume the two Newton polynomials have
equal odd coefficients and their coefficient differences are the stated
nonzero multiples of the evaluated numerators. One zero numerator in each
pair on a tail implies both are zero throughout that tail. -/
theorem infiniteRecovery (q : Nat → K) (inj : ∀ i j, q i = q j → i = j)
    (p : Nat → List K) (z T U scale : Nat → Nat → K) (a S : Nat)
    (pivot : ∀ s, S ≤ s → ∀ b, a ≤ b → b < s → nodeSum (z s) (2*b+2) ≠ 0)
    (odd : ∀ s, S ≤ s → ∀ b, a ≤ b → b < s →
      coeff (z s) (T s) (2*s) (2*b+1) = coeff (z s) (U s) (2*s) (2*b+1))
    (values : ∀ s, S ≤ s → ∀ j, j ≤ 2*s →
      scale s j ≠ 0 ∧ T s j - U s j = scale s j * eval (p j) (q s))
    (known : ∀ b, a ≤ b → ZeroAt p (2*b+1) ∨ ZeroAt p (2*b+2)) :
    ∀ b, a ≤ b → ZeroAt p (2*b+1) ∧ ZeroAt p (2*b+2) := by
  have level : ∀ s, S ≤ s → ∀ b, a ≤ b → b < s → Both (T s) (U s) b := by
    intro s hs
    apply finiteRecovery (z s) (T s) (U s) a s (pivot s hs) (odd s hs)
    intro b hb hbs
    have equal (j : Nat) (hj : j ≤ 2*s) (h : ZeroAt p j) : T s j = U s j := by
      have e := (values s hs j hj).2
      rw [h (q s)] at e
      grind
    rcases known b hb with h | h
    · exact .inl (equal _ (by omega) h)
    · exact .inr (equal _ (by omega) h)
  intro b hb
  have zero (j : Nat) (hj : j = 2*b+1 ∨ j = 2*b+2) : ZeroAt p j := by
    apply tailZero q inj (p j) (S+b+1)
    intro s hs
    have h := level s (by omega) b hb (by omega)
    have he : T s j = U s j := by
      rcases hj with rfl | rfl
      · exact h.1
      · exact h.2
    obtain ⟨hne, hv⟩ := values s (by omega) j (by omega)
    have hz : scale s j * eval (p j) (q s) = 0 := by grind
    exact (Field.of_mul_eq_zero hz).resolve_left hne
  exact ⟨zero _ (.inl rfl), zero _ (.inr rfl)⟩

/-- One interpolant has matching values on the reflected nodes. -/
def SymmetricValues (z T : Nat → K) (s : Nat) : Prop :=
  ∀ i, i < 2*s+1 →
    eval (table (coeff z T (2*s)) (2*s+1)) (z i) =
    eval (table (coeff z T (2*s)) (2*s+1)) (-(z i))

/-- End of the algebraic argument. A sequence of levels, the root-node
geometry and the two reflected value tables are sufficient. The field can
be any field of characteristic different from two with these data. -/
theorem rootRecovery (v u : Nat → K) (char : (1:K) + 1 ≠ 0)
    (inj : ∀ i j, v i * v i = v j * v j → i = j)
    (p : Nat → List K) (T U scale : Nat → Nat → K) (a S : Nat)
    (inverse : ∀ s, S ≤ s → v s * u s = 1)
    (order : ∀ s, S ≤ s → ∀ k, 0 < k → k < 4*s+2 → (v s * v s)^k ≠ 1)
    (distinct : ∀ s, S ≤ s → ∀ i j, i < 2*s+1 → j < 2*s+1 →
      rootNode (v s) (u s) i = rootNode (v s) (u s) j → i = j)
    (mirror : ∀ s, S ≤ s →
      SymmetricValues (rootNode (v s) (u s)) (T s) s ∧
      SymmetricValues (rootNode (v s) (u s)) (U s) s)
    (values : ∀ s, S ≤ s → ∀ j, j ≤ 2*s →
      scale s j ≠ 0 ∧ T s j - U s j = scale s j * eval (p j) (v s * v s))
    (known : ∀ b, a ≤ b → ZeroAt p (2*b+1) ∨ ZeroAt p (2*b+2)) :
    ∀ b, a ≤ b → ZeroAt p (2*b+1) ∧ ZeroAt p (2*b+2) := by
  refine infiniteRecovery (fun s => v s * v s) inj p
    (fun s => rootNode (v s) (u s)) T U scale a S ?_ ?_ values known
  · intro s hs b _ hb
    exact rootPivot _ _ (inverse s hs) s (order s hs) _ (by omega) (by omega)
  · intro s hs b _ hb
    have h₁ := reflectionForcesOdd _ _ s char (distinct s hs) (mirror s hs).1 b hb
    have h₂ := reflectionForcesOdd _ _ s char (distinct s hs) (mirror s hs).2 b hb
    exact h₁.trans h₂.symm

#print axioms rootRecovery
#print axioms reflectionForcesOdd
#print axioms rootPivot
#print axioms finiteRecovery
#print axioms infiniteRecovery

end Jones.Recovery
