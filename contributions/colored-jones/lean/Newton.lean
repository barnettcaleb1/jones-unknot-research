import Std

/-!
Newton transport for colored Jones recurrences. The first part verifies
both directions of the commutative chart and all three specialized symbols.
The second part proves the identities on each basis polynomial at general q.
Combining words of operators, controlling boundary terms for tail relations,
and obtaining recurrences of knot sequences lie outside this file.
-/

namespace Jones.Newton
open Lean.Grind

variable {F : Type} [Field F]

private theorem nzMul {a b : F} (ha : a ≠ 0) (hb : b ≠ 0) : a*b ≠ 0 :=
  fun h => (Field.of_mul_eq_zero h).elim ha hb

private theorem nzDiv {a b : F} (ha : a ≠ 0) (hb : b ≠ 0) : a/b ≠ 0 := by
  rw [Field.div_eq_mul_inv]
  exact nzMul ha (fun h => hb (Field.inv_eq_zero_iff.mp h))

private theorem eqDiv {a b c : F} (hc : c ≠ 0) : a = b/c ↔ a*c = b := by
  constructor
  · intro h
    rw [h, Field.div_mul_cancel hc]
  · intro h
    rw [← h, Field.div_eq_mul_inv, Semiring.mul_assoc,
      Field.mul_inv_cancel hc, Semiring.mul_one]

def k (x : F) := x + x⁻¹
def d (x j : F) := 1 - k x * j + j^2
def index (x l : F) := (x*l+1)/(l+x)
def shift (x j : F) := (x*j-1)/(x-j)

/-- The two fractional transformations are inverse on their common domain. -/
theorem index_iff_shift {x l j : F} (hL : l+x ≠ 0) (hJ : x-j ≠ 0) :
    j = index x l ↔ l = shift x j := by
  unfold index shift
  rw [eqDiv hL, eqDiv hJ]
  constructor <;> intro <;> grind

/-- The denominator of the transformed shift in original variables. -/
theorem scaled_d {x l j : F} (hx : x ≠ 0) (rel : j*(l+x) = x*l+1) :
    d x j * x * (l+x)^2 = -l * (x^2-1)^2 := by
  unfold d k
  have hx' := Field.mul_inv_cancel hx
  grind

/-- The open set on the colored side in the longitude variable. -/
structure Colored (x l : F) : Prop where
  x_ne : x ≠ 0
  disc : x^2 - 1 ≠ 0
  l_ne : l ≠ 0
  den : l+x ≠ 0
  num : x*l+1 ≠ 0
  distinct : l ≠ 1

/-- The matching open set in the Newton index. -/
structure Input (x j : F) : Prop where
  x_ne : x ≠ 0
  disc : x^2 - 1 ≠ 0
  j_ne : j ≠ 0
  distinct : j ≠ 1
  regular : d x j ≠ 0

theorem forward {x l : F} (p : Colored x l) :
    Input x (index x l) ∧ shift x (index x l) = l := by
  let j := index x l
  have rel : j*(l+x) = x*l+1 := Field.div_mul_cancel p.den
  have hdisc := p.disc
  have hl := p.l_ne
  have hd : d x j ≠ 0 := by
    have h := scaled_d p.x_ne rel
    have hp : l * ((x^2-1)*(x^2-1)) ≠ 0 := nzMul hl (nzMul hdisc hdisc)
    intro
    apply hp
    grind
  have hx : x-j ≠ 0 := by grind
  refine ⟨⟨p.x_ne, hdisc, nzDiv p.num p.den, ?_, hd⟩,
    ((index_iff_shift p.den hx).mp rfl).symm⟩
  intro he
  have h : j = 1 := he
  have hz : (x-1)*(l-1) = 0 := by grind
  have := p.distinct
  rcases Field.of_mul_eq_zero hz with a|b <;> grind

theorem backward {x j : F} (p : Input x j) :
    Colored x (shift x j) ∧ index x (shift x j) = j := by
  have hdisc := p.disc
  have hx := p.x_ne
  have hj := p.j_ne
  have hd : (x-j)*(x*j-1) ≠ 0 := by
    have h := nzMul hx p.regular
    unfold d k at h
    have := Field.mul_inv_cancel hx
    intro
    apply h
    grind
  have hden : x-j ≠ 0 := by grind
  have hnum : x*j-1 ≠ 0 := by grind
  let l := shift x j
  have rel : l*(x-j) = x*j-1 := Field.div_mul_cancel hden
  have hL : l+x ≠ 0 := by grind
  have hi : j = index x l := (index_iff_shift hL hden).mpr rfl
  refine ⟨⟨hx, hdisc, nzDiv hnum hden, hL, ?_, ?_⟩, hi.symm⟩
  · have := nzMul hj hL
    have h : j*(l+x) = x*l+1 := (eqDiv hL).mp hi
    exact h ▸ this
  · intro he
    have h : l = 1 := he
    have hz : (x+1)*(j-1) = 0 := by grind
    have := p.distinct
    rcases Field.of_mul_eq_zero hz with a|b <;> grind

/-- The two specialized lowering symbols written over their common denominator. -/
def lowerNeg (x l : F) :=
  (x⁻¹*(1-x)*(l-1)+x*(1-x⁻¹)*(l⁻¹-1))/(x-x⁻¹)^2

def lowerZero (x l : F) :=
  ((1-x)*(l-1)+(1-x⁻¹)*(l⁻¹-1))/(x-x⁻¹)^2

theorem lowering {x l : F} (p : Colored x l) :
    (x-x⁻¹)^2 ≠ 0 ∧ lowerNeg x l = (index x l - 1) / d x (index x l) ∧
      lowerZero x l = index x l * lowerNeg x l := by
  let j := index x l
  have hx := Field.mul_inv_cancel p.x_ne
  have hl := Field.mul_inv_cancel p.l_ne
  have rel : j*(l+x) = x*l+1 := Field.div_mul_cancel p.den
  have hp := p.disc
  have hxx : (x-x⁻¹)^2 ≠ 0 := by
    intro h
    have := Field.of_pow_eq_zero _ _ h
    grind
  have kin := (forward p).1
  refine ⟨hxx, ?_, ?_⟩
  · rw [eqDiv kin.regular]
    unfold lowerNeg
    rw [Field.div_mul, eq_comm, eqDiv hxx]
    change (j-1)*(x-x⁻¹)^2 = _ * d x j
    unfold d k
    grind
  · unfold lowerNeg lowerZero
    rw [Field.mul_div]
    congr 1
    change _ = j * _
    grind

/-- The monic inverse shift expressed by either coordinate system. -/
theorem monic {x l : F} (p : Colored x l) :
    let j := index x l
    let e := 1 / d x j
    j*e ≠ 0 ∧ x*(l+x)*(1+x*l) ≠ 0 ∧
    -1 / (j*e) = k x - j - j⁻¹ ∧
    k x - j - j⁻¹ = l*(x^2-1)^2 / (x*(l+x)*(1+x*l)) := by
  intro j e
  have hx := Field.mul_inv_cancel p.x_ne
  have rel : j*(l+x) = x*l+1 := Field.div_mul_cancel p.den
  have hj := (forward p).1
  have hi : j*j⁻¹ = 1 := Field.mul_inv_cancel hj.j_ne
  have he : e * d x j = 1 := Field.div_mul_cancel hj.regular
  have hc : x*(l+x)*(1+x*l) ≠ 0 := by
    have h := p.num
    exact nzMul (nzMul p.x_ne p.den) (by grind)
  have hje : j*e ≠ 0 :=
    nzMul hj.j_ne (nzDiv (Ne.symm Field.zero_ne_one) hj.regular)
  refine ⟨hje, hc, ?_, ?_⟩
  · rw [eq_comm, eqDiv hje]
    unfold d at he
    grind
  · rw [eqDiv hc]
    have h := scaled_d p.x_ne rel
    unfold d at h
    grind

/-- The two choices in (3). The Boolean flag selects the inner lattice. -/
def stepScale (inner : Bool) (j : F) := if inner then 1-j else 1
def step (inner : Bool) (x j : F) := stepScale inner j / d x j
def transfer (inner : Bool) (j e : F) := if inner then -e else (j-1)*e

/-- All three specialized symbols agree at the chart point. -/
theorem symbols {x l : F} (p : Colored x l) (inner : Bool) :
    let j := index x l
    let e := step inner x j
    e ≠ 0 ∧ j + j⁻¹ - stepScale inner j / (j * e) = k x ∧
    lowerNeg x l = transfer inner j e ∧
    lowerZero x l = j * transfer inner j e := by
  intro j e
  have hp := (forward p).1
  have hdist : j ≠ 1 := hp.distinct
  have hj : j * j⁻¹ = 1 := Field.mul_inv_cancel hp.j_ne
  have hs : stepScale inner j ≠ 0 := by
    cases inner <;> simp only [stepScale, reduceCtorEq, ↓reduceIte]
    · exact Ne.symm Field.zero_ne_one
    · grind
  have he : e ≠ 0 := nzDiv hs hp.regular
  have hd : e * d x j = stepScale inner j := Field.div_mul_cancel hp.regular
  have hl : lowerNeg x l = transfer inner j e := by
    rw [(lowering p).2.1, eq_comm, eqDiv hp.regular]
    change transfer inner j e * d x j = j - 1
    cases inner <;> simp only [transfer, stepScale, reduceCtorEq, ↓reduceIte] at hd ⊢ <;> grind
  refine ⟨he, ?_, hl, ((lowering p).2.2.trans (congrArg (j * ·) hl))⟩
  have h : j + j⁻¹ - k x = stepScale inner j / (j * e) := by
    rw [eqDiv (nzMul hp.j_ne he)]
    unfold d at hd
    grind
  grind

end Jones.Newton
#print axioms Jones.Newton.forward
#print axioms Jones.Newton.backward
#print axioms Jones.Newton.lowering
#print axioms Jones.Newton.monic
#print axioms Jones.Newton.symbols

namespace Jones.Newton
open Lean.Grind
variable {F : Type} [Field F]

/-- The Newton basis of equation (1), with a=cq. -/
def basis (q c x : F) : Nat → F
  | 0 => 1
  | n+1 => basis q c x n * (1-c*q^(n+1)*x) * (1-c*q^(n+1)*x⁻¹)

theorem reflection (q c x : F) (n : Nat) :
    basis q c x⁻¹ n = basis q c x n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [basis, basis, ih, Field.inv_inv]
    grind

/-- The reflected term equals the inverse shift, including at vanishing nodes. -/
theorem inverse_shift (q c x : F) (n : Nat) :
    basis q c (q*x⁻¹) n = basis q c (q⁻¹*x) n := by
  rw [← reflection q c (q*x⁻¹), Field.inv_mul, Field.inv_inv]

/-- Shift through the full product without dividing by the basis value.
This matters where P vanishes at the evaluation node. -/
theorem telescope {q : F} (hq : q ≠ 0) (c x : F) (n : Nat) :
    basis q c (q*x) (n+1) * (1-c*q*x) =
      basis q c x n * (1-c*x⁻¹) * (1-c*q^(n+1)*x) * (1-c*q^(n+2)*x) := by
  have h := Field.mul_inv_cancel hq
  induction n with
  | zero =>
    simp only [basis, Field.inv_mul]
    grind
  | succ n ih =>
    have h1 : 1-c*q^(n+1+1)*(q*x) = 1-c*q^(n+1+2)*x := by
      rw [Semiring.pow_succ _ (n+1+1)]
      grind
    have h2 : 1-c*q^(n+1+1)*(q*x)⁻¹ = 1-c*q^(n+1)*x⁻¹ := by
      rw [Semiring.pow_succ _ (n+1), Field.inv_mul]
      grind
    rw [basis, basis.eq_2 q c x, h1, h2]
    grind

theorem difference {q : F} (hq : q ≠ 0) (c x : F) (n : Nat) :
    (basis q c (q*x) (n+1) - basis q c x (n+1)) * (1-c*q*x) =
      basis q c x n * (1-c*q^(n+1)*x) * (1-q^(n+1)) * (c*q*x-c*x⁻¹) := by
  have h := telescope hq c x n
  rw [Semiring.pow_succ _ (n+1)] at h
  rw [basis.eq_2 q c x]
  grind

/-- Both lowering operators are regular under these three restrictions. -/
structure Regular (q c x : F) : Prop where
  nonzero : x ≠ 0
  sep : x - x⁻¹ ≠ 0
  pos : c*q*x - c*x⁻¹ ≠ 0
  neg : c*q*x⁻¹ - c*x ≠ 0

/-- One term b₀(x)(l−1) on an arbitrary function. -/
def term (q c x : F) (f : F → F) :=
  (1-c*q*x) / ((c*q*x-c*x⁻¹)*(x-x⁻¹)) * (f (q*x) - f x)

def poly (q c : F) (n : Nat) (x : F) := basis q c x n

private theorem term_eval {q c x : F} (hq : q ≠ 0)
    (h : c*q*x-c*x⁻¹ ≠ 0) (hx : x-x⁻¹ ≠ 0) (n : Nat) :
    term q c x (poly q c (n+1)) * (x-x⁻¹) =
      basis q c x n * (1-c*q^(n+1)*x) * (1-q^(n+1)) := by
  have hh := difference hq c x n
  unfold term poly
  rw [Field.div_mul, Field.div_mul, eq_comm, eqDiv (nzMul h hx)]
  rw [← Semiring.mul_assoc _ (c*q*x-c*x⁻¹), ← hh,
    CommSemiring.mul_comm _ (1-c*q*x)]

/-- Both q-difference identities for the Newton basis. The reflected term evaluates
the inverse shift by `inverse_shift` on each basis polynomial. -/
theorem lower_basis {q c x : F} (hq : q ≠ 0) (p : Regular q c x) (n : Nat) :
    let P := poly q c (n+1)
    x⁻¹ * term q c x P + x * term q c x⁻¹ P =
      -(1-q^(n+1)) * basis q c x n ∧
    term q c x P + term q c x⁻¹ P =
      -c*q^(n+1)*(1-q^(n+1)) * basis q c x n := by
  intro P
  have f := term_eval hq p.pos p.sep n
  have h := p.sep
  have g := term_eval (x:=x⁻¹) (c:=c) hq (by rw [Field.inv_inv]; exact p.neg)
    (by rw [Field.inv_inv]; grind) n
  rw [Field.inv_inv, reflection] at g
  have hx := Field.mul_inv_cancel p.nonzero
  have hi := Field.mul_inv_cancel h
  change term _ _ x P * _ = _ at f
  change term _ _ x⁻¹ P * _ = _ at g
  constructor <;> grind

theorem lower_constant (q c x : F) : term q c x (poly q c 0) = 0 := by
  simp only [term, poly, basis]
  grind

/-- Multiply by x+x⁻¹, with a nonzero leading factor c q^(n+1). -/
theorem multiply_basis {q c x : F} (hq : q ≠ 0) (hc : c ≠ 0) (hx : x ≠ 0) (n : Nat) :
    let u := c*q^(n+1)
    u ≠ 0 ∧ k x * basis q c x n =
      (u+u⁻¹) * basis q c x n - u⁻¹ * basis q c x (n+1) := by
  intro u
  have hu : u ≠ 0 := nzMul hc (fun e => hq (Field.of_pow_eq_zero q (n+1) e))
  have := Field.mul_inv_cancel hu
  have := Field.mul_inv_cancel hx
  refine ⟨hu, ?_⟩
  unfold k
  rw [basis.eq_2 q c x n]
  change _ = _ - u⁻¹ * (basis q c x n * (1-u*x) * (1-u*x⁻¹))
  grind

end Jones.Newton

#print axioms Jones.Newton.inverse_shift
#print axioms Jones.Newton.lower_basis
#print axioms Jones.Newton.lower_constant
#print axioms Jones.Newton.multiply_basis
