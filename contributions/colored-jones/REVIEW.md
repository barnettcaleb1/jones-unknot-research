# Review guide and proof boundaries

Base ledger commit `61201f734fa8dd89c45187aa70a977e12719ef8a`. This is a later contribution. For reviews, cite the Git revision of the contribution itself. [Source versions](references.tex) are part of the paper. Every new mathematical claim is a proposal open to correction. All review so far has been internal and AI-assisted.

## First task for a reviewer

Try to break the simultaneous bound in [§4](sections/whitehead-all.tex) at the transition from knots to the algebra. Use the zero-framed reduced normalization. The first three checks isolate the needed input.

1. Derive the untwisted transform in [§3](sections/whitehead-transfer.tex) from the annular pairings and surgery color. Verify both the index convention for dimensions and the nonzero row factors for both signs. The signs match between the two towers at a step but can change with the step. See [Suzuki, Theorem 3.2](https://arxiv.org/pdf/1305.0602v2) and [Habiro, Theorem 9.4 and Proposition 14.4](https://arxiv.org/pdf/math/0605314).
2. For a nonzero initial difference, isolate the leading polynomial in the squared dimension. Check local finiteness in each Taylor degree, including the effect of larger indices as the tower grows. Verify the claim that it vanishes at the first $k_{i+1}$ odd squares, where $k_j$ is its degree at stage $j$.
3. Check §4(3) at a small odd dimension $2s+1$. The conclusion uses the exact order of the last nonzero possible term when its next-stage coefficient is present. A cancellation at the leading order alone does not give equality of polynomials.
4. Compare the two proofs of the binomial determinant, by disjoint paths in §4 and successive differences in the verification record. Check the last-index constraint, the integer rescaling and the final potential when the degree drops to one.
5. For the finite test, check [§1](sections/color-interpolation.tex) at its indicial operator. It takes a nonzero annihilator for the initial **difference**. The upper bound and sharpness have different hypotheses.

**Stopping condition.** Supply an independent derivation with symbol conventions and source versions, or the first precise failed identity or missing assumption. A large example census would not answer these questions.

## What Lean covers

The declarations below are entry points. Consult the types and the [printed axiom dependencies](lean/audit.txt). Inputs in these files are mathematical hypotheses, including the identities required of a sequence of observations. The proof of their validity for knots is in the paper.

| Text | Files | What remains for the mathematical reader |
|---|---|---|
| §3 | [Iteration](lean/Iteration.lean) | Derive the valuation inequalities and ordinary observation rule. Both implications used for conditional detection are open inputs. |
| §4, even and odd counts | [Even](lean/Even.lean), [Odd](lean/Odd.lean) | Justify the leading roots and the two probes from the transform. The first version of the odd estimate is quadratic. |
| §4, linear count | [Paths](lean/Paths.lean), [Scale](lean/Scale.lean), [Minor](lean/Minor.lean), [Assemble](lean/Assemble.lean) | The determinant hypothesis in Paths is proved in the assembly. Match the integer coefficient rows after clearing denominators and the agreement sets to the tower hypotheses. |
| §4, assembly from leading data | [Outside](lean/Outside.lean), [LastTerm](lean/LastTerm.lean) | The outside count follows from distinct roots. The odd implication follows by specializing the scaled sum. Match the polynomial and coordinate roots, the rescaling, and the regular functions in the input to the satellite transform. |
| §4, finite test | [Probes](lean/Probes.lean) | Produce the degree bound from the recurrence and check the finite model. Lean checks injectivity and the dimension argument given the leading data. |
| §6 | [Newton](lean/Newton.lean) | Pass from the verified rational and basis identities to operators on the actual sequences. Check endpoint errors and exceptional loci. |
| §24 | [Recovery](lean/Recovery.lean) | Supply distinct nodes, nonvanishing scales and the reflected evaluations for actual satellites. |
| §30, test (1) | [Difference](lean/Difference.lean) | Derive the bivariate factor and the sharp example. Lean verifies the specialized polynomial identity and the equivalence from those inputs over a commutative ring. |
| §31, estimate (2) | [Small](lean/Small.lean) | Supply the operator norm estimates and termination of iterated commutators. Lean checks the group argument used on the commutant. The quantitative convex estimate and realization of the braid actions are on paper. |
| §32, (4)–(6) | [Filters](lean/Filters.lean) | Derive the recurrence from the Fourier action. Check its extreme coefficients and the resulting window on paper. |
| §32, count | [Levels](lean/Levels.lean) | Build the test system and matrices from periodicity, minimal rank and the pole estimates. The determinant and linear dimension bounds are formalized. |
| §34 | [Symmetry](lean/Symmetry.lean) | Supply the distinct trace squares, geometric transfer of independence, equivariance of measurements and fixedness on the surgery core. Lean checks the shifted Vandermonde argument and finite averaging. |
| §§35–36 | [Grid](lean/Grid.lean) | Check the construction and independence of the perturbed array, the topology of the diagram and the equality after gluing. Lean covers the maximum modulus test on a line and the independent differences. |
| §37 | [Surgery](lean/Surgery.lean) | Construct the polynomial rows in squared color and prove their leading coefficient formula. Lean selects the first nonzero derivative and counts all pairs via root multiplicities. |
| §38 | [Power](lean/Power.lean), [PowerSums](lean/PowerSums.lean) | Check the reduction to a short multiple and the separation of powered nodes on a common residue disc. Lean covers the pigeonhole and Vandermonde steps. |
| §39 | [FiniteTests](lean/FiniteTests.lean) | Derive polynomial observations from the braid powers. Stabilization gives existence of a cutoff without computing it. |
| §40 | [Block](lean/Block.lean) | Derive the matrices from diagrams and check isolation of a single block. Lean works from the two matrices. |
| §42 | [Support](lean/Support.lean), [Refined](lean/Refined.lean) | Check the compression, cycle-space inputs, coloring and fiber sizes before applying the support count. |

Finite-prefix inequalities give global bounds because any violation has a finite witness. No formalization here defines the topological category of knots or verifies the papers used as inputs.

## Review the passage between colors

* [§30](sections/dubrovnik-ideal.tex). Check the four restrictions and the signs in the conversion of the Kauffman tables to reduced Dubrovnik form. Kwon gives the first equal-Jones pair. The additional assertion is that its difference generates the full ideal. The [integer bracket calculation](checks/color_ideal.py) computes four closures and their two-parallels only. It tests both scalar quotients with $q=A^{-4}$. It cannot prove the ideal containment.
* [§31](sections/root-commutator.tex). Fix a sufficiently large prime $p$, then allow the finite test list and precision to vary. Check the order-two and order-three exceptions to diagonalization separately. Verify that the triple twist retains the spin-one phase, that the permutation traces on the complementary summands differ by three, and that taking deeper commutators preserves a lower bound through (2). Verify the ordinary contraction at a different parameter to exclude exact equality.
* A decisive objection would be a failed substitution, a remaining scalar in the normalized commutator, or dependence of the separation constant on the precision. The construction makes no claim for a list containing a multiple of $9p$.

## Review the surgery test

1. [§32](sections/core-growth.tex). Check (1) on both frequency parities and the sign of the inverse disk twist. The extension to even modes matters in conjugating $M$. Check the fixed finite exceptional set for a generating window of the least-rank sequence before the level cutoff varies.
2. Reproduce the determinant estimate using the sign change at half a period. On the odd-order restriction, trace the framing factor when the color changes from $k$ to $d-k$. Compare the unified and measured ranks using both primitive lifts and the Taylor argument modulo two.
3. [§33](sections/core-kernel.tex). Check the isolated preimage condition separately from the peripheral curve condition. In Detcherry's argument the reduction uses a different root set from the evaluation map. A nonzero specialization as a skein gives no assertion about its numerical evaluation.
4. [§34](sections/core-symmetry.tex). Check the formulation of Question 1.2 for the full integral skein module. Its negative answer needs only the specialization at $-1$. The non-torsion assertion also needs isolation. Verify the equivariant product in the hyperbolization theorem, the perfect kernel, and the independence of actual links before extending to a basis of the isolated rings.
5. [§35](sections/core-grid.tex). Check that each rounded filling solution is isolated in the whole character variety and that the points need not be real. In (3) and the weight argument keep the bounds uniform when the filling rates differ. Verify the passage from Laurent decorations to scalar saturation.
6. [§36](sections/core-mutation.tex). Reconstruct the two rectangles from the marked four-plat. Check that both attachment sites and the mutation preserve alternation. Test the four-edge cut argument. After drilling, check where zero linking and orientation preservation enter the recovery of the original meridians. In the diagonal surgery formula track all surgery labels and the zero framings of the remaining fibers.
7. [§37](sections/core-pattern.tex). Check the odd modes and the sign of the gluing twist at $t=i e^h$. Verify that the individual Laurent polynomials are integrally divisible before using the prime argument. Derive the degree and leading coefficient in (6) without assuming that every linear kernel is an ideal. Test the subtraction at the original filling in the color bound.

## Review finite tests

1. In [§38](sections/power-local.tex), separate one residue characteristic from the other prime components of the profinite exponents. Check where specialization at one, good reduction and the absence of a constant ratio enter. Derive the prime-to-$p$ separation using one point for all the remaining ratios.
2. In [§39](sections/power-knots.tex), check generic semisimplicity and the larger ring needed before dividing out the dimension. Distinguish a specified finite discrepancy from a discrepancy at an unspecified evaluation.
3. In [§40](sections/power-three.tex), derive the matrices independently of the [matching calculation](checks/three_strands.py). Check the simple quotient that separates the three-dimensional block from the lower-dimensional ones. In [§41](sections/power-volume.tex), distinguish coefficientwise equality in characteristic two from equality in a single finite quotient. Verify the hypotheses in the three-braid volume estimate.
4. In [§42](sections/power-state.tex), verify that removal of a bridge and compression of a path preserve the knot. Check the reverse direction with a zero exponent. Then derive the signs in (2) from the writhe and the multiplicity estimate from ordered pairs of binary cycles. The four-color theorem applies to the dual of a plane embedding of each support.

## Other review tasks

* §§6–10. Verify both directions of the localized operator comparison for actual minimal equations. In §8 check the translation between the two Garoufalidis–Sun conventions before assessing the proposed answer. In §10 keep smallness and the input divisibility hypothesis.
* §§11–16. Verify the formal resummation in §12 at a simple denominator zero, then check the filling sign and passage to an actual factor. Compare with [Li, Li and Sun, §8.4](https://arxiv.org/pdf/2611.24826v1#page=30). Reverse divisibility allows extra quantum factors.
* §§17–24. Separate evaluation before division, measurements by genuine knots, and arbitrary formal sequences. Track exactly which reflected equations are available.
* §§25–29. Check the surface constructions and the invariant used to bound filling radius independently of the recurrence claims.

## Failure record

| Proposed inference | Why it stops | What could change it |
|---|---|---|
| A finite list of ordinary congruences controls the next color on all three-braids. | §40 allows an arbitrary value in the same fixed field after the list is given. | Keep the braid powers fixed or impose geometric complexity bounds. |
| A finite procedure at every state rank proves propagation. | §42 gives no bound on the minimum rank of a breakdown. | A reduction in rank preserving a discrepancy or a uniform obstruction. |
| Replace state rank by ordinary genus in the contact bound. | The genus-one construction in §22 has unbounded contact. | A bound on the ranks of actual state surfaces. |
| Killing all orbit differences restores injectivity. | In §36 mutation preserves the exchange of measurements while both cores are fixed separately. | Control relations that remain zero under arbitrary insertions on a single core, as in §37. |
| A zero stays zero after multiplication by one parallel. | In §37 applying this to the longitude test at the original filling requires exactly the unproved passage from color two to three. | A geometric reason for persistence on the unknot fiber. |
| Hyperbolicity makes the unified invariant injective. | §34 constructs arbitrarily many independent orbit differences. | Restrict the test to the parallels of a single surgery core. |
| Linear growth of the core skein dimension forces rank growth of its evaluations. | The evaluation map could have a large kernel. | An upper bound on this kernel on a suitable sequence of fillings. |
| One ordinary equality gives the next equality by the count. | The count allows isolated equality, including at stage zero. | A geometric reason for propagation to dimension three. |
| The specialized recurrence support determines the ordinary value. | §23 changes one formal initial coefficient while preserving that support and the localized cyclotomic recurrence. The example has no asserted knot realization. | A realization constraint comparable to the paired observations in §24. |
| A sharp linear sample count in a formal vector space proves it is optimal for knots. | Neither linear combinations nor arbitrary initial coefficients have a realization theorem. | Explicit admissible knot data or a geometric improvement of the bound. |
| All colors determine unrestricted surface filling geometry. | §28 gives a proposed mutation obstruction. | Restrict to an invariant or a fiber where that obstruction does not apply. |
| Equal ordinary polynomials force equal next colors at generic parameters. | The difference in §30 generates a nonzero ideal. | Use the special assumption that one knot is the unknot. |
| Finite ordinary Taylor agreement at the test roots forces a color-three value. | §31 keeps a discrepancy at one of the same roots for every precision. | A bound on degree or complexity, additional orders, or a global argument. |

Record corrections against the affected sections and downstream conclusions. A successful Lean build checks deductions with stated assumptions. Independent specialist review remains outstanding.
