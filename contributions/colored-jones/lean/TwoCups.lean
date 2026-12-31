import Mathlib.Tactic.Group

/-!
# Two adjacent cups

Pure group identities for the stabilizer calculation in the six-move argument.
The geometric extension of the indicated motions is a separate input.
-/

namespace Jones.TwoCups

variable {G : Type*} [Group G]

/-- The two conjugations for folding the two outer generators of the four-strand braid. -/
theorem fold (a b c : G) (ac : a*c = c*a) (ab : a*b*a = b*a*b)
    (bc : c*b*c = b*c*b) :
    let x := c*a⁻¹
    let y := b*x*b⁻¹
    a*x*a⁻¹ = x ∧ a*y*a⁻¹ = x⁻¹*y ∧ b*y*b⁻¹ = y*x⁻¹*y := by
  let x := c*a⁻¹
  let y := b*x*b⁻¹
  have ax : a*x*a⁻¹ = x := by
    dsimp [x]
    rw [← mul_assoc a c, ac]
    group
  have ay : a*y*a⁻¹ = x⁻¹*y := by
    dsimp [y,x]
    calc
      _ = a*b*c*(a*b*a)⁻¹ := by group
      _ = a*c⁻¹*(c*b*c)*(b*a*b)⁻¹ := by rw [ab]; group
      _ = _ := by rw [bc]; group
  have byx : b*y*b⁻¹ = y*x⁻¹*y := by
    have eq : b*(a*y*a⁻¹)*b⁻¹ = a*y*a⁻¹ := by
      unfold y
      calc
        _ = (b*a*b)*x*(b*a*b)⁻¹ := by group
        _ = a*(b*(a*x*a⁻¹)*b⁻¹)*a⁻¹ := by rw [← ab]; group
        _ = _ := by rw [ax]
    have eq2 : b*(x⁻¹*y)*b⁻¹ = x⁻¹*y := by rw [← ay, eq]
    calc
      _ = y*(b*(x⁻¹*y)*b⁻¹) := by dsimp [y]; group
      _ = y*x⁻¹*y := by rw [eq2]; group
  exact ⟨ax,ay,byx⟩

/-- In the quotient by the full twist and sixth power, the two translations commute. -/
theorem translations (a b : G) (ab : a*b*a = b*a*b)
    (six : a^6 = 1) (center : (b*a)^3 = 1) :
    let t := b*a⁻¹
    let s := a*t*a⁻¹
    a*s*a⁻¹ = t⁻¹*s ∧ t*s = s*t := by
  let t := b*a⁻¹
  let s := a*t*a⁻¹
  have rel : a*s*a⁻¹ = t⁻¹*s := by
    dsimp [s,t]
    calc
      _ = a*b⁻¹*(b*a*b)*a⁻¹*a⁻¹*a⁻¹ := by group
      _ = _ := by rw [← ab]; group
  have loop : t * (a*s*a⁻¹) * (a*(a*(a*s*a⁻¹)*a⁻¹)*a⁻¹) = 1 := by
    dsimp [s,t]
    calc
      _ = (b*a)^3 * (a^6)⁻¹ := by rw [pow_succ, pow_two]; group
      _ = 1 := by rw [center, six]; group
  have rel2 : a*(a*s*a⁻¹)*a⁻¹ = s⁻¹*(t⁻¹*s) := by
    calc
      _ = a*(t⁻¹*s)*a⁻¹ := by rw [rel]
      _ = s⁻¹*(a*s*a⁻¹) := by dsimp [s]; group
      _ = _ := by rw [rel]
  have rel3 : a*(a*(a*s*a⁻¹)*a⁻¹)*a⁻¹ = s⁻¹ := by
    have short : s * (a*(a*(a*s*a⁻¹)*a⁻¹)*a⁻¹) = 1 := by
      calc
        _ = t * (t⁻¹*s) * (a*(a*(a*s*a⁻¹)*a⁻¹)*a⁻¹) := by group
        _ = 1 := by
          conv_lhs => lhs; rhs; rw [← rel]
          exact loop
    exact inv_eq_of_mul_eq_one_right short |>.symm
  have rel4 : s⁻¹*(t⁻¹*s) = t⁻¹ := by
    calc
      _ = a*(a*s*a⁻¹)*a⁻¹ := rel2.symm
      _ = a⁻¹*(a*(a*(a*s*a⁻¹)*a⁻¹)*a⁻¹)*a := by group
      _ = t⁻¹ := by rw [rel3]; dsimp [s]; group
  have rearrange (i j : G) : i*j = j*(j⁻¹*(i⁻¹*j))⁻¹ := by group
  refine ⟨rel, ?_⟩
  calc
    _ = s*(s⁻¹*(t⁻¹*s))⁻¹ := rearrange t s
    _ = s*t := by rw [rel4, inv_inv]

#print axioms fold
#print axioms translations
end Jones.TwoCups
