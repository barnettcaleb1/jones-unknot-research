import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-!
# Leading coefficient of the hat rank on iterated sums

Inputs are dimension counts from the regular module splitting, the two
axis codimensions, the axis length formula and the surgery intercepts.
The joint kernel estimate and normalized limit are numerical consequences.
-/
namespace Jones.HatRate

open Filter Topology Finset

variable {ρ N : ℝ}

/-- A regular module has dimension 4N and a one-dimensional joint kernel.
The axis count is the intersection of the two images at the origin. -/
structure Blocks (ρ N : ℝ) where
  b : ℕ
  hb : 0 < b
  size : 4*N ≤ ρ^b
  z : ℝ
  hz : 0 ≤ z
  small : z < ρ
  copies : ℕ → ℝ
  rest : ℕ → ℝ
  kerDim : ℕ → ℝ
  axis : ℕ → ℝ
  splitDim : ∀ m, ρ^m = 4*N*copies m + rest m
  remBound : ∀ m, rest m ≤ ρ^m*(1-4*N/ρ^b)^(m/b)
  kerLo : ∀ m, copies m ≤ kerDim m
  kerHi : ∀ m, kerDim m ≤ copies m + rest m
  subspace : ∀ m, axis m ≤ kerDim m
  loss : ∀ m, kerDim m - axis m ≤ z^m

theorem block_estimate (S : Blocks ρ N) (hr : 1 < ρ) (hn : 1 ≤ N) (m : ℕ) :
    |S.axis m / ρ^m - 1/(4*N)| ≤
      (S.z/ρ)^m + (1-4*N/ρ^S.b)^(m/S.b) := by
  have rp : 0 < ρ := by linarith
  have np : 0 < 4*N := by linarith
  have pos := pow_pos rp m
  have rem0 : 0 ≤ S.rest m := by linarith [S.kerLo m, S.kerHi m]
  have lo : S.copies m ≤ ρ^m / (4*N) := by
    apply (le_div_iff₀ np).2
    linarith [S.splitDim m]
  have hi : ρ^m / (4*N) ≤ S.copies m + S.rest m := by
    apply (div_le_iff₀ np).2
    nlinarith [S.splitDim m]
  have err : |S.axis m - ρ^m / (4*N)| ≤ S.z^m + S.rest m := by
    rw [abs_sub_le_iff]
    constructor <;> linarith [S.kerHi m, S.kerLo m, S.subspace m, S.loss m, pow_nonneg S.hz m]
  have eq : S.axis m / ρ^m - 1/(4*N) = (S.axis m - ρ^m / (4*N)) / ρ^m := by
    field_simp
  rw [eq, abs_div, abs_of_pos pos, div_pow, div_le_iff₀ pos, add_mul,
      div_mul_cancel₀ _ pos.ne']
  linarith [S.remBound m]

theorem axis_limit (S : Blocks ρ N) (hr : 1 < ρ) (hn : 1 ≤ N) :
    Tendsto (fun m => S.axis m / ρ^m) atTop (𝓝 (1/(4*N))) := by
  have rp : 0 < ρ := by linarith
  have pp := pow_pos rp S.b
  have l := tendsto_pow_atTop_nhds_zero_of_lt_one (div_nonneg S.hz rp.le)
      ((div_lt_one rp).2 S.small)
  have hi : 1-4*N/ρ^S.b < 1 := sub_lt_self _ (div_pos (by linarith) pp)
  have lo : 0 ≤ 1-4*N/ρ^S.b := sub_nonneg.2 ((div_le_one pp).2 S.size)
  have divLim : Tendsto (fun m : ℕ => m / S.b) atTop atTop := by
    apply tendsto_atTop.2
    intro k
    exact (eventually_ge_atTop (k*S.b)).mono fun _ h => (Nat.le_div_iff_mul_le S.hb).2 h
  have r := (tendsto_pow_atTop_nhds_zero_of_lt_one lo hi).comp divLim
  rw [tendsto_iff_norm_sub_tendsto_zero]
  have lr := l.add r
  rw [zero_add] at lr
  exact squeeze_zero (fun _ => norm_nonneg _) (fun m => by
    rw [Real.norm_eq_abs]
    exact block_estimate S hr hn m) lr

/-- The smaller axis tail bases and the free endpoint. -/
structure Profile (ρ N : ℝ) extends Blocks ρ N where
  a : ℝ
  count : ℕ
  x : Fin count → ℝ
  low : ∀ i, 0 ≤ x i
  high : ∀ i, x i < ρ

/-- Twice the positive intercept, from the axis identity with h leading bases. -/
def twice (S : Profile ρ N) (h : ℝ) (m : ℕ) :=
  h * (ρ^m - 1) + (∑ i, (S.x i ^ m - 1)) - 1 + 2*S.a*m - ρ^m + 2*S.axis m

private theorem unit_limit (hr : 1 < ρ) :
    Tendsto (fun m : ℕ => (1:ℝ) / ρ^m) atTop (𝓝 0) := by
  simpa only [pow_zero] using tendsto_pow_const_div_const_pow_of_one_lt 0 hr

theorem twice_limit (S : Profile ρ N) (h : ℝ) (hr : 1 < ρ) (hn : 1 ≤ N) :
    Tendsto (fun m => twice S h m / ρ^m) atTop (𝓝 (h-1+1/(2*N))) := by
  have rp : 0 < ρ := by linarith
  have unitLim := unit_limit hr
  have linearLim : Tendsto (fun m : ℕ => (m:ℝ) / ρ^m) atTop (𝓝 0) := by
    simpa only [pow_one] using tendsto_pow_const_div_const_pow_of_one_lt 1 hr
  have smallLim := tendsto_finsetSum
    (f := fun (i : Fin S.count) (m : ℕ) => (S.x i / ρ)^m - 1 / ρ^m)
    (a := fun _ => (0:ℝ)) univ (fun i _ => by
      simpa only [sub_zero] using ((tendsto_pow_atTop_nhds_zero_of_lt_one
        (div_nonneg (S.low i) rp.le) ((div_lt_one rp).2 (S.high i))).sub unitLim))
  rw [sum_const_zero] at smallLim
  have t := ((((tendsto_const_nhds (x := h-1)).add smallLim).sub
    (unitLim.const_mul (h+1))).add (linearLim.const_mul (2*S.a))).add
    ((axis_limit S.toBlocks hr hn).const_mul 2)
  have eq : h-1+0-(h+1)*0+2*S.a*0+2*(1/(4*N)) = h-1+1/(2*N) := by ring
  rw [eq] at t
  refine t.congr' (Eventually.of_forall fun m => ?_)
  have hsum : (∑ i, ((S.x i/ρ)^m - 1 / ρ^m)) = (∑ i, (S.x i ^ m - 1)) / ρ^m := by
    simp only [div_pow, ← sub_div]
    simp only [div_eq_mul_inv, Finset.sum_mul]
  dsimp only [twice]
  rw [hsum]
  have hp := pow_pos rp m
  field_simp
  ring

/-- Both surgery intercepts have the same limit. -/
theorem rank_limit (S T : Profile ρ N) (h p q : ℝ) (hr : 1 < ρ) (hn : 1 ≤ N) :
    Tendsto (fun m => max (p + q * twice S h m) (-p + q * twice T h m) / ρ^m)
      atTop (𝓝 (q*(h-1+1/(2*N)))) := by
  have rp : 0 < ρ := by linarith
  have t := (((unit_limit hr).const_mul p).add ((twice_limit S h hr hn).const_mul q)).max
    (((unit_limit hr).const_mul (-p)).add ((twice_limit T h hr hn).const_mul q))
  simp only [mul_zero, zero_add, max_self] at t
  refine t.congr' (Eventually.of_forall fun m => ?_)
  dsimp only
  rw [← max_div_div_right (pow_nonneg rp.le m)]
  congr 1 <;> ring

#print axioms block_estimate
#print axioms axis_limit
#print axioms twice_limit
#print axioms rank_limit
end Jones.HatRate
