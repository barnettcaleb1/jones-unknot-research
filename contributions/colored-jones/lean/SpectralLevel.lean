import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith

/-!
# Extremal representatives in a tensor product

A differential need not preserve the real weights. Optimality of a cycle in its
own class has a dual certificate. Construct one by separating the cycle from the
sum of boundaries and the strict upper weight space. Work over any field.
-/
namespace Jones.SpectralLevel
variable {F I J : Type*} [Field F]
abbrev Diff (F I : Type*) [Field F] := (I → F) →ₗ[F] (I → F)

def High (w : I → ℝ) (a : ℝ) (x : I → F) : Prop := ∀ i, w i ≤ a → x i = 0
def AtLeast (w : I → ℝ) (a : ℝ) (x : I → F) : Prop := ∀ i, w i < a → x i = 0

def highSpace (F : Type*) [Field F] (w : I → ℝ) (a : ℝ) : Submodule F (I → F) where
  carrier := {x | High w a x}
  zero_mem' _ _ := rfl
  add_mem' := by
    intro x y hx hy i hi
    change x i + y i = 0
    rw [hx i hi, hy i hi, zero_add]
  smul_mem' := by
    intro c x hx i hi
    change c * x i = 0
    rw [hx i hi, mul_zero]

structure Best (d : Diff F I) (w : I → ℝ) (a : ℝ) (x : I → F) : Prop where
  cycle : d x = 0
  reach : AtLeast w a x
  optimal : ∀ b, ¬ High w a (x - d b)

variable {d : Diff F I} {e : Diff F J} {w : I → ℝ} {v : J → ℝ}
  {a b : ℝ} {x : I → F} {y : J → F}

theorem Best.dual (h : Best d w a x) :
    ∃ f : Module.Dual F (I → F), f x ≠ 0 ∧ (∀ u, f (d u) = 0) ∧
      (∀ u, High w a u → f u = 0) := by
  let W := LinearMap.range d ⊔ highSpace F w a
  have hn : x ∉ W := by
    intro hm
    obtain ⟨_, ⟨s, rfl⟩, z, hz, eq⟩ := Submodule.mem_sup.mp hm
    apply h.optimal s
    rw [← eq, add_sub_cancel_left]
    exact hz
  obtain ⟨f,hx,hf⟩ := Submodule.exists_dual_map_eq_bot_of_notMem hn inferInstance
  have zero (z) (hz : z ∈ W) : f z = 0 := by
    have hfz : f z ∈ W.map f := ⟨z, hz, rfl⟩
    rwa [hf, Submodule.mem_bot] at hfz
  exact ⟨f, hx, fun u => zero _ (Submodule.mem_sup_left ⟨u,rfl⟩),
      fun _ hu => zero _ (Submodule.mem_sup_right hu)⟩

def tensor (x : I → F) (y : J → F) : I × J → F := fun ij => x ij.1 * y ij.2

def total (d : Diff F I) (e : Diff F J) (sign : I → F) : Diff F (I × J) where
  toFun z ij := d (fun i => z (i,ij.2)) ij.1 + sign ij.1 * e (fun j => z (ij.1,j)) ij.2
  map_add' := by
    intro u t
    ext ⟨i,j⟩
    simp only [Pi.add_apply, ← Pi.add_def, map_add, mul_add]
    abel
  map_smul' := by
    intro c t
    ext ⟨i,j⟩
    change d (c • (fun i => t (i,j))) i + sign i * e (c • (fun j => t (i,j))) j =
      c * (d (fun i => t (i,j)) i + sign i * e (fun j => t (i,j)) j)
    rw [map_smul, map_smul, Pi.smul_apply, Pi.smul_apply, smul_eq_mul, smul_eq_mul]
    ring


theorem tensor_cycle (dx : d x = 0) (ey : e y = 0) (sign : I → F) :
    total d e sign (tensor x y) = 0 := by
  ext ⟨i,j⟩
  have eq : (fun i => x i * y j) = y j • x := by ext; simp [mul_comm]
  change d (fun i => x i * y j) i + sign i * e (x i • y) j = 0
  rw [eq, map_smul, map_smul, dx, ey, smul_zero, smul_zero]
  simp

variable [Fintype I]

theorem interchange (f : Module.Dual F (I → F)) (g : Module.Dual F (J → F))
    (z : I × J → F) :
    f (fun i => g (fun j => z (i,j))) = g (fun j => f (fun i => z (i,j))) := by
  classical
  have expand (u : I → F) : f u = ∑ i, u i * f (Pi.single i 1) := by
    have hu : u = ∑ i, u i • Pi.single i (1 : F) := by
      ext j
      simp [Finset.sum_apply, Pi.single_apply]
    conv => lhs; rw [hu]
    simp [map_sum]
  have eq : (fun j => f (fun i => z (i,j))) =
      ∑ i, f (Pi.single i 1) • (fun j => z (i,j)) := by
    ext j
    rw [expand]
    simp [Finset.sum_apply, mul_comm]
  rw [eq, expand]
  simp [map_sum, mul_comm]

def pair (f : Module.Dual F (I → F)) (g : Module.Dual F (J → F))
    (z : I × J → F) := f (fun i => g (fun j => z (i,j)))

theorem pair_boundary {f : Module.Dual F (I → F)} {g : Module.Dual F (J → F)}
    (df : ∀ u, f (d u) = 0) (eg : ∀ u, g (e u) = 0)
    (sign : I → F) (z : I × J → F) : pair f g (total d e sign z) = 0 := by
  let w : I × J → F := fun ij => d (fun i => z (i,ij.2)) ij.1
  have rwrow (i : I) : (fun j => total d e sign z (i,j)) =
      (fun j => w (i,j)) + sign i • e (fun j => z (i,j)) := rfl
  unfold pair
  simp only [rwrow, map_add, map_smul, eg, smul_zero, add_zero]
  rw [interchange f g w]
  change g (fun j => f (d (fun i => z (i,j)))) = 0
  simp only [df]
  exact map_zero g


theorem Best.tensor_best (hx : Best d w a x) (hy : Best e v b y) (sign : I → F) :
    Best (total d e sign) (fun ij => w ij.1 + v ij.2) (a+b) (tensor x y) := by
  refine ⟨tensor_cycle hx.cycle hy.cycle sign, ?_, ?_⟩
  · intro ⟨i,j⟩ hij
    change w i + v j < a + b at hij
    change x i * y j = 0
    by_cases hi : w i < a
    · rw [hx.reach i hi, zero_mul]
    · rw [hy.reach j (by linarith), mul_zero]
  · obtain ⟨f,hf,df,uf⟩ := hx.dual
    obtain ⟨g,hg,eg,ug⟩ := hy.dual
    intro z hz
    have hzero : pair f g (tensor x y - total d e sign z) = 0 := by
      apply uf
      intro i hi
      apply ug
      intro j hj
      exact hz (i,j) (add_le_add hi hj)
    have sub (u r : I × J → F) : pair f g (u - r) = pair f g u - pair f g r := by
      change f (fun i => g ((fun j => u (i,j)) - (fun j => r (i,j)))) = _
      simp only [map_sub]
      exact map_sub f _ _
    have prod : pair f g (tensor x y) = g y * f x := by
      have eq : (fun i => g (x i • y)) = g y • x := by
        ext i
        simp [mul_comm]
      change f (fun i => g (x i • y)) = _
      rw [eq, map_smul, smul_eq_mul]
    rw [sub, prod, pair_boundary df eg, sub_zero] at hzero
    exact mul_ne_zero hg hf hzero

#print axioms Best.dual
#print axioms Best.tensor_best
end Jones.SpectralLevel
