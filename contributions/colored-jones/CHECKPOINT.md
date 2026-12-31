# Jones detection in the three-sphere

**Live decision, 31 December 2026.** The goal remains a proof or a verified counterexample. No general solution is known in this project. The most important question for the next argument is what information about a knot follows from the single ordinary equality $V_K=1$.

## What the audit changed

The [correction record](CORRECTIONS.md) identifies the revision sampled by the external AI audit, through §203. I agree with its diagnosis of the missing implication. The proofs about the full colored sequence start too late for this purpose. Untwisted Whitehead doubling gives a clean separation of the problem into $V=1\Rightarrow J_3=1$ and $J_3=1\Rightarrow K=U$. In the first step, $H_1=0$ would have to force $H_2=0$ for actual knots. These are still open. A classical factor in a recurrence, including one obtained from an AJ conjecture, would not supply this implication on its own.

* Pause further work downstream of the full sequence unless it gives an operation justified by ordinary equality. A second closure, a colored value or a table of crossing changes requires a derivation from the original input.
* Retain the [fixed Laurent column](sections/fixed-column.tex) as an exact counterexample test. A finite braid realizing it with the specified marking would be decisive subject to the geometric proof in §324. More finite approximations have no such implication.
* Keep one paper. Use Lean for steps whose hypotheses can be checked in the proposed argument or for an exact certificate. Count success by the reduction of an open mathematical obligation. Neither the volume of formalization nor new restrictions on auxiliary tests measure distance to a proof. There is no sound basis here to predict a solution soon.

## What survived the first test

[§329](sections/reverse-pair.tex) puts the Euler sum and the proposed detector on one cube. [§330](sections/mixed-faces.tex) identifies the first relevant connecting map for a forest of reversed edges at signed minimum two. **Stop the spanning argument.** [§331.2](sections/signed-cuts.tex) gives a plane knot diagram with a vanishing second coefficient and an unspanned cycle direction. More strongly, §331.3 shows that the unit normalization would require such a direction. The length parity of lifted cycles is the first reduced Bar-Natan differential on the bottom class. The diagram refutes an intermediate claim only.

## What the whole polynomial adds

The proposed proof in §331.4–5 gives zero signature if reduced binary Khovanov homology is on at most two consecutive diagonals. Up to mirror, all extra classes occur in simple pairs in positive heights. This also excludes the forest setting above under that support assumption. The new input is that two differentials on the same classes commute. The absolute grading in the plane comparison is needed for the exceptional upper diagonal two.

At arbitrary width, §331.6 counts the plane cancellations crossing each quantum cut with their source signs. For a possible counterexample, wherever the first reduced Bar-Natan differential acts there must be a plane page-two arrow at the same cut or plane intervals with opposite signs overlapping there or one cut away. This uses Cheng's preprint for the nonvanishing of the detector. Nothing here implies the absence of either event.

## Where the square matters

[§332](sections/plane-switch.tex) gives a proposed proof of detection with the two-diagonal support hypothesis. The extra first-page rank hypothesis is gone. When there are no oppositely directed plane intervals over a common cut, one can order the positions and use the integral square to force every first Bar-Natan arrow to start at even height, after duality if necessary. Commutation now forces both composites with Cheng's third differential to vanish. Two diagonals make that impossible at the first position where a cancellation is needed.

**Audit boundary.** The most sensitive part is the lift, particularly the simultaneous continuation construction in §§332.5–7. Check the regularity of the prescribed faces using [Daemi, Proposition 1.11](https://arxiv.org/pdf/1508.07650#page=19) at fixed energy and the first-order saddle paths. If either fails, retain the parity and detection implications as conditional. Lean checks local identities. It supplies no analytic input.

## An independent restriction

[§333](sections/odd-index.tex) uses a second reverse operator from Cheng's coefficient automorphism. It gives line and interval inequalities at any width and forces at least two length-one bars in a nontrivial Jones-unit knot, conditional on the preprint. The 23-dimensional example passes all three ordinary pairings and even the strict integral square equations at the reduced level. It fails the operator test (2) at quantum index nine.

## Two opposite shears

[§334](sections/opposite-shears.tex) restores the full parameter and obtains a proposed raising map and divided lowering maps. The bracket acts by parity of the half quantum degree. Thus at each odd index the ranks of the lowering operation have to balance between the two height parities at Jones one. This uses Cheng's calculations on the polynomial cube and is independent of the analytic input of §332.

## A diagonal Steenrod action

[§335](sections/ascending-square.tex) obtains a proposed square identity and a Cartan formula. They identify a diagonal action of the small Steenrod algebra. The earlier exterior example fails the square identity. With the first primitive homology one-dimensional, every row except one is free, and ordinary Jones one determines the stable class on the remaining row from its diagonal number. At diagonal zero a formal rank-33 example survives.

## The geometric source

[§336](sections/thom-cube.tex) identifies the two polynomial differentials with Milnor primitives on a cube of Thom spaces. It gives the proposed explicit correction by half the interlacement degree and recovers the diagonal raising map by transfer. It also places the unresolved implication on the filtered spaces of functions on the affine sets of characteristic vectors.

## A linear matroid on spanning trees

[§337](sections/tree-transport.tex) proposes that one weighted projection for the shadow determines all reduced binary ranks on changing crossings. Its independent coordinate sets include the bases from every edge order in (22). The activity equality (23) and spanning tests (20) use different subsets of the same trees.

## A width problem for a single polytope

[§338](sections/shadow-width.tex) uses the full deformation. The same-level matrix is determined by the graph Laplacian, while the upper component is the transpose of the lower one. Under Jones one, equality at either of the two unimproved support bounds in (15) suffices for the unknot. The proof compares the first moments and then the terminal degrees of two matchings.

## Homology at the origin

[§339](sections/plane-defect.tex) compares two measurements on the same finite modules. One uses weight alone, the other counts strings for a parameter. A two-step lift of a class killed by both variables has to factor through a specific intermediate grading, with two possible losses. Together these give at least three units of length in each source parity for any counterexample. Equivalently each of the two support bounds in §338 would have to miss by at least six in the doubled normalization.

## A common extension to all smoothings

[§340](sections/cut-extension.tex) gives an explicit function on the cube for every tree coordinate. These functions distribute the signed Jones sum and give the Laplacian complex in the binary cube. Taking a succession of variable limits turns the image into a direct sum on pairs. This supplies genuine bases, conditional moment constraints and a test on the jumps in every order.

## The problem at individual quantum indices

[§341](sections/activity-blocks.tex) gives an ordered complex whose grades record only exchanges of crossings belonging to the same part of the signing, plus at most one isolated line. The required Euler sum and the rank test are now on the same slots. The possible large jumps in the general accounting of §340 do not actually occur for the fixed-order pairing.

## Multiplication on the tree complex

[§342](sections/tree-algebra.tex) supplies a common product, a real orthogonal transform and in characteristic two a conjugation of the Laplacian to a derivation. The Jones sum with edge variables gives a splitting on every nonidentity double point. Losing the ordinary value is exactly the ambiguity of adding a multiple of the tree polynomial when the edge sum is multiaffine and independent of the auxiliary parameters.

## Two measurements of one product

[§343](sections/jones-tangent.tex) replaces the auxiliary parameter by the Jones loop value squared. The full trace retains the integer polynomial. Over the binary field, the individual derivatives are the diagonal of the sum of two projections. A weighted independence test recovers the unknot criterion of Cheng, using the tree comparison of §337.

## Integral homology on boundary subspaces

[§344](sections/boundary-complex.tex) uses the minor left on the switched crossings after the other edges have been resolved. The restricted homologies are free and supported on a single diagonal per minor. Their induced adjacent maps recover the entire integral homology, and reduction at two gives an exact rank question.

## Varying the ranks on faces

[§345](sections/face-weights.tex) gives a partial reduction with constant total ranks and variable local ranks. It realizes the ordinary homology of a chosen interval. Compatibility of several choices is governed by the lifts of minor bicycles.

## Local rules for the integral structure on trees

[§346](sections/tree-lattices.tex) places a free polynomial module on each tree level for every crossing order. Reduction gives two permitted directions for cancellation. The rank problem now asks what the single rational differential can do in all these integral structures at once.

## Comparing diagonals

[§347](sections/fourth-transfer.tex) gives an operation between two Khovanov diagonals with the first possible plane Floer shift. A second operation is forced by its commutator. The map is nonzero on a specific positive torus diagram.

[§348](sections/odd-comparison.tex) identifies the operation with an odd Bockstein commutator by a mod-four lift. Its diagram invariance uses the common reduction of the based movie maps. The analytic comparison remains a separate question.

## A shorter route on two diagonals

[§349](sections/free-corner.tex) uses the middle class forced by the square relation to remove the filtered involution input in the two-diagonal argument. This is a restricted Jones detection result. Its main checks are now the operator identities and the three spectral comparisons.

## A role for plane duality

[§350](sections/plane-rigidity.tex) identifies a type of first-order error that must vanish by planarity. The result concerns the forward differential. Trivializing the label ideals alone need not remove errors on zero faces.

## A differential between adjacent diagonals

[§351](sections/fourth-square.tex) proposes a square-zero proof for the operation of §347, identified in §348. The scalar correction is common to all vertices and its induced contribution is zero on ordinary homology. The first use of §350 is to remove the remaining secondary error in the transferred square.

## An integral comparison

[§352](sections/arc-potential.tex) compares the even and odd lifts and extends the nullhomotopy of the fourth operation's square to the whole binary height family, after a choice of primitive.

## A new spacing restriction from an elliptic curve

[§353](sections/elliptic-cube.tex) puts a filtered line bundle on a product of elliptic curves. The proposed comparison excludes the rank-33 formal example of §335. It proves detection if each residue of half quantum degree modulo three separately has at most two diagonals. This argument is independent of the proposed continuation maps in §332 and the operations in §§334–352.

## What survives the new restriction

[§354](sections/elliptic-lift.tex) places the elliptic construction over a ring before reduction and compares signs with the odd differential. In characteristic zero we get two separate spacing tests. The binary page-four differential vanishes on a residue where the odd Bockstein vanishes. A modified formal example survives by translating the rows.

## What happens at the singular curve

[§355](sections/elliptic-cusp.tex) keeps the comparisons over a weighted polynomial ring. They have the prescribed rank off the discriminant. A determinant-one triangle shows why the rank restriction cannot simply be continued to the nodal curve. This tests the determinant hypothesis alone.

## A common differential

[§356](sections/elliptic-tate.tex) compares the elliptic and polynomial complexes by computing inversion in two ways. The rank-one test off the origin in these new parameters still permits the algebraic example of rank 31. It does identify the first supersingular operation.

## A knot invariant at the node

[§357](sections/nodal-invariant.tex) uses the forgetting maps on configurations to compare the unfiltered object under diagram changes. Its nodal cohomology can have arbitrarily large rank at determinant one. This statement includes no identification with Heegaard Floer theory.

## Quadratic heights

[§358](sections/nodal-lattice.tex) calculates nodal homology using lattice simplices. For determinant one there is just one translate of the quadratic height. Even a definite example shows a change on substituting cubical cells.

## Measuring the disappearance of classes

[§359](sections/nodal-smoothing.tex) proposes a weighted lattice calculation through every infinitesimal neighborhood of a split node. The orders of the smoothing parameter record the torsion lengths. In characteristic two inversion fixes a single simplex in the whole calculation for a knot. The other simplices occur in exchanged pairs.

## The cost of cancellation

[§360](sections/nodal-moment.tex) gives a proposed formula for the first signed moment of the nodal classes. The proof uses periodic evaluation at two clusters of marked points and computes the order of collision. With nodal support in two adjacent degrees the absolute Jones derivative at minus one bounds the excess rank. This uses no width assumption on Khovanov homology.

## A direct invariant of a real potential

[§361](sections/nodal-filtration.tex) proposes a topological proof that the relative superlevel groups with all changes of cutoff are independent of the diagram. On a determinant-one knot, consecutive integral cutoffs recover every summand in the nodal moment. The third move uses an integral slope constraint. A second move uses both unbounded directions of the potential.

## An additive configuration space

[§362](sections/additive-curve.tex) supplies a projective model over the two parameters, with all gradings separated by the action on the central fiber. Forgetting one point uses regular lifts of principal parts even at total separation.

## The first possible quantum degree

[§363](sections/partition-edge.tex) computes a diagram bound by optimizing cycle rank against internal negative edges. At equality the full binary homology is given by a complex with one generator per optimal partition.

## A connection between smoothings

[§364](sections/heat-connection.tex) constructs a characteristic-zero heat connection. It restricts the full differential by a matrix equation. A matched pair of discriminant arrows still passes the resulting test.

## The two singular fibers

[§365](sections/heat-residue.tex) identifies the nodal weights at determinant one with the negatives of heat residues. It also bounds cancellation in terms of the constant heat action at the cusp.

## The integral Taylor action

[§366](sections/integral-heat.tex) uses the knot identity at one and the determinant of the normalized complex to transport the heat equation to characteristic two. The additive fiber carries a divided power action.

## Binary interpolation

[§367](sections/binary-spectrum.tex) compares the shifted Gaussian on the last page with binomial functions of nodal levels. Individual ranks and the common kernels of whole families obey weighted bounds.

## A direct comparison on trees

[§368](sections/translated-trees.tex) identifies the nodal lattice groups with BOS cohomology in characteristic two after the specified grading choice. The disk calculation compares ranks and torsion orders.

## A comparison with Floer homology

[§369](sections/plumbing-trees.tex) identifies the smoothing variable with the Floer variable at the level of ungraded modules for tree plumbings. The argument does not assert a general collapse theorem.

## A smoothing formula on trees

[§370](sections/tree-series.tex) gives exchange coefficients as divisor sums. It detects the orders at which entries can change after all possible rescalings on a forest.

## What the ordinary equality would have to force

[§371](sections/image-reduction.tex) gives a single comparison to attack. On a diagram with the correction index set to zero, Jones one forces balanced parities in each image complex. Exactness there is equivalent to unknot detection on the knot.

## The extra information in the first derivatives

[§372](sections/color-transport.tex) identifies the vertical image using the same rational tree system as the ordinary differential. Its first derivatives separate the color contributions on vertical homology. A split into cut and flow operations has a common exchange operator.

## Where the additional colors disappear

[§373](sections/color-splitting.tex) shows that the pair of polynomial operations in §372 admits a strict simultaneous normal form. The color labels other than the orientation split onto removable pairs. The formal example in §335.7 still survives the resulting abstract conditions.

## The geometry forced by a scalar exchange

[§374](sections/fay-curve.tex) recovers a cubic directly from the local cancellation equation. A line-valued differential can exist where this scalar rule is impossible.

## Infinitesimal scalar deformations

[§375](sections/binary-fay.tex) proposes an exact classification over arbitrary binary rings and proves linear conjugacy on the completed tree modules. An infinitesimal symmetry of the kernel can still act on the lattice.

## From kernel symmetries to all the resolutions

[§376](sections/tree-symmetry.tex) identifies the exact strict stabilizer and computes the homology of a twisted action on each polynomial level. It records every smoothing once and the horizontal map disappears there.

## How the smoothing labels merge

[§377](sections/tree-koszul.tex) recovers all the bit maps when the labels collide, and realizes the two polynomial parameters on one tree complex.

## Relating arithmetic torsion to the elliptic comparison

[§378](sections/odd-derivative.tex) identifies the nodal arrow and gives a second proof for the supersingular arrow of §356. The comparison applies on the original graded columns.

## Short residue classes

[§379](sections/residue-width.tex) compares the kernels and cokernels of the elliptic and height differentials. Their first moments force exactness and an isomorphism of the outer groups through all odd Bocksteins in a short nonzero residue. A proposed corollary rules out a nontrivial Jones-unit knot of half-quantum span at most seven.

## Lifting the plane

[§380](sections/plane-lift.tex) gives a method of preserving the special fiber while lifting both the differential and its homology. Under a separate signed lifting hypothesis the odd Bockstein comparison acquires a representative commuting on chains.

## The two charts of the comparison

[§381](sections/signed-period.tex) gives a signed lift and a filtered basis on the height chart using only even powers of its variable. On homology a connection with square zero acts on the entire plane. The five-generator formal example explains why the chain statement must distinguish charts.

**Next decision.** Use the homology module at the origin to recover what the two individual comparisons lose. Test which structures a filtered comparison with the prescribed special fiber cannot realize. These arguments have not been reviewed externally.

[Past decisions and their stopping conditions](CHECKPOINT-HISTORY.md) · [Review guide](REVIEW.md) · [Corrections](CORRECTIONS.md)
