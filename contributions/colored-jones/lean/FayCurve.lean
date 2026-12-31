import Mathlib.LinearAlgebra.Span.Defs
import Mathlib.Algebra.Algebra.Basic
import Mathlib.Tactic.Ring

/-! The algebra in the reconstruction of a cubic from scalar exchange.
The parameter algebra may be a field of formal meromorphic functions.
The expansion of the Fay identity supplies the column rule. -/
namespace Jones.FayCurve

section Product
variable {k R A : Type*} [Field k] [CommRing R] [Algebra k R] [AddCommMonoid A]

/-- Columns indexed from zero, including the original translate. -/
def cols (k : Type*) [Field k] [Algebra k R]
    (C : A → ℕ → R) (s : A) (d : ℕ) : Submodule k R :=
  Submodule.span k {z | ∃ i < d, C s i = z}

omit [AddCommMonoid A] in
theorem column {C : A → ℕ → R} (s : A) {i d : ℕ} (hi : i < d) :
    C s i ∈ cols k C s d :=
  Submodule.subset_span ⟨i, hi, rfl⟩

/-- Partial fractions for one column times a kernel. The coefficients
in the lower columns are the two regular parts in formula (5). -/
theorem step {C : A → ℕ → R} {a b : A} {d : ℕ}
    (rule : ∀ i < d, ∃ v : k, ∃ u : ℕ → k,
      C a i * C b 0 = - C (a+b) (i+1) + v • C (a+b) 0 +
        ∑ j ∈ Finset.range (i+1), u j • C (a+b) j)
    {f : R} (hf : f ∈ cols k C a d) :
    f * C b 0 ∈ cols k C (a+b) (d+1) := by
  let S := cols k C (a+b) (d+1)
  change _ ∈ Submodule.span k _ at hf
  induction hf using Submodule.span_induction with
  | mem z hz =>
    obtain ⟨i, hi, rfl⟩ := hz
    obtain ⟨v, u, hv⟩ := rule i hi
    rw [hv]
    refine S.add_mem (S.add_mem (S.neg_mem (column _ (by omega)))
       (S.smul_mem v (column _ (by omega)))) ?_
    apply S.sum_mem
    intro j hj
    have : j < i+1 := Finset.mem_range.mp hj
    exact S.smul_mem _ (column _ (by omega))
  | zero => rw [zero_mul]; exact S.zero_mem
  | add x y _ _ hx hy => rw [add_mul]; exact S.add_mem hx hy
  | smul c x _ hx => rw [smul_mul_assoc]; exact S.smul_mem c hx

/-- The parameter may change at each stage. Only the partial sums
encountered in the product have to be admissible. -/
theorem products (C : A → ℕ → R) (a : ℕ → A)
    (s : ℕ → A) (f : ℕ → R)
    (base : f 0 = C (s 0) 0)
    (recS : ∀ n, s (n+1) = s n + a n)
    (recF : ∀ n, f (n+1) = f n * C (a n) 0)
    (rule : ∀ n, ∀ i < n+1, ∃ v : k, ∃ u : ℕ → k,
      C (s n) i * C (a n) 0 = - C (s n+a n) (i+1) + v • C (s n+a n) 0 +
        ∑ j ∈ Finset.range (i+1), u j • C (s n+a n) j) (n : ℕ) :
    f n ∈ cols k C (s n) (n+1) := by
  induction n with
  | zero => rw [base]; exact column _ (by decide)
  | succ i ih => rw [recS, recF]; exact step (rule i) ih

end Product

section Zero
variable {k : Type*} [Field k]

theorem eliminate {f g l r x y d : k}
    (hd : d ≠ 0) (h1 : l*y= -(g*r)) (h2 : -(f*r)=d) (h3 : l*x=d) :
    f*y=g*x := by
  apply mul_left_cancel₀ hd
  calc
    d*(f*y) = x*f*(l*y) := by rw [←h3]; ring
    _ = -(f*r)*(g*x) := by rw [h1]; ring
    _ = d*(g*x) := by rw [h2]

theorem triple {a b c d : k} (t : a*b*c=1) (u : d*c=1) : a*b=d := by
  have hc : c ≠ 0 := by intro h; rw [h, mul_zero] at u; exact zero_ne_one u
  exact mul_right_cancel₀ hc (t.trans u.symm)

theorem secondSlot {a b c d e : k} (ha : a ≠ 0) (h : a*b=c*d)
    (mul : c=a*e) : b=e*d := by
  apply mul_left_cancel₀ ha
  rw [h, mul, mul_assoc]

theorem binarySingular {r s t x y : k} (two : (2:k)=0)
    (hx : x^2=s) (hy : y^2=x^3+r*x^2+s*x+t) :
    (y^2-(x^3+r*x^2+s*x+t)=0) ∧ 3*x^2+2*r*x+s=0 ∧ 2*y=0 := by
  refine ⟨sub_eq_zero.mpr hy, ?_, by rw [two, zero_mul]⟩
  calc
    _ = 2*(x^2+r*x) + (x^2+s) := by ring
    _ = 0 := by rw [two, zero_mul, zero_add, hx, ← two_mul, two, zero_mul]

end Zero
end Jones.FayCurve

#print axioms Jones.FayCurve.column
#print axioms Jones.FayCurve.step
#print axioms Jones.FayCurve.products
#print axioms Jones.FayCurve.eliminate
#print axioms Jones.FayCurve.triple
#print axioms Jones.FayCurve.secondSlot
#print axioms Jones.FayCurve.binarySingular
