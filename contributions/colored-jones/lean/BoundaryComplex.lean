import Mathlib.Tactic.NoncommRing
import Mathlib.Tactic.Ring

/-!
A chain reduction for the filtration by boundary subspaces.
All operators act in one ring. The summands of the smaller complex are
represented by the image of e. The grading predicate in the last part
means a map has image in the strictly positive degrees of a defect grading.
-/
namespace Jones.BoundaryComplex

variable {A : Type*} [Ring A]

structure Split (d b h e l r : A) : Prop where
  dd : d*d=0
  bb : b*b=0
  db : d*b+b*d=0
  ee : e*e=e
  de : d*e=0
  ed : e*d=0
  hh : h*h=0
  he : h*e=0
  eh : e*h=0
  hom : d*h+h*d=1-e
  left : l*(1+h*b)=1
  left' : (1+h*b)*l=1
  right : r*(1+b*h)=1
  right' : (1+b*h)*r=1

variable {d b h e l r : A} (c : Split d b h e l r)
include c
theorem total : (d+b)*(d+b)=0 := by
  calc
    _ = d*d+(d*b+b*d)+b*b := by noncomm_ring
    _ = 0 := by rw [c.dd,c.db,c.bb]; simp

theorem intertwine : b*l=r*b ∧ l*h=h*r := by
  constructor
  · calc
      _ = r*(1+b*h)*(b*l) := by rw [c.right,one_mul]
      _ = r*b*((1+h*b)*l) := by noncomm_ring
      _ = r*b := by rw [c.left',mul_one]
  · calc
      _ = l*h*((1+b*h)*r) := by rw [c.right',mul_one]
      _ = l*(1+h*b)*(h*r) := by noncomm_ring
      _ = h*r := by rw [c.left,one_mul]

theorem incl :
    (d+b)*(l*e) = (l*e)*(e*b*l*e) := by
  have a : (1+h*b)*(d+b)=d*(1+h*b)+e*b := by
    calc
      _ = d*(1+h*b)+b-(d*h+h*d)*b+h*(d*b+b*d)+h*(b*b) := by noncomm_ring
      _ = _ := by rw [c.hom,c.db,c.bb]; noncomm_ring
  calc
    _ = l*(1+h*b)*((d+b)*(l*e)) := by rw [c.left,one_mul]
    _ = l*((1+h*b)*(d+b))*(l*e) := by noncomm_ring
    _ = l*d*((1+h*b)*l)*e + l*e*b*l*e := by rw [a]; noncomm_ring
    _ = l*(d*e)+l*e*b*l*e := by rw [c.left']; noncomm_ring
    _ = l*(e*e)*b*l*e := by rw [c.de,c.ee]; simp
    _ = _ := by noncomm_ring

theorem proj :
    (e*r)*(d+b) = (e*b*l*e)*(e*r) := by
  have a : (d+b)*(1+b*h)=(1+b*h)*d+b*e := by
    calc
      _ = (1+b*h)*d+b-b*(d*h+h*d)+(d*b+b*d)*h+(b*b)*h := by noncomm_ring
      _ = _ := by rw [c.hom,c.db,c.bb]; noncomm_ring
  calc
    _ = e*r*(d+b)*((1+b*h)*r) := by rw [c.right',mul_one]
    _ = e*r*((d+b)*(1+b*h))*r := by noncomm_ring
    _ = e*(r*(1+b*h))*d*r + e*(r*b)*e*r := by rw [a]; noncomm_ring
    _ = e*(b*l)*(e*e)*r := by rw [c.right,← (intertwine c).1,c.ee, mul_one,c.ed]; simp
    _ = _ := by noncomm_ring

theorem auxLeft : l*e=e-h*b*(l*e) := by
  have a : (1+h*b)*(l*e)=e := by rw [← mul_assoc,c.left',one_mul]
  exact eq_sub_of_add_eq (by rw [add_mul,one_mul] at a; exact a)

theorem retract : (e*r)*(l*e)=e := by
  have a : (e*r)*(1+b*h)=e := by rw [mul_assoc,c.right,mul_one]
  have a' : e*r=e-(e*r)*b*h := by
    rw [mul_add,mul_one,← mul_assoc (e*r) b h] at a
    exact eq_sub_of_add_eq a
  have x : (e*r)*e=e := by
    calc
      _ = (e-(e*r)*b*h)*e := congrArg (· * e) a'
      _ = _ := by rw [sub_mul,c.ee,mul_assoc _ h e,c.he]; simp
  have y : (e*r)*h=0 := by
    calc
      _ = (e-(e*r)*b*h)*h := congrArg (· * h) a'
      _ = _ := by rw [sub_mul,c.eh,mul_assoc _ h h,c.hh]; simp
  rw [auxLeft c,mul_sub,x,← mul_assoc (e*r),← mul_assoc (e*r),y]; simp

theorem homotopy :
    (d+b)*(l*h)+(l*h)*(d+b)=1-(l*e)*(e*r) := by
  have a : (1+h*b)*(d+b)*h+h*(d+b)*(1+b*h)=(1+h*b)*(1+b*h)-e := by
    calc
      _ = d*h+h*d + b*h+h*b+h*(d*b+b*d)*h+h*(b*b)*h+h*(b*b)*h := by
        noncomm_ring
      _ = (1+h*b)*(1+b*h)-e+h*(b*b)*h := by rw [c.hom,c.db]; noncomm_ring
      _ = _ := by rw [c.bb]; simp
  calc
    _ = (d+b)*(h*r)+(l*h)*(d+b) := by rw [(intertwine c).2]
    _ = l*(1+h*b)*((d+b)*(h*r))+(l*h)*(d+b)*((1+b*h)*r) := by
      rw [c.left,c.right',one_mul,mul_one]
    _ = l*((1+h*b)*(d+b)*h+h*(d+b)*(1+b*h))*r := by noncomm_ring
    _ = (l*(1+h*b))*((1+b*h)*r)-l*e*r := by rw [a]; noncomm_ring
    _ = 1-l*(e*e)*r := by rw [c.left,c.right',one_mul,c.ee]
    _ = _ := by noncomm_ring

theorem transferred : (e*b*l*e)*(e*b*l*e)=0 := by
  have a : (e*r)*((d+b)*(l*e))=e*b*l*e := by
    rw [incl c,← mul_assoc,retract c,← mul_assoc,← mul_assoc,← mul_assoc,c.ee]
  calc
    _ = ((e*r)*((d+b)*(l*e)))*(e*b*l*e) := by rw [a]
    _ = (e*r)*((d+b)*((l*e)*(e*b*l*e))) := by noncomm_ring
    _ = (e*r)*(((d+b)*(d+b))*(l*e)) := by rw [← incl c]; noncomm_ring
    _ = 0 := by rw [total c]; simp


/-- The true extra terms have strictly positive defect. In the application
this defect is boundary dimension minus cohomological height plus a fixed
quantum shift. The inverse is a finite polynomial by the boundary filtration. -/
theorem collapse (P : A → Prop) (zero : P 0) (sub : ∀ x y, P x → P y → P (x-y))
    (start : P (h*b*e)) (step : ∀ x, P x → P (h*b*x)) (kill : ∀ x, P x → e*b*x=0)
    (nil : ∃ n : Nat, (h*b)^n=0) :
    e*b*l*e=e*b*e := by
  have prop : ∀ n : Nat, (h*b)^n*(l*e)=0 → P (h*b*(l*e)) := by
    intro n
    cases n with
    | zero =>
      intro a
      rw [pow_zero,one_mul] at a
      rw [a,mul_zero]; exact zero
    | succ n =>
      intro a
      have pure : ∀ i : Nat, P ((h*b)^(i+1)*e) := by
        intro i
        induction i with
        | zero => simpa using start
        | succ i hi =>
          rw [pow_succ',mul_assoc]; exact step _ hi
      have bnd : ∀ j : Nat, j≤n → P ((h*b)^(n+1-j)*(l*e)) := by
        intro j
        induction j with
        | zero => intro _; simpa [a] using zero
        | succ j hj =>
          intro le
          have prev := hj (by omega)
          have up := pure (n-(j+1))
          have e1 : n+1-(j+1)=n-(j+1)+1 := by omega
          have e2 : n+1-j=n+1-(j+1)+1 := by omega
          rw [e2,pow_succ,mul_assoc] at prev
          rw [auxLeft c,mul_sub]
          apply sub
          · rw [e1]; exact up
          · exact prev
      simpa using bnd n le_rfl
  obtain ⟨n,hn⟩ := nil
  have z := kill _ (prop n (by rw [hn,zero_mul]))
  rw [mul_assoc (e*b),auxLeft c,mul_sub,z,sub_zero]

theorem adjacent (P : A → Prop) (zero : P 0) (sub : ∀ x y, P x → P y → P (x-y))
    (start : P (h*b*e)) (step : ∀ x, P x → P (h*b*x)) (kill : ∀ x, P x → e*b*x=0)
    (nil : ∃ n : Nat, (h*b)^n=0) :
    (e*b*e)*(e*b*e)=0 ∧
    (d+b)*(l*e)=(l*e)*(e*b*e) ∧ (e*r)*(d+b)=(e*b*e)*(e*r) ∧
    (e*r)*(l*e)=e ∧ (d+b)*(l*h)+(l*h)*(d+b)=1-(l*e)*(e*r) := by
  rw [← collapse c P zero sub start step kill nil]
  exact ⟨transferred c,incl c,proj c,retract c,homotopy c⟩

omit c in
theorem twoShifts (r w d f v n : Int) :
    let h := r-w
    let g := n-r-f-v
    let i := f+h-w+2*d-v
    (g + 2*w - 2*d = n-2*v-i) ∧
    (2*i+g+2*w-2*d = n-r+f+2*h-3*v+2*d) := by
  dsimp
  constructor <;> ring

omit c in
theorem splitDefects (r w p q t x y z : Int)
    (rk : t = x+z) :
    let j := r-w-(x-y)
    let k := q-x
    let m := w-y-z
    let n := p-z
    r-t = m+j ∧ (p+q)-t = n+k := by
  dsimp
  rw [rk]
  constructor <;> ring

end Jones.BoundaryComplex

#print axioms Jones.BoundaryComplex.total
#print axioms Jones.BoundaryComplex.intertwine
#print axioms Jones.BoundaryComplex.incl
#print axioms Jones.BoundaryComplex.proj
#print axioms Jones.BoundaryComplex.auxLeft
#print axioms Jones.BoundaryComplex.retract
#print axioms Jones.BoundaryComplex.homotopy
#print axioms Jones.BoundaryComplex.transferred
#print axioms Jones.BoundaryComplex.collapse
#print axioms Jones.BoundaryComplex.adjacent
#print axioms Jones.BoundaryComplex.twoShifts
#print axioms Jones.BoundaryComplex.splitDefects
