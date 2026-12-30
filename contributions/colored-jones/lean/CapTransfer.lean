import Mathlib.Algebra.Module.LinearMap.Prod

/-!
# Two-periodic cap transfer

Work over a commutative coefficient ring, allowing Laurent parameters.
Eliminate the invertible block from the middle to the last summand of
each of two successive maps. Both differentials, both inclusions,
both projections and the homotopies use the same three summands.
-/

namespace Jones.CapTransfer
variable {R V W : Type*} [CommRing R] [AddCommGroup V] [Module R V]
  [AddCommGroup W] [Module R W]

abbrev Space (V W : Type*) := V × W × W

def base : V →ₗ[R] Space V W where
  toFun v := (v,0,0)
  map_add' := by simp
  map_smul' := by simp

def first : Space V W →ₗ[R] V where
  toFun x := x.1
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

/-- A chosen inverse for the block in row three and column two. -/
structure Pivot (f : Space V W →ₗ[R] Space V W) where
  inv : W →ₗ[R] W
  left : ∀ w, inv (f (0,w,0)).2.2 = w
  right : ∀ w, (f (0,inv w,0)).2.2 = w

namespace Pivot

variable {f g : Space V W →ₗ[R] Space V W}
  (p : Pivot f) (q : Pivot g)

def hom : Space V W →ₗ[R] Space V W where
  toFun x := (0,p.inv x.2.2,0)
  map_add' := by simp
  map_smul' := by simp

def incl : V →ₗ[R] Space V W := base - p.hom.comp (f.comp base)

def proj : Space V W →ₗ[R] V :=
  first.comp (LinearMap.id - f.comp p.hom)

def transfer : V →ₗ[R] V := first.comp (f.comp p.incl)

theorem proj_incl (v : V) : q.proj (p.incl v) = v := by
  change ((v,0,0) - (0,p.inv (f (v,0,0)).2.2,0) - g (0,q.inv (0-0),0)).1 = v
  simp
  exact congrArg Prod.fst (map_zero g)

private theorem third (x : Space V W) :
    (x - f (p.hom x)).2.2 = 0 := by
  change x.2.2 - (f (0, p.inv x.2.2, 0)).2.2 = 0
  rw [p.right, sub_self]

private theorem clean (x : Space V W) (hx : x.2.2 = 0) :
    x - p.hom (f x) = p.incl x.1 := by
  have fx : f x = f (x.1, 0, 0) + f (0, x.2.1, 0) := by
    rw [← map_add]
    congr 1
    ext <;> simp [hx]
  change x - (0, p.inv (f x).2.2, 0) =
      (x.1,0,0) - (0,p.inv (f (x.1,0,0)).2.2,0)
  rw [fx]
  ext <;> simp [p.left, hx]

theorem inclusion (hgf : ∀ x, g (f x) = 0) (v : V) :
    f (p.incl v) = q.incl (p.transfer v) := by
  have hz : (f (p.incl v)).2.2 = 0 := by
    change (f (base v - p.hom (f (base v)))).2.2 = 0
    rw [map_sub]
    exact p.third _
  have a := q.clean _ hz
  rw [hgf, map_zero, sub_zero] at a
  exact a

theorem homotopy (hgf : ∀ x, g (f x) = 0) (x : Space V W) :
    x - f (p.hom x) - q.hom (g x) = q.incl (p.proj x) := by
  have h := q.clean _ (p.third x)
  rw [map_sub, hgf, sub_zero] at h
  exact h

theorem projection (hfg : ∀ x, f (g x) = 0) (x : Space V W) :
    p.proj (f x) = p.transfer (q.proj x) := by
  change (f x - f (p.hom (f x))).1 = (f (p.incl (q.proj x))).1
  rw [← q.homotopy p hfg, map_sub, map_sub, hfg, sub_zero]

theorem consecutive (hgf : ∀ x, g (f x) = 0) (v : V) :
    q.transfer (p.transfer v) = 0 := by
  change (g (q.incl (p.transfer v))).1 = 0
  rw [← p.inclusion q hgf, hgf]
  rfl

end Pivot

variable {X : Type*} [AddCommGroup X] [Module R X] {u z t s : R}

theorem remove_curvature (d b : X →ₗ[R] X)
    (dd : ∀ x, d (d x) = u • b x) (db : ∀ x, d (b x) = b (d x))
    (bb : ∀ x, b (b x) = (-(2*z)) • b x)
    (eq : 2*z = -(u*(t*t))) (st : s*t = 1) (x : X) :
    (d + s • b) ((d - s • b) x) = 0 := by
  have h : (s*s)*(-(2*z)) = u := by
    rw [eq, neg_neg, mul_left_comm, mul_mul_mul_comm s s, st, one_mul, mul_one]
  change d (d x - s • b x) + s • b (d x - s • b x) = 0
  rw [map_sub, map_sub, dd, map_smul, db, map_smul, bb, smul_sub,
      smul_smul s s, smul_smul (s*s), h, sub_add_sub_cancel, sub_self]

section Specialize

variable {f : Space V W →ₗ[R] Space V W} {B : W →ₗ[R] W}

/-- Specify an inverse of 1-tB on both sides. -/
structure Resolvent (B : W →ₗ[R] W) (t : R) where
  inv : W →ₗ[R] W
  left : ∀ w, inv (w - t • B w) = w
  right : ∀ w, inv w - t • B (inv w) = w

/-- Geometric sum with n terms, over the original coefficient ring. -/
def geom (B : W →ₗ[R] W) (t : R) : ℕ → (W →ₗ[R] W)
  | 0 => 0
  | n+1 => LinearMap.id + t • B.comp (geom B t n)

theorem telescope (B : W →ₗ[R] W) (t : R) (n : ℕ) (x : W) :
    geom B t n x - t • B (geom B t n x) = x - t^n • B^[n] x := by
  induction n with
  | zero => simp [geom]
  | succ n ih =>
    have h := congrArg (fun y => t • B y) ih
    change t • B (_ - _) = t • B (_ - _) at h
    rw [map_sub, map_sub, smul_sub, smul_sub, map_smul B (t^n), smul_smul t (t^n),
      ← pow_succ', ← Function.iterate_succ_apply' B n x] at h
    change x + t • B (geom B t n x) - t • B (x + t • B (geom B t n x)) = _
    rw [map_add, smul_add, add_sub_assoc, add_comm (t • B x),
        ← sub_sub, h, sub_right_comm, sub_self, zero_sub, ← sub_eq_add_neg]

theorem geom_comm (B : W →ₗ[R] W) (t : R) (n : ℕ) (x : W) :
    geom B t n (B x) = B (geom B t n x) := by
  induction n with
  | zero => simp [geom]
  | succ n ih =>
    change B x + t • B (geom B t n (B x)) = B (x + t • B (geom B t n x))
    rw [ih, map_add, map_smul]

def of_nilpotent (B : W →ₗ[R] W) (t : R) (n : ℕ) (hn : ∀ w, B^[n] w = 0) :
    Resolvent B t where
  inv := geom B t n
  left w := by
    rw [map_sub, map_smul, geom_comm, telescope, hn, smul_zero, sub_zero]
  right w := by
    rw [telescope, hn, smul_zero, sub_zero]

def Resolvent.pivot (j : Resolvent B t)
    (st : s*t = 1) (block : ∀ w, (f (0,w,0)).2.2 = B w - s • w) :
    Pivot f where
  inv := (-t) • j.inv
  left w := by
    change (-t) • j.inv (f (0,w,0)).2.2 = w
    rw [block, ← map_smul, neg_smul, smul_sub, smul_smul, mul_comm t s, st,
      one_smul, neg_sub, j.left]
  right w := by
    change (f (0,(-t) • j.inv w,0)).2.2 = w
    rw [block, map_smul, smul_smul, mul_neg, st, neg_one_smul, neg_smul,
      sub_neg_eq_add, add_comm, ← sub_eq_add_neg, j.right]

def reduced (D : V →ₗ[R] V) (N : W →ₗ[R] V) (M : V →ₗ[R] W) (j : Resolvent B t) :
    V →ₗ[R] V := D + t • N.comp (j.inv.comp M)

theorem reduced_eq (j : Resolvent B t) (st : s*t = 1)
    (block : ∀ w, (f (0,w,0)).2.2 = B w - s • w)
    (D : V →ₗ[R] V) (N : W →ₗ[R] V) (M : V →ₗ[R] W)
    (row : ∀ v w, (f (v,w,0)).1 = D v + N w)
    (col : ∀ v, (f (v,0,0)).2.2 = M v) :
    reduced D N M j = (j.pivot st block).transfer := by
  ext v
  change D v + t • N (j.inv (M v)) =
    (f ((v,0,0) - (0,(-t) • j.inv (f (v,0,0)).2.2,0))).1
  rw [col, Prod.mk_sub_mk, Prod.mk_sub_mk, sub_zero, sub_zero, zero_sub, neg_smul,
      neg_neg, row, map_smul]

/-- The only rows and columns of the cap needed to identify the
transferred map. There is no condition here on its middle row. -/
structure Blocks (d b : Space V W →ₗ[R] Space V W)
    (D : V →ₗ[R] V) (N : W →ₗ[R] V) (M : V →ₗ[R] W) (B : W →ₗ[R] W) : Prop where
  dot : ∀ v w, b (v,w,0) = (0,0,w)
  row : ∀ v w, (d (v,w,0)).1 = D v + N w
  col : ∀ v w, (d (v,w,0)).2.2 = M v + B w

variable {d b : Space V W →ₗ[R] Space V W} {D : V →ₗ[R] V} {N : W →ₗ[R] V}
  {M : V →ₗ[R] W}

theorem Blocks.identify (a : Blocks d b D N M B) (j : Resolvent B t) (st : s*t = 1) :
    ∃ p : Pivot (d - s • b), reduced D N M j = p.transfer := by
  have block (w : W) : ((d - s • b) (0,w,0)).2.2 = B w - s • w := by
    simp [a.dot, a.col]
  exact ⟨_, reduced_eq j st block D N M (by intros; simp [a.dot, a.row])
    (by intros; simp [a.dot, a.col])⟩

/-- In the Laurent parameter ring the cap transfer gives both a
two-periodic differential and explicit pivot data for the retraction.
The proof needs only the two resolvents and the stated cap identities. -/
theorem cap_transfer (a : Blocks d b D N M B)
    (dd : ∀ x, d (d x) = u • b x) (db : ∀ x, d (b x) = b (d x))
    (bb : ∀ x, b (b x) = (-(2*z)) • b x)
    (eq : 2*z = -(u*(t*t))) (st : s*t = 1)
    (j : Resolvent B t) (k : Resolvent B (-t)) (x : V) :
    reduced D N M k (reduced D N M j x) = 0 := by
  obtain ⟨p, ep⟩ := a.identify j st
  obtain ⟨q, eq'⟩ := a.identify k (s := -s) (by rw [neg_mul_neg, st])
  rw [ep, eq']
  apply p.consecutive q
  intro y
  have h : d - (-s) • b = d + s • b := by ext <;> simp
  rw [h]
  exact remove_curvature d b dd db bb eq st y

end Specialize

#print axioms Pivot.proj_incl
#print axioms Pivot.inclusion
#print axioms Pivot.projection
#print axioms Pivot.homotopy
#print axioms Pivot.consecutive
#print axioms remove_curvature
#print axioms telescope
#print axioms geom_comm
#print axioms Blocks.identify
#print axioms cap_transfer
end Jones.CapTransfer
