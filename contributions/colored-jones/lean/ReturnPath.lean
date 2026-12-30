import Mathlib.NumberTheory.Padics.PadicVal.Basic
import Mathlib.Logic.Relation
import Mathlib.Order.WellFounded
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity

/-!
# Changing the exterior on a path of determinant-one knots

Sample the signature-corrected difference at t = -1/(k+2). The inputs
are its zero test and the row formula, the signature, rank and prime
properties on each row through the unknot, and prime extraction.
Adjacency never tests the polynomial. Rows may overlap arbitrarily.
-/
namespace Jones.ReturnPath

structure System (K I : Type) where
  u : K
  prime : K → Prop
  one : K → Prop
  sig : K → ℤ
  defect : K → ℕ → ℚ
  rank : K → ℕ
  fill : I → ℤ → K
  rate : I → ℕ
  coeff : I → ℕ → ℚ
  sigU : sig u = 0
  rankU : rank u = 0
  origin : ∀ i, fill i 0 = u
  zero : ∀ x, (∀ k, defect x k = 0) ↔ (sig x = 0 ∧ one x)
  sigRow : ∀ i (n m : ℤ), n.natAbs % 2 = m.natAbs % 2 → sig (fill i n) = sig (fill i m)
  response : ∀ i n k, defect (fill i n) k = (((k : ℚ) + 2) ^ n - 1) * coeff i k
  rankRow : ∀ i n, rank (fill i n) = n.natAbs * rate i
  positive : ∀ i n, fill i n ≠ u → 0 < rate i
  primes : ∀ i n, fill i n ≠ u → prime (fill i n)
  factor : ∀ x, x ≠ u → one x → ∃ y, y ≠ u ∧ prime y ∧ one y

namespace System
variable {K I : Type} (S : System K I)

def edge (x y : K) := ∃ i n m,
  S.fill i n = x ∧ S.fill i m = y ∧ n.natAbs % 2 = m.natAbs % 2

def flat (i : I) := 0 < S.rate i ∧ ∀ k, S.coeff i k = 0

def layer (b : ℕ) (x : K) := x ≠ S.u ∧ (S.sig x = 0 ∧ S.one x) ∧
  padicValNat 2 (S.rank x) = b

theorem signature {x y} (path : Relation.ReflTransGen S.edge x y) :
    S.sig x = S.sig y := by
  induction path with
  | refl => rfl
  | tail _ step ih =>
    obtain ⟨i, n, m, h, rfl, hp⟩ := step
    rw [ih, ← h, S.sigRow i n m hp]

theorem flat_of_hit {i n} (different : S.fill i n ≠ S.u)
    (hit : S.sig (S.fill i n) = 0 ∧ S.one (S.fill i n)) :
    S.flat i := by
  have hn : n ≠ 0 := by
    rintro rfl
    exact different (S.origin i)
  refine ⟨S.positive i n different, fun k => ?_⟩
  have hh := (S.zero _).mpr hit k
  rw [S.response, mul_eq_zero] at hh
  apply hh.resolve_left
  intro h
  have he := sub_eq_zero.mp h
  have hp : 0 < (k : ℚ) + 2 := by positivity
  have hg : (k : ℚ) + 2 ≠ 1 := by
    have h0 : 0 ≤ (k : ℚ) := by positivity
    exact ne_of_gt (by
      calc
        (1 : ℚ) < 2 := by norm_num
        _ ≤ (k : ℚ) + 2 := le_add_of_nonneg_left h0)
  exact hn ((zpow_right_inj₀ hp hg).mp (by rw [he, zpow_zero]))

theorem hit {i} (f : S.flat i) (n : ℤ) :
    S.sig (S.fill i n) = 0 ∧ S.one (S.fill i n) := by
  apply (S.zero _).mp
  intro k
  rw [S.response, f.2 k, mul_zero]

theorem off_origin {i} (f : S.flat i) {n : ℤ} (hn : n.natAbs ≠ 0) :
    S.fill i n ≠ S.u := by
  intro h
  have hr := S.rankRow i n
  rw [h, S.rankU] at hr
  exact (Nat.mul_ne_zero hn f.1.ne') hr.symm

theorem member {i} (f : S.flat i) {n : ℤ} (odd : n.natAbs % 2 = 1) :
    S.layer (padicValNat 2 (S.rate i)) (S.fill i n) ∧ S.prime (S.fill i n) := by
  have hn : n.natAbs ≠ 0 := by omega
  have nz := S.off_origin (n := n) f hn
  refine ⟨⟨nz, S.hit f n, ?_⟩, S.primes i n nz⟩
  have hv : padicValNat 2 n.natAbs = 0 := by
    by_contra h
    have hd := (dvd_iff_padicValNat_ne_zero hn).mpr h
    omega
  rw [S.rankRow, padicValNat.mul hn f.1.ne', hv, zero_add]

theorem exit_index {b} (least : ∀ j, S.flat j → b ≤ padicValNat 2 (S.rate j))
    {i n} (x : S.layer b (S.fill i n)) :
    S.flat i ∧ n.natAbs % 2 = 1 ∧ padicValNat 2 (S.rate i) = b := by
  obtain ⟨nz, ok, hr⟩ := x
  have f := S.flat_of_hit nz ok
  have hn : n.natAbs ≠ 0 := by
    intro z
    have : n = 0 := by omega
    exact nz (this ▸ S.origin i)
  rw [S.rankRow, padicValNat.mul hn f.1.ne'] at hr
  have lo := least i f
  have hz : padicValNat 2 n.natAbs = 0 := by omega
  have nd : ¬ 2 ∣ n.natAbs := fun h => (dvd_iff_padicValNat_ne_zero hn).mp h hz
  exact ⟨f, by omega, by omega⟩

theorem trapped {i} (f : S.flat i)
    (least : ∀ j, S.flat j → padicValNat 2 (S.rate i) ≤ padicValNat 2 (S.rate j))
    {x} (path : Relation.ReflTransGen S.edge (S.fill i 1) x) :
    S.layer (padicValNat 2 (S.rate i)) x ∧ S.prime x := by
  induction path with
  | refl => exact S.member f (by decide)
  | tail _ step ih =>
    obtain ⟨j, n, m, h, rfl, par⟩ := step
    have l := ih.1
    rw [← h] at l
    obtain ⟨g, odd, val⟩ := S.exit_index least l
    rw [← val]
    exact S.member g (par.symm.trans odd)

theorem distance {i} (f : S.flat i)
    (least : ∀ j, S.flat j → S.rate i ≤ S.rate j)
    {n : ℤ} (hn : n ≠ 0) {j m} (same : S.fill j m = S.fill i n) :
    m.natAbs ≤ n.natAbs := by
  have rankEq := congrArg S.rank same
  rw [S.rankRow, S.rankRow] at rankEq
  have nz : S.fill j m ≠ S.u := by
    rw [same]
    exact S.off_origin f (Int.natAbs_pos.mpr hn).ne'
  have g := S.flat_of_hit nz (by rw [same]; exact S.hit f n)
  exact Nat.le_of_mul_le_mul_right
    ((Nat.mul_le_mul_left _ (least j g)).trans rankEq.le) f.1

theorem criterion :
    (∀ x, S.one x → x = S.u) ↔
    (∀ x, S.prime x → S.one x → Relation.ReflTransGen S.edge x S.u) := by
  classical
  constructor
  · intro all x _ h
    rw [all x h]
  · intro access x h
    by_contra hx
    obtain ⟨y, hy, py, vy⟩ := S.factor x hx h
    have path := access y py vy
    have sy := (S.signature path).trans S.sigU
    have has : ∃ b, ∃ i, S.flat i ∧ padicValNat 2 (S.rate i) = b := by
      obtain ⟨_, ⟨i, n, _, eq, _⟩, _⟩ :=
        (Relation.ReflTransGen.cases_head path).resolve_left hy
      refine ⟨_, i, S.flat_of_hit (n := n) ?_ ?_, rfl⟩
      · rwa [eq]
      · rw [eq]
        exact ⟨sy, vy⟩
    obtain ⟨i, f, hb⟩ := Nat.find_spec has
    have least : ∀ j, S.flat j → padicValNat 2 (S.rate i) ≤ padicValNat 2 (S.rate j) := by
      intro j g
      rw [hb]
      exact Nat.find_min' has ⟨j, g, rfl⟩
    obtain ⟨l, p⟩ := S.trapped f least .refl
    exact (S.trapped f least (access _ p l.2.1.2)).1.1 rfl
end System
end Jones.ReturnPath

#print axioms Jones.ReturnPath.System.signature
#print axioms Jones.ReturnPath.System.flat_of_hit
#print axioms Jones.ReturnPath.System.hit
#print axioms Jones.ReturnPath.System.off_origin
#print axioms Jones.ReturnPath.System.member
#print axioms Jones.ReturnPath.System.exit_index
#print axioms Jones.ReturnPath.System.trapped
#print axioms Jones.ReturnPath.System.distance
#print axioms Jones.ReturnPath.System.criterion
