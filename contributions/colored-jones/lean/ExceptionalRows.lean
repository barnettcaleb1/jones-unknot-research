import Mathlib.Algebra.Ring.Equiv
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Abel

/-!
# Divided differences at the exceptional meridian

A row records its actual noncommutative operator and its value in a test
ring. The test ring can have nilpotents. We compare the vanishing of
*every* annihilator, including ones which need not be primitive.
The coefficient relation allows only regular scalars with their
specified reductions. It need not contain the whole operator field.
-/
namespace Jones.ExceptionalRows

structure Point (A : Type*) where
  k : A
  u : A
  v : A

section Surface
variable {S : Type*} [CommRing S]

def defect (p : Point S) := p.u ^ 2 - p.k * p.u * p.v + p.v ^ 2 + p.u - p.v
def fiber (r : ℕ) (p : Point S) : Prop := defect p = 0 ∧ (p.k + 2) ^ r = 0

def step (p : Point S) : Point S := ⟨p.k, -p.v, 1 + p.u - p.k * p.v⟩
def back (p : Point S) : Point S := ⟨p.k, p.v - 1 - p.k * p.u, -p.u⟩
def flip (p : Point S) : Point S := ⟨p.k, -p.v, -p.u⟩

theorem step_invert (p : Point S) : step (back p) = p ∧ back (step p) = p := by
  cases p
  simp only [step, back, Point.mk.injEq, true_and]
  constructor <;> constructor <;> ring

theorem step_fiber (r : ℕ) (p : Point S) : fiber r (step p) ↔ fiber r p := by
  have h : defect (step p) = defect p := by unfold defect step; dsimp; ring
  unfold fiber
  rw [h]
  rfl

theorem flip_fiber (r : ℕ) (p : Point S) :
    flip (flip p) = p ∧ (fiber r (flip p) ↔ fiber r p) := by
  have h : defect (flip p) = defect p := by unfold defect flip; dsimp; ring
  refine ⟨by cases p; simp [flip], ?_⟩
  unfold fiber
  rw [h]
  rfl

theorem parameter (p : Point S) (hk : p.k = -2) :
    (step p).u + (step p).v = p.u + p.v + 1 ∧
    (flip p).u + (flip p).v = -(p.u + p.v) := by
  simp only [step, flip, hk]
  constructor <;> ring

end Surface

variable {A S : Type*} [Ring A] [CommRing S]
variable (C : A → S → Prop) (d : Point A)

/-- Rows are generated in the operator ring before specialization. -/
inductive Row (p : Point S) : A → S → Prop where
  | scalar {x y} : C x y → Row p x y
  | one : Row p 1 1
  | k : Row p d.k p.k
  | u : Row p d.u p.u
  | v : Row p d.v p.v
  | add {x y a b} : Row p x a → Row p y b → Row p (x + y) (a + b)
  | sub {x y a b} : Row p x a → Row p y b → Row p (x - y) (a - b)
  | mul {x y a b} : Row p x a → Row p y b → Row p (x * y) (a * b)
  | neg {x a} : Row p x a → Row p (-x) (-a)

variable {C d}

/-- A change of operators including its inverse on the generating rows. -/
structure Lift (σ : A ≃+* A) (p q : Point S) (C : A → S → Prop) (d : Point A) : Prop where
  coeff : ∀ x y, C (σ x) y ↔ C x y
  k : Row C d p (σ d.k) q.k
  u : Row C d p (σ d.u) q.u
  v : Row C d p (σ d.v) q.v
  ik : Row C d q (σ.symm d.k) p.k
  iu : Row C d q (σ.symm d.u) p.u
  iv : Row C d q (σ.symm d.v) p.v

variable {σ : A ≃+* A} {p q : Point S}

theorem Lift.inv (h : Lift σ p q C d) : Lift σ.symm q p C d where
  coeff x y := by simpa using (h.coeff (σ.symm x) y).symm
  k := h.ik
  u := h.iu
  v := h.iv
  ik := h.k
  iu := h.u
  iv := h.v

theorem Lift.forward (h : Lift σ p q C d) {x y} (e : Row C d q x y) :
    Row C d p (σ x) y := by
  induction e with
  | scalar he => exact .scalar ((h.coeff _ _).mpr he)
  | one => rw [map_one]; exact .one
  | k => exact h.k
  | u => exact h.u
  | v => exact h.v
  | add _ _ ih ij => rw [map_add]; exact ih.add ij
  | sub _ _ ih ij => rw [map_sub]; exact ih.sub ij
  | mul _ _ ih ij => rw [map_mul]; exact ih.mul ij
  | neg _ ih => rw [map_neg]; exact ih.neg

/-- Use the annihilator in the ring of operators on sequence germs. -/
def forced (C : A → S → Prop) (d : Point A) (I : A → Prop) (p : Point S) : Prop :=
  ∀ x y, Row C d p x y → I x → y = 0

def depth (C : A → S → Prop) (d : Point A) (I : A → Prop) (r : ℕ) :=
  ∀ p, fiber r p → forced C d I p

variable {I I' : A → Prop}

theorem Lift.transfer (h : Lift σ p q C d) (e : ∀ x, I' x ↔ I (σ x)) :
    forced C d I p ↔ forced C d I' q := by
  constructor
  · intro test x y b hx
    exact test _ _ (h.forward b) ((e x).mp hx)
  · intro test x y b hx
    exact test _ _ (h.inv.forward b) ((e _).mpr (by simpa using hx))


/-- Regular coefficient data for the two conjugations. -/
structure Data (C : A → S → Prop) (d : Point A) (σ : A ≃+* A) (a b : A) : Prop where
  coeff : ∀ x y, C (σ x) y ↔ C x y
  regular : C a 1
  regularInv : C b 1
  inv : b * a = 1
  fixed : σ d.k = d.k
  first : σ d.u = -(a * d.v)

variable {a b : A}

theorem Data.backward (h : Data C d σ a b) :
    C (σ.symm b) 1 ∧ σ.symm d.k = d.k ∧ σ.symm d.v = -(σ.symm b * d.u) := by
  refine ⟨(h.coeff _ _).mp (by simpa using h.regularInv),
    σ.injective (by simp [h.fixed]), σ.injective ?_⟩
  simp only [map_neg, map_mul, RingEquiv.apply_symm_apply, h.first, mul_neg,
    ← mul_assoc, h.inv, one_mul, neg_neg]

theorem Data.twist (h : Data C d σ a b)
    (hv : σ d.v = a * (1 + d.u - d.k * d.v)) (z : Point S) :
    Lift σ z (step z) C d := by
  obtain ⟨hc, hk, hw⟩ := h.backward
  have hu : σ.symm d.u = σ.symm b * d.v - 1 - d.k * (σ.symm b * d.u) := by
    apply σ.injective
    simp only [RingEquiv.apply_symm_apply, map_sub, map_mul, map_one,
      hv, h.first, h.fixed, mul_neg, ← mul_assoc b a, h.inv, one_mul]
    abel
  refine ⟨h.coeff, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [h.fixed]; exact .k
  · rw [h.first]
    simpa [step] using ((Row.scalar (p := z) (d := d) h.regular).mul .v).neg
  · rw [hv]
    simpa [step] using (Row.scalar (p := z) (d := d) h.regular).mul
      ((Row.one.add .u).sub (Row.k.mul .v))
  · rw [hk]; exact .k
  · rw [hu]
    have hrow := (((Row.scalar (p := step z) (d := d) hc).mul .v).sub .one).sub
      (Row.k.mul ((Row.scalar hc).mul .u))
    have eq : 1 * (step z).v - 1 - (step z).k * (1 * (step z).u) = z.u := by
      simp only [step]; ring
    rwa [eq] at hrow
  · rw [hw]
    simpa [step] using ((Row.scalar (p := step z) (d := d) hc).mul .u).neg


theorem Data.mirror (h : Data C d σ a b)
    (hv : σ d.v = -(a * d.u)) (z : Point S) :
    Lift σ z (flip z) C d := by
  obtain ⟨hc, hk, hw⟩ := h.backward
  have hu : σ.symm d.u = -(σ.symm b * d.v) := by
    apply σ.injective
    simp only [map_neg, map_mul, RingEquiv.apply_symm_apply, hv, mul_neg,
      ← mul_assoc, h.inv, one_mul, neg_neg]
  refine ⟨h.coeff, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [h.fixed]; exact .k
  · rw [h.first]
    simpa [flip] using ((Row.scalar (p := z) (d := d) h.regular).mul .v).neg
  · rw [hv]
    simpa [flip] using ((Row.scalar (p := z) (d := d) h.regular).mul .u).neg
  · rw [hk]; exact .k
  · rw [hu]
    simpa [flip] using ((Row.scalar (p := flip z) (d := d) hc).mul .v).neg
  · rw [hw]
    simpa [flip] using ((Row.scalar (p := flip z) (d := d) hc).mul .u).neg

/-- Any order of vanishing tested on the thickened fiber is preserved.
Use the coordinate ring modulo (k+2)^r and its universal triple. -/
theorem twist_depth (h : Data C d σ a b)
    (hv : σ d.v = a * (1 + d.u - d.k * d.v))
    (e : ∀ x, I' x ↔ I (σ x)) (r : ℕ) :
    depth C d I r ↔ depth C d I' r := by
  constructor
  · intro hf z hz
    have hz' := (step_fiber r (back z)).mp (by rwa [(step_invert z).1])
    have r' := ((h.twist hv (back z)).transfer e).mp (hf _ hz')
    rwa [(step_invert z).1] at r'
  · intro hf z hz
    exact ((h.twist hv z).transfer e).mpr (hf _ ((step_fiber r z).mpr hz))

theorem mirror_depth (h : Data C d σ a b)
    (hv : σ d.v = -(a * d.u)) (e : ∀ x, I' x ↔ I (σ x)) (r : ℕ) :
    depth C d I r ↔ depth C d I' r := by
  constructor
  · intro hf z hz
    have r' := ((h.mirror hv (flip z)).transfer e).mp (hf _ ((flip_fiber r z).2.mpr hz))
    rwa [(flip_fiber r z).1] at r'
  · intro hf z hz
    exact ((h.mirror hv z).transfer e).mpr (hf _ ((flip_fiber r z).2.mpr hz))

#print axioms step_invert
#print axioms step_fiber
#print axioms parameter
#print axioms Lift.transfer
#print axioms twist_depth
#print axioms mirror_depth
end Jones.ExceptionalRows
