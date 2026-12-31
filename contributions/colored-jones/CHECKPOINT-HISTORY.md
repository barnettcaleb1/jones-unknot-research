# Jones detection after the December review

**Decision, 30 December 2026.** The goal remains a proof or a verified counterexample for knots in the three-sphere. We have neither. Much of the paper explains what follows *after* acquiring more information than one Jones polynomial. The immediate question is where that additional information could come from.

Historical record through §329. See the [current checkpoint](CHECKPOINT.md) for the live research decision.

## What the new detector changes

[§329](sections/reverse-pair.tex) reduces detection to a precise question about a diagram. Write the ordinary Jones sum using nullities of binary matrices obtained by changing the diagonal of the crossing interlacement matrix. On the same matrices write the linear system (8). By [Cheng's new preprint](https://arxiv.org/abs/2612.46750v1) and the proposed commutator, a solution is equivalent to unknottedness. The calculation gives an independent test of nontriviality for a proposed counterexample. **We have no implication from the sum alone to solvability.**

**Research decision.** Keep full detection as the goal. Use the single ordinary polynomial as the input for a proof attempt. Every route needs to identify what it extracts from the equality and how it can fail. In particular, do not count another detector or an equivalent formulation as progress on that implication. There is no new basis for predicting a solution soon.

**Specific test.** Can the signed Euler cancellations be lifted to the homotopy of (8) using the actual quotient maps along the cube edges? A proof using only ranks, shifts and the commutator already fails on the exterior block in §329.5. Recovering the full table of nullities would require extra measurements. A successful rule needs to construct the homotopy or annihilate every dual pairing using the one sum. Retire a rule as soon as it needs the missing measurements. Further work on the auxiliary polynomial action needs a direct consequence for this question.

**Result of the local test.** [§329.6–7](sections/reverse-pair.tex) rules out a fixed or sublinear distance bound for the homotopy in the given cube. On an unknot diagram with $3r+7$ crossings, an explicit cycle and a dual test force a nonzero entry that changes at least $2r+3$ bits. The two-smoothing identity (9) is what transfers the large distance to this specific operator. A local procedure could still assemble long entries. Do not try larger constant distances.

**Next test.** Look for a global cancellation argument. Can a cycle and dual cycle pairing nontrivially against (1) force a nonzero coefficient away from the unit? The dual test in subsection 7 has a boundary, so a rule that uses it without exact closedness fails on an unknot. The exterior block in subsection 5 passes the numerical tests without a realized cube. A proof needs both closedness and realization.

The audit through §203 prompted the [corrections](CORRECTIONS.md). Its proposed approval gates, publication arrangements and large searches have no standing as project decisions. Existing work on recurrence factors, higher colors and further approximation at roots is parked. Keep the separate exact disproof test of §324 available. Preserve focused formal checks. No author contact or publication is included.

## The inverse pairs and the remaining geometric problem

[§328](sections/rotor-linking.tex) closes the fourfold exception of §327. A path that goes out and comes back can be a closed curve in the cover. Taking translates of these curves makes the inverse pairs detectable by linking. The useful point is that an individual linking can be recovered from sums even though the summands depend on different parts of a single knot. The proof uses two trees with a finite set of linked pairs and the four rotations of the same completion.

**Where to stop.** For the small rotor flips the proposed construction now needs every strand to represent the trivial path in the auxiliary complement. For a crossing disk on each strand, splitting off the interval through the disk gives a second unlink and a basis test for partial paths. If every shortened path is trivial, the partial paths must give the standard based meridians by §328.7. They can still wind around their own lobes. Neither result controls embeddings from the group calculation alone. This excludes a mechanism for a counterexample. It gives no new implication for an arbitrary knot of polynomial one.

**Rotor stop condition.** Return to path invariants only with an embedded example or a way to turn a disk outside the rotor into one inside. On the proof side, insist on a consequence of an ordinary unit closure, without granting a second measured closure. In particular distinguish the problem of finding a cut that simplifies a diagram from the separate problem of recognizing that cut after it has been supplied. No numerical search or public release follows from the checkpoint.

## What survives the test at six ends

The finite-choice idea has a precise failure. [§326.9](sections/crossing-rows.tex) shows that even the standard unknot has no intrinsic, marking-equivariant finite menu of successful projector images. No continuity or rationality assumption is involved. A cobordism construction whose only output is such a menu fails before reaching a nontrivial knot. At Euler characteristic level the map of an exact triangle cancels out of the alternating sum. Park both shortcuts. A positive argument needs the whole family or a way of making choices that depends on the presentation.

The [rotor argument](sections/rotor-filling.tex) tests the other direction. A free orbit of auxiliary circles, initially split from the unknot, would suffice if flipping produced a nonunlink for order three through five. Replacing each circle neighborhood by a knot exterior converts success into a knot without guessing a surgery coefficient. A new filling uniqueness argument forces the flip to be harmless at orders three and five as soon as any one strand has nontrivial path label. At order four §327 alone allows two inverse pairs, now excluded in §328. We have no nonunlink example.

**Test leading to §328.** Focus on the possibility of geometric entanglement when every strand label is trivial. Can the disk of the original unknot be used in a second cover that distinguishes how the strands run through the holes of its pieces? A proof based solely on the path classes from §327 has no information in this case. Keep this approach only for a genuine geometric mechanism or an explicit object with an independent test of nonsplitting. There is no reason to count more diagrams.

## Decision after comparing the audit to the present work

**Keep the goal. Change the next mathematical test.** The audit looked at a sample through §203. Its central criticism still applies whenever a proof needs extra measurements without explaining how the ordinary knot supplies them. A later advance, §325, does obtain geometric information from the original polynomial in a symmetric setting. Its conclusion permits a move that can change the knot. I am setting aside further classifications at that root and the extension of those classifications to more strands.

[§326](sections/crossing-rows.tex) gives an all-bridge test of the missing step. Make one crossing change after a motion which preserves the original knot. For one fixed triple of ends, form the matrix of differences in (6) by varying the preparation on either side of a cut. It has rank zero or $D-2$, where $D$ is the Catalan dimension. The latter case forces real Jones zeros tending to one among knots a single crossing change away. Neither the rank nor those zeros are inferred from the original polynomial alone.

**Specific next question.** For a candidate of least bridge number and polynomial one, can one choose the marking and a triple so the functions of the left preparation factor through a space of dimension at most $D-3$? Even one dimension saved gives the invariant twist in §314.9 by the rank gap. Its topological use still needs control of tangle collisions. One source to investigate is cutting the crossing-change cobordism along the bridge sphere, asking which intermediate states survive gluing to the fixed knot. A dimension estimate for a chosen resolution without a factorization of the actual differences would not suffice.

**Checks that can end this route.** On six ends the target is a factorization through at most two dimensions. Formula (8) gives a marking of the unknot with rank three at the displayed triple. A bound uniform over markings is therefore false. A factorization that only uses the two twist eigenvalues, or passes to a specialization where the twists are already identity, does not address the question. Require either a construction of a marking from the original equality or an obstruction surviving every permitted marking. If the proposed cobordism does no more than re-express the matrix, retire it. Do not spend another round refining root asymptotics.

The separate counterexample route remains exact realization of [the fixed column](sections/fixed-column.tex) or a collision with a geometric witness. No new census, contact or publication is part of this decision.

## What changes after §325

The [reflection criterion](sections/mirror-return.tex) recovers the missing geometric cut in the symmetric three-bridge gluing from a single derivative. For a general three-bridge presentation it identifies a necessary and sufficient condition for this step at the cubic root. The reflection must act on the full tangle space as an actual braid there. A unit polynomial gives a formula for a matrix but does not yet supply the action. The [fixed target](sections/fixed-column.tex) separates the matrix question from approximating the vector. Its matrix is excluded at the cubic point. A single conjugated triple twist cannot give its column, even with an arbitrary braid conjugator, by the sign argument in §325.7.

**Next test.** Determine what a genuine Laurent column with unit closure forces about the action of its reflection on other tangles. A test involving only a continuous function of its cubic column cannot suffice. The formal target passes mere column approximation and fails the reflection condition. Alternatively construct a word for the fixed column, allowing mixed signs. On the proof side, even establishing the reflection condition would leave six-moves to control. Both issues precede generalization to higher bridge number.

## The test after §324

**The cubic precision question now has a negative answer.** The [fixed column](sections/fixed-column.tex) has a genuine cubic value that admits no simplifying cut. It satisfies the entire polynomial closing and norm equations. Every finite set of Taylor coefficients at this root, even of the full open column, can be realized by a genuine tangle. The order may depend on the fixed column. At every order a different finite braid is allowed.

**What would count as progress now.** Decide the finite braid realization question for the polynomial vector given by `target()` in [the certificate](checks/fixed.py), or find a structural obstruction to realization that applies beyond this target. A finite realization would be a counterexample by §324.4. Failure would be informative if its proof explains a constraint missing from the approximation. Checking more Taylor coefficients at the same root cannot do this. No implication from arbitrarily accurate lifts to one exact lift is assumed.

**Cost of the current direction.** The construction is evidence against the sufficiency of local tests. It supplies no probability estimate for a solution and no theorem reducing the arbitrary-bridge problem to three bridges. A new round of approximations alone would leave the decisive question unanswered.

## A decision after the first obstruction on actual diagrams

**The weakened cut hypothesis fails.** [§323](sections/jet-escape.tex) gives a proposed proof on genuine three-bridge knots. Given any finite collection of roots of unity and derivative orders, the scalar Jones tests can all return the unknot answers while the marked presentation admits no direction in (9) of §322. The examples can match the unknot on all finite-type invariants below a prescribed degree as well. We force a nonzero next coefficient, so these are not Jones counterexamples.

**What changes.** Retire the critical norm and fixed finite root data as sufficient hypotheses, even in combination. A degree bound derived from the input, or the full polynomial identity, could still matter. Matching the finite tests required larger and larger words. The construction has no fixed braid for which the discrepancy vanishes to all orders.

**Question posed before §324.** Can the cost of removing the discrepancy be bounded from below using the geometry of a marked presentation? For example, consider all lifts of one nonincident specialized state. Ask whether exact equality of the closed Laurent polynomial can be excluded throughout that set. A useful obstruction must work for arbitrary changes invisible at the cubic root. An argument restricted to the special words constructed here would only reprove their nonvanishing. A finite precision bound allowed to grow with the state could give a genuinely different answer. The unproved step remains to force a cut from the full equality and to account for the loss of six half twists.

## The test set after §322

**Keep the goal and change the standard for progress.** A new argument should use the full polynomial one to force a geometric simplification on an actual diagram, or establish that a proposed simplification is impossible. The readiness of a computation or a Lean formalization does not by itself make a question central.

[§322.9, equation (9)](sections/cusp-return.tex) gives a concrete decision point. At a three-bridge cut the open state is a column $x$. A proposed direction $N$ for a new cut has to be null, perpendicular to $x$, and available by moving the closing arcs through the trivial tangle. The third condition has a terminating arithmetic test. It is equivalent to a zero offset for the hyperplane of that direction. The missing statement is **existence** for an actual diagram with ordinary Jones polynomial one.

**What would change course.** First isolate which information from the full identity can force the two sets in §322.9 to intersect. A proof from the norm alone would be useful, but a counterexample to that weaker claim must be an actual braid state. The formal column in §320 is no longer a possible witness. If the approach only recovers equivalence under six-moves, return to the full variable before extending it to larger bridge counts. A six-move can change the knot. Do not scale up a search over directions without a theorem bounding the height. The colored approach stays parked until it can supply the missing transfer from a single ordinary polynomial.

## The six-end candidate is excluded

[§322](sections/cusp-return.tex) changes the decision on §320. At a primitive cube root the formal column can be moved to a point with one zero coefficient and a two-by-two determinant equal to six. Every braid image with that zero has determinant zero by a proposed incidence theorem. The unrestricted braid test uses the action on directions invisible to the ordinary polynomial at that root. It resolves this particular test case without settling detection.

**What is retained.** Subsections 7–8 of §322 give a proposed exact answer for rational three-tangles. Two open vectors agree at this root precisely when the tangles agree up to six-moves. An application to knots must therefore use information that changes under six half twists. An immediate test for a proposed lifting argument is the pair of two-braid closures of exponents one and seven. Both have the same open state at the root. Their knots differ.

**Next question.** Does a knot with the full unit polynomial force a zero for some choice of cut compatible with the given closing arcs? The test must work on actual diagrams and explain why a chosen cut is available. An arbitrary re-presentation which changes the knot suffices for the exclusion, but would not suffice for this step. Even when an incidence is found, equality at one root does not give isotopy.

## A second closure under an extra hypothesis

[§321](sections/power-recovery.tex) achieves the requested transfer when an annular diagram consists of sufficiently many identical pieces compared with the width of a cut. The single ordinary polynomial one then forces the core skein upstairs, and a simple eigenvalue one on a single copy. This uses neither extra colors as inputs nor a prescribed finite set of roots. The repetition controls cancellation because the genus cost in a minimal relation can be charged to its ratios.

**Remaining test.** A general knot need not have a usable period. An artificial repetition made by tying the knot into a single strand yields a local connected sum and the spectral statement is automatic. Look for an intrinsic way to force a second closure on a cut carrying information about the knot. A new numerical cutoff for the same powers would leave the obstacle intact. Even the annular degree by itself misses [a pattern of wrapping three](sections/bigelow-pattern.tex).

## Earlier decision after the two-root comparison

The [two-root comparison in §320.6–9](sections/partial-bar.tex) separates two questions. At either root in isolation an actual braid gives the formal vector. For a single braid to give the whole polynomial vector, the proposed stabilizer theorem would force a change from one specified presentation by powers of twists. At the second root these changes act by point inversions. Even allowing more centers than those known to be geometric, we can exclude any number of them on a single real geodesic. The two-root method by itself leaves general changes of presentation. It does not give a lower bound on the complexity of an arbitrary Jones-trivial knot.

**Why this is a stopping point.** The two root values of the ordinary polynomial alone are already matched by the trace of a three-strand braid with one correction. The new exclusion needs the extra entries of the candidate. Replacing two centers by three, then four, would leave the same missing implication. Resume this calculation only with a principle for unrestricted products or a construction of a single realizing motion.

**Where to invest next.** Treat one ordinary closure and the other closures of the same arcs as a joint geometric problem. A positive result should force new information about at least one of the other closures using only the unit value of the first. It must specify which fact about a classical one-component diagram is lost on the formal column. A negative result needs a realizable vector and an independent topological distinction. Keep the formal vector, the torus presentation and the prime examples of §318 as different controls. Agreement on either a prescribed finite collection of coefficients or a larger polynomial sequence assumed as input does not meet this test.

## What the next idea must explain

**Keep the problem, change the test for progress.** A knot supplies an actual sequence of strand motions. What did we lose by replacing it with a vector of polynomials? The strongest evidence so far cuts both ways.

- **Where recovery works.** [§319](sections/cyclic-fold.tex) shows that a rotation of prime-power order can make a single closure informative. Modulo the prime, all but two planar matchings disappear in the quotient. With a two-bridge quotient downstairs the proposed argument recognizes the unknot directly. The missing assumption elsewhere is the symmetry. A restriction to another family would leave that assumption in place.
- **Where recovery fails.** [§320](sections/partial-bar.tex) constructs a specific formal column with the required scalar data at every value of the variable. At the exceptional marking its three squared norms cannot even sum to zero modulo three. The rotational argument cannot just be applied to this vector. Section 322 now rules out every braid realization.
- **A stronger failure.** [§320.5](sections/partial-bar.tex) supplies a whole matrix for the formal column. Every fixed polynomial identity valid on the indicated conjugates of the half-turn survives, even with derivatives and simultaneous substitutions of powers of the variable. At the fifth root it agrees with actual conjugates modulo every power of five, with the motion allowed to vary. Under the geometric hypotheses of §317 it is outside that exact conjugacy orbit. Searching for more universal polynomial identities of this kind cannot distinguish it.
- **Test resolved in §322.** The unrestricted motion cannot exist. The stronger issue is whether one can force the incidence test in the entire exceptional class of §317. The torus presentation remains an actual control on that question.
- **What would settle the issue.** For disproof we still need a genuine knot, exact ordinary polynomial one and a separate nontriviality certificate. For the proposed bridge descent we still need both the simplifying cut and the passage from invariant states to arcs. Even a complete answer on six ends alone would leave higher bridge counts open.

The colored implication and the proposed alternatives in the audit remain available. The census, manuscript freeze, contact plan and publication workflow in the attached decision sheet were proposals. The working choice here is theory with targeted exact tests, a single current draft, and no outward action.

## Decision after the audit and the joint test

**Keep the goal. Stop treating a new reduction as evidence that a solution is close.** Claude's audit covered the draft through §203. The strongest later change is a candidate descent starting with the *ordinary* polynomial and one specified extra test. We have not found a way to obtain the extra test. This remains a low-confidence route to a full solution.

### What changes in the work

The audit identified a real failure of prioritization. Several arguments establish what stronger data would imply and then require us to recover those data from the ordinary Jones polynomial. That recovery is often the entire problem. The [correction record](CORRECTIONS.md) covers separate issues of mathematical accuracy.

| Route | Decision | Evidence that would change it |
|---|---|---|
| Ordinary polynomial to a simplifying cut | First priority. Test whether the full identity constrains an actual change of the closing arcs. | A move that strictly decreases a stated measure, or an obstruction that survives every allowed motion. |
| Disproof by two distinct tangles | Keep one exact test available. See [§312](sections/three-tangles.tex). | Equal bracket vectors up to framing, with an independent certificate that the marked tangles are different. A coincidence in one representation or at one parameter does not qualify. |
| More colors, AJ recurrences or higher Taylor precision | Park as primary routes. | A deduction starting with the exact ordinary value one that supplies the first missing color or forces a geometric restriction absent from the existing controls. |
| Lean and exposition | Keep the argument reproducible. Prioritize the step whose failure would change the conclusion. | A checked input to a disputed implication, a correction, or a proof that removes an assumption. |

For the next decision record the strongest consequence obtained from the ordinary equality, the first unresolved step, and the example that best tests it. If that step has only been renamed, change direction. Neither the proposed census nor a new publication process is part of this decision.

### What to pursue

Take a knot in bridge position. Draw one half as the standard closing arcs $w$. The other half is a system $T$ of trivial arcs with a possibly very complicated marking. Its bracket vector $x$ can be calculated from its diagram. The Jones polynomial supplies a single pairing against $w$. It does not give all the entries of $x$.

[§314.9](sections/half-turn.tex) separates two issues in the full conjecture.

1. Can we move the ends, by a motion extending over the actual closing arcs, so that a full twist of the first three points preserves the other half's vector up to the specified framing? There is a single scalar test. Glue that half to its mirror with the twist inserted. Its reduced bracket, multiplied by $A^6$, should be $d^{m-1}$ for $m$ bridges and $d=-A^2-A^{-2}$. This is the new equality we need to get from $V=1$.
2. Does that fixed vector imply fixed arcs? A sufficient test uses hyperbolic knots formed by gluing one half to its mirror after a half-turn of the entire sphere. At each fixed odd bridge count bound the Seifert genus among such knots with polynomial one. The bound can depend on the bridge count and can be arbitrarily large. A collision of two marked rational tangles would violate the bound, by a pair of fixed motions that drive up distance. This is a conditional argument. We have no collision.

The two together give a sphere meeting the knot twice. Cutting it apart replaces the knot by two knots with polynomial one, each with fewer bridges. This gives an actual induction. On six ends the first step is simply to kill the coefficient of $(16)(25)(34)$ as an entire Laurent polynomial. A second entrance to this problem is the integral reflection in §314.2. A certificate that it cannot come from a braid for an actual input would refute detection.

### Decision after the fifth-root test

Under the hypotheses of [§316](sections/fibonacci-cut.tex), [§317](sections/fibonacci-fiber.tex) gives a proposed restriction on **every** three-bridge presentation with ordinary Jones polynomial one. Once we allow fifth powers of Dehn twists, only the standard gluing, one marked presentation of the torus knot $T(3,4)$ and its mirror remain. The latter two cannot be moved to the standard gluing even at this root. Thus one root alone fails the first test. The full polynomial distinguishes the displayed representatives, but we still lack a constraint on their entire classes.

**Test result.** [§318](sections/fifth-correction.tex) asks whether more precision supplies the missing zero. In the specified three-strand subgroup two fifth-root coefficients together with the determinant value exclude the exceptional correction. In the larger group of insertions, the proposed construction produces a prime knot of bridge number three for each prescribed finite precision. It has polynomial different from one, yet agrees with one through those orders at $1$, $-1$ and the primitive fifth roots simultaneously. The construction also matches finite-type invariants to any fixed order. The dependence on the earlier geometric preprint enters when interpreting the position of the resulting gluing, independently of this construction.

**Outcome of the test on the whole circle.** [§320](sections/partial-bar.tex) gives a single integral vector satisfying the closing equation and norm as Laurent identities as well as the exceptional specialization. Its entries need no poles or limiting process. Two coordinate conjugations temporarily violate an integral divisibility constraint, then repair it. We know of no single motion realizing their combined effect. Stop trying to obtain a contradiction from the scalar equations, integrality and that specialization in isolation.

**What counts as a step toward the goal.** Demand either a consequence of exact $V=1$ for the actual gluing, or a construction with exact equality and a separate witness that the knot is nontrivial. Formal solutions of the matrix equations are controls. Even ruling out the two exceptional classes would still leave the standard class and higher bridge counts. Proof extraction and formal checks serve the argument that addresses the missing implication. The number of sections or formal declarations does not measure closeness to detection.

### What changed on six ends

[§315](sections/paired-lift.tex) reaches the whole reference vector in a completion. At **every** prescribed order there is an actual motion matching the five entries to that order, simultaneously at both signs over the integers. One can even construct these motions compatibly. Conversely the closing row recovers the ordinary polynomial. This settles the approximation problem on six ends.

The exact gap is easier to see on the unknot itself. At any chosen precision there are actual presentations indistinguishable from the reference at that precision, and the cost of recovering a single exact zero is unbounded. Here a block may use arbitrarily many of the specified passes on any two tracked labels. A new lower bound uses the distance to a plane in a projective ball at a different root of unity. The argument allows all previous approximants to be changed within their precision. It puts no lower bound on a method that makes a better choice at each step.

### A test on actual marked arcs

[§316](sections/fibonacci-cut.tex) proposes a geometric statement about the orbit of the closing arcs. It relies on [Ng's work on six Fibonacci labels](https://hexagonmath.org/pdf/2612.12609v1#page=1). An equality of two projective cup states at this one root would force their tangles to agree after inserting fifth powers of Dehn twists. The argument uses the incidence of actual boundary surfaces. A formal vector of the same norm would not give that incidence.

For a six-end knot with Jones polynomial one, the next question at this root is concrete. Do the two marked halves admit a common cut into triples after these powers are allowed? If they do, the argument gives a standard presentation modulo the powers. A counterexample to that implication on an actual knot with the **whole polynomial** equal to one would refute detection, using the uniqueness of the bridge presentation of the unknot as in §314. Merely testing the value at one root cannot give such a counterexample. Even a positive answer leaves the problem of removing the powers. Prioritize the passage from one scalar to a common cut, and require an argument to distinguish the powers if it claims a result for actual isotopy.

### Where to spend the next effort

Keep the target of one exact zero. Stop increasing Taylor order. Stop limiting the number of times a procedure needs to involve the third label. A useful next step would recover a coupled move from the input that shortens an intrinsic distance **and** controls the Laurent data left over. One possible falsifier is to keep the specialization in §315.8 fixed while moving the Laurent entries. If the proposed distance cannot see this motion, it needs a second control before it can support induction. An alternative result would be a certificate that an actual input cannot meet the required hyperplane even after unrestricted moves.

The previous joint pairing does not yield an obstruction from its determinantal ideals. With unit pivot $\langle w,\beta b\rangle=1$, the map on the second argument
$$
 [y]\longmapsto \beta y-\beta b\langle w,\beta y\rangle
$$
identifies the module modulo $Rb$ with the kernel of $\langle w,-\rangle$ over the Laurent ring. The inverse sends $a$ to $[\beta^{-1}a]$. The remaining pairing is fixed up to this integral change of coordinates. Any useful obstruction here must remember which changes come from the actual arcs.

**Stop rule.** Do not expand the paper or the Lean library just to preserve more consequences of the same missing hypothesis. Require a proposed argument to produce a move, a new constraint on the exact orbit of an actual input, an independent certificate of failure, or a correction. A conditional argument should explain how it reduces the work still needed. For this test, if all the information survives replacing the closing-arc group by arbitrary isometries, check that this replacement has not erased the problem. If the argument only works after assuming a second trivial closure or equality of extra colors, park it.

## Previous test after one-label recovery

These earlier tests motivated the change of direction above. Colored results remain useful where their extra input can be justified on actual knots.

### What actually moved

* [§310](sections/return-path.tex) transfers the problem to a graph of actual knots. It still cannot produce an allowed edge.
* [§311](sections/signature-shift.tex) supplies the control against finite measurements. Even prescribing a finite list of root values and derivatives can leave the signature nonzero. The example depends on the list.
* [§312](sections/three-tangles.tex) isolates one missing operation. On a knot drawn with three bridges, alter the arcs on one side without changing the knot so that one specified extra full-twist closure also has polynomial one. The question allows choosing which of three extra tests to pass. Even an affirmative answer leaves recovering the other tests, recognizing the tangle, and passing to more bridges.
* [§313](sections/one-label.tex) recovers an arbitrarily long word when only one label moves. It also gives an actual unknot where **no** choice of that label can work, even with unlimited passes. Every first step strictly increases both affected spans. The input for reconstruction is the *open state*, computable from the diagram. The ordinary polynomial gives its norm relation and the interpretation of the target. It does not force the target to be accessible by this procedure.

### The joint test proposed after §313

I would put the effort into finding a constraint that uses the way a **single classical knot** realizes all the different cuts of one diagram. A Laurent vector meeting the norm equation can be studied without ever mentioning how the strands join. That is the information most in danger of being lost.

Here is a concrete first test. In the reduced pairing put $S=\langle w,\beta b\rangle=1$ with the writhe correction included. Knowing both $\beta b$ and $\beta^*w$ still misses something. Multiplying $\beta$ on either side by a change fixing the respective closing arcs moves just one of the two vectors. Test what remains by varying the two exteriors *together*. Form the integral pairing

$$
 C_\beta(x,y)=\langle x,\beta y\rangle-
              \langle x,\beta b\rangle\,\langle w,\beta y\rangle .
$$

It vanishes on the row $w$ and column $b$. This is ordinary elimination at a unit entry. There is no division by a nonunit polynomial. Its rank over the field is automatic, and the two boundary vectors can move independently. So neither rank nor two separate calculations on the ends would be enough. The question is whether the **same braid** forces a compatibility among the remaining entries that rules out a positive minimum of the three test errors over all changes on the closing side. For example, measure the error by the sum of the squared coefficients of $B_i-1$ over the three labels in a centered presentation. The minimum exists by integrality. Even proving that some presentation has one vanishing term would be a step. This is a question, with no such relation yet known in this project.

**Controls and reasons to stop.** The proposal must explain how it escapes the twelve-pass example of §313 without being supplied its undo word. It must identify where it uses exact equality over the Laurent ring, so the finite comparisons in §311 cannot substitute for it. Finally, if replacing the intermediate crossing sequence by an arbitrary isometry with the same two boundary vectors preserves every step, check whether the supposed new condition is already a consequence of the Gram matrix. Moving the cut and preserving the pairing alone give no information. Stop the line if that is all it gives. Do not start a sequence of larger fixed move budgets.

A positive advance is an implication forced on actual knots by one polynomial, or a procedure proved to reduce an arbitrary putative obstruction. A negative advance is an exact, realizable discrepancy with an independent certificate. A test that rules out one proposed mechanism belongs with its failure record. It does not increase our estimate that detection is true. Lean should target the algebraic or geometric step where a proof could fail. It cannot replace the missing realization argument.

## Earlier decisions and dependencies

I would keep the goal and change what qualifies as progress. The earlier program often replaced the one observed polynomial by a sequence of colors, a family of fillings, or a whole open state before extracting topology. Even a correct calculation after that replacement can leave the hard step completely untouched. I would now require an argument for the replacement itself, starting with one ordinary Jones equality.

**The move I would keep.** In [§310](sections/return-path.tex) the graph is defined without reading Jones polynomials. The vertices are knots of determinant one. Allow a crossing change only if some rational tangle in the crossing ball would give the unknot. That tangle need not be one of the two crossings. The conjecture is equivalent to asking whether each prime knot with $V=1$ can reach the unknot in this graph. It is not necessary to assume that intermediate knots have polynomial one.

The insight is that changing diagrams need not destroy an obstruction. The difference $t^{3\sigma/2}V-1$ propagates its vanishing away from the unknot. The exponent of two dividing an instanton rank then selects a whole component unable to reach the unknot if a nontrivial row with zero difference exists. The geometric input here is the **availability of a rational unknot filling**. The rank argument cannot manufacture it. [Which steps Lean checks](REVIEW.md).

**What I would drop.** A fixed neighborhood of a diagram cannot be the basis of the proposed simplification rule. In [§309.5](sections/grid-exchange.tex) even an unknot can change to a trefoil under every shortest end swap on both axes. The obstruction to the first reduction in size lasts arbitrarily long even if switches preserving the second Conway coefficient are free to use. More counting of such swaps will not fix this.

**A target from the graph.** The graph suggests a weaker question on actual tangles. If a prime knot has $V=1$, must it have zero signature and at least one presentation as a rational replacement on the unknot, with either endpoint matching allowed? The signature question also has a formulation via the Casson invariant of the double branched cover. An implication which presupposes that the cover is already surgery on a knot in the three-sphere misses the second question. Even affirmative answers would leave a separate problem about knots one band move from the unknot, specified in §310.4. A useful disproof would need an exact knot and a certificate. A formal vector or a different approximate knot at each precision does not qualify.

**Outcome, [§311](sections/signature-shift.tex).** No finite list of values and derivatives at roots of unity supplies the signature step, even on prime three-bridge knots. This holds for the full five-strand operator before closure, with any bounded degree of finite-type information added. The braid depends on the list. In fact **exact agreement of that full operator is impossible for this construction**. Its action on words with a single occupied position recovers Burau, and a second closure would have Alexander polynomial one and hence signature zero.

**A smaller exact question.** A six-point closing diagram tests a single entry of a pairing. Three additional tests, each inserting one full twist next to a different cup, recover the entire matching vector when the four Jones polynomials are one. The fourth test suffices for a five-dimensional vector because of a Laurent divisibility argument. See [the proof](sections/signature-shift.tex) and [the Lean calculation](lean/FourClosures.lean). A braid shifting signature by eight while preserving this vector would disprove detection. It could not give equality on the full five-strand operator.

**Two fixed witnesses, [§312](sections/three-tangles.tex).** [Kwon's Conjecture 4.10](https://arxiv.org/pdf/1401.7259v2#page=23) asks whether the five bracket entries, up to framing, distinguish rational three-tangles. The implication from detection through three bridges to this question was already available from [§300.1–2](sections/cup-covers.tex). The improvement is that two fixed closures of the second tangle suffice after standardizing the first. One would be a nontrivial knot with at most three bridges and polynomial one. This avoids needing a braid acting trivially on the entire space. The proof recovers the integral meridian classes with two determinant tests. It uses Property P to find an actual common separating disk. It does not prove that there is a collision.

**The experiment.** Keep the closing arcs fixed. Allow moves extending over their ball. They preserve the knot. For six endpoints, ask whether $V=1$ forces some such presentation to pass all four tests. This is a necessary condition by the uniqueness of the unknot bridge splitting. For a direct obstruction, look for an invariant of these changes which differs from the standard value on an actual braid with unit closing coefficient. For a positive argument, explain how one equality forces improvement under an allowed change. The example in §311.8 passes three tests exactly, fails the fourth even with arbitrarily accurate prescribed root data and is repaired by undoing the braid across the closing arcs. Any rule that classifies this particular presentation as a counterexample fails immediately.

**Outcome, [§312.7–11](sections/three-tangles.tex).** There is a direct transfer from the closed polynomial to the open state at low order. One change of the closing arcs makes the reference and actual knots agree through the first derivative at both signs for **every exterior tangle** that closes the reference to a knot. One mixed term is essential. But the argument only uses the finite information in (3). It would work even on the nonzero-signature examples of §311. Moreover on an actual unknot, keeping three additional derivatives perfect after each centered pass can make it impossible to repair the remaining Laurent error. Stop treating higher precision or preserving perfect derivatives as a strategy for exact equality.

**Question tested in §313.** Demand just *one* new exact row from $V=1$ on a six-plat, while allowing other rows to get worse. In the notation of §312.11 the target is a marking with $B_i=1$ for at least one $i$. The single-twist formula makes this a statement about a second actual knot. An affirmative answer would still leave assembling all three rows and identifying the geometric tangle. A negative answer on an actual braid would obstruct the unknot, since an unknot has a standard presentation.

**A necessary test for any new idea.** The last construction of [§312.11](sections/three-tangles.tex) produces unknot presentations that need arbitrarily many elementary passes to reach even one new exact row. The bound allows unlimited cup twists and cyclic relabeling. Start by explaining how the full Laurent coefficients, without the history of the diagram, could select an unbounded sequence of moves. A fixed menu of local repairs cannot work. An arithmetic obstruction to ever reaching the required row must distinguish an actual knot from these presentations of the unknot. A vector satisfying the norm relation without a braid realizing it is insufficient.

**Motivation for that test.** I would spend the next effort on extracting a geometric operation from cancellations in the full polynomial. Before trying to decrease a number, check whether presentations of the unknot can make that number arbitrarily large. The test is whether a move can be selected from a complicated input and justified to improve it, possibly after intermediate increases. Stop if the proof assumes a second exact row, uses only a finite list of scalar tests, or simply reverses a known construction. The three-bridge restriction is a test of a mechanism. A successful argument here would still need a way to treat arbitrary bridge number.

**Success conditions.** An orbit obstruction on an actual knot of polynomial one would prove nontriviality. A genuine vector collision can instead be certified by different disk sets. An argument that the desired presentation always exists would leave Kwon's question. Even resolving both would leave the passage to arbitrary bridge number. This is a way to attack the loss of information in closing strands, and an independent opportunity to disprove detection. It is not an estimate that a solution is close.

**Stopping rule.** Do not add more consequences of the graph criterion without an argument producing a move, excluding an entire obstruction, or extracting a candidate. The ordinary equality has to do work specific to the unknot value. A new criterion by itself cannot be counted as progress on proving its unproved direction.

## Earlier tests of the proposed descent

The December audit was right about the principal risk. An implication about more information than $V_K$ can be difficult and true while leaving the original problem unchanged. Even the present criterion in [§308](sections/cut-ports.tex) is conditional. This is how to judge the next attempt.

| Proposed advance | What it must deliver | What would make me stop |
|---|---|---|
| Positive proof | Start with **one** knot with $V=1$. Force a simplification preserving both $V=1$ and nontriviality, or exclude a minimal witness by a contradiction. | The argument assumes a long twist, a second color, or a family identity without obtaining it. |
| Negative proof | Construct an exact loss of information in an ordinary Jones tangle vector that can be closed to an unknot on one side and a knot with a certified obstruction on the other. | The discrepancy only survives in a formal skein module or the equality holds in every requested finite approximation with the diagram changing each time. |
| Verification | Test the strongest implication on a control that satisfies every input except the one purported to do the work. Formalize the step that could fail. | The formal argument starts by assuming the missing implication. |

**Priority.** The next question is how to use exact cancellation even when *every slot has length one*. A minimal witness may have that form. Stop expanding the sign calculation until there is a source of information in this case. In parallel an exact collision of closing-arc vectors with different extending colorings would justify reopening the disproof direction. Neither an additional upper bound on a stronger invariant nor a new test through a fixed order clears either threshold.

**Result of the single-crossing test.** [§308.7](sections/cut-ports.tex) rules out a tempting proof even with the entire Jones polynomial equal to one. Draw the medial of the pentagonal prism and choose descending crossings. This is an unknot. Its diagram rank is six. No sequence of Reidemeister moves reaches lower rank while keeping rank at most six, even with arbitrary crossing changes. The rank here is the crossing count plus one minus the maximum number of circles obtained by smoothing the diagram. Recompute it at every step. The minimum over all diagrams of the unknot is zero.

**Change of direction.** Stop trying to prove that every Jones-one diagram admits local simplification at unchanged rank. The open issue is whether exact cancellation can force a disk in the knot exterior or a new presentation of smaller rank, allowing larger intermediate diagrams. Explain what selects the disk or presentation using the signs of actual crossings. An early check is to change the overpasses on the prism. This leaves the entire obstruction unchanged and allows even a reduced alternating assignment on the same shadow.

**Why use grids.** There is a cost for which a simplification path is guaranteed for every unknot. In an arc presentation the cost counts occupied pages, or equivalently the columns of a grid. [Dynnikov, Propositions 5 and 6](https://arxiv.org/pdf/math/0208153#page=13) proves that one can use exchanges and destabilizations all the way down to two. So the obstacle in the prism example has a precise workaround. The new question is whether Jones equality forces the *first* reduction in size after exchanges.

Here is a necessary condition on a smallest counterexample. Take two pages whose arcs share an endpoint and either cyclic interval between them, including the ends. Draw a forward arrow between two pages in this order whenever their four endpoints alternate around the binding circle. There must be a directed path from the first page to the last. Otherwise, within the interval, stably move the pages unreachable from the first ahead of the reachable ones. A reachable page followed by an unreachable one cannot interleave with it. Exchange them if their endpoints are disjoint. If they share an endpoint, stop. Either way we obtain adjacent pages sharing an endpoint, since the last page is the last unreachable one and the first page the first reachable one. These arcs can be merged by a generalized destabilization. Their other endpoints are distinct because this is a knot with more than two pages. This would contradict minimality. The condition must persist after arbitrary exchanges, including exchanges of grid rows.

The path condition is elementary and has used no Jones data. [Droz and Wagner, pp. 1277–1280 and Corollary 7](https://msp.org/agt/2009/9-3/agt-v9-n3-p02-p.pdf#page=19) express the polynomial as a signed count on the same grid. Take a shortest interval between pages sharing an endpoint and a shortest path inside it. There is no interleaving between nonconsecutive pages of that path, since that would give a shortcut. Test whether a choice of grid generators on the path forces a contribution outside the unknot polynomial that survives the sum over all completions and all other choices. Equal signed totals do not supply a local rule pairing the generators. Stop if the argument needs such a rule without deriving it, or sees only one ordering of the pages. This is a research question.

**Outcome, [§309](sections/grid-exchange.tex).** A shortest chain by itself fails, even if the shared ends stay blocked through arbitrarily many elementary exchanges. The completion in subsection 4 is an unknot with two removable curls. Switching either curl leaves polynomial one. This also shows how to use more of the polynomial. On the grids of polynomial one, admit a crossing switch if the cheaper knot smoothing has cost below the fixed starting cost. The switch can replace arbitrarily many ordinary exchanges before a first reduction. Every minimum counterexample would be trapped in a component of this graph, and every adjacent swap strictly decreasing cost from that initial grid would change the polynomial.

**Earlier question.** At a fixed cost $e$, suppose a function on the grids of polynomial one is constant along the allowed edges, and zero on the terminal and cheaper grids. What would force it to vanish at cost $e$? A useful input must relate *different* completions of a local piece, since a single interleaving chain need not give a surviving term. The new formulation keeps the full ordinary polynomial. The path test alone gives no reason for such functions to vanish.

**First dependency to respect.** When the closest pages are separated by just one page and both end swaps are forced interleavings, the two tests can be identical. Label the outside pages $P,R$ and the middle page $Q$. Either swap places $P,R$ next to one another. Merge them at their common end. The resulting chord has both endpoints on the side of $Q$ opposite the shared end, since $Q$ interleaved with both. Thus it can be exchanged with $Q$. The two swapped knots are isotopic, for any exterior. Counting the end swaps as two independent equations would overstate the constraint. Subsection 5 now couples both axes in a single example. This ended the attempt to bound the distance to the first reduction by a constant.

The degree of review matters. The correction record is internal. Machine checks of named lemmas do not certify the diagram arguments. Keep the single manuscript as a record of substantial changes. Do not measure closeness to a proof by the size of the paper, the number of formal statements or the number of completed cases.

## What would count as progress

The [introduction](opening.tex) gives two routes. Fix the reduced, zero-framed convention and write $J_2=V$.

| Statement | What the paper supplies | Missing input |
|---|---|---|
| A. $J_2(K)=1$ implies $J_3(K)=1$ | [§1](sections/color-interpolation.tex) identifies this with $H_1=0\Rightarrow H_2=0$ on actual knots. [§3](sections/whitehead-transfer.tex) interprets it as passing ordinary equality to the first untwisted Whitehead double. | A restriction on the realization of these two coefficients by a knot. The formal expansion allows $H_1=0,\ H_2=1$. |
| B. All colors one implies unknot | The [recurrence argument](opening.tex) identifies a sufficient form of classical factor retention. | Even a complete proof here would need A to reach the ordinary problem by this route. |
| D. $J_3(K)=1$ implies unknot | This is detection on untwisted Whitehead doubles. The pattern is nontrivial on every nontrivial companion. | A proof of D would give a shorter route with A. D is itself an open step here. |

A and D together are equivalent to the conjecture. The proof of that equivalence needs only the first double. For its topology see [Hedden and Watson, Corollary 2 and its proof](https://arxiv.org/pdf/0805.4423#page=5). Their detection result concerns Khovanov homology. The iteration theorem gives another route via A and B.

The [proposed rank bound of thirteen](sections/eleven-main.tex) constrains a putative counterexample if its comparison inputs hold. It supplies no upper bound. Likewise [§289](sections/sum-squares.tex) gives a cost for a Whitehead double. Another lower bound would need a contradicting upper bound or a genuinely different implication to change our position.

## One experiment in theory

[§300](sections/cup-covers.tex) starts with an identity of **all** closing-arc coordinates of a braid, up to scale. A general knot with $V=1$ supplies only one scalar. The stronger input is intentional. A failure of the implication below would produce a counterexample to the original problem.

1. Give every meridian the same parity. The exact identity forces the first integral homology of that double cover of the link exterior to agree with that of the covering graph, including the marking.
2. Track the meridians independently in $(\mathbb Z/2)^m$. **Does the full Laurent identity force every moved pair rim to have zero binary edge chain in this cover?** Equivalently, is $D_1=0$? This is a possible disproof test. One surviving edge chain under the exact identity suffices to disprove Jones detection via the merging argument.
3. If the implication holds, identify a way to repeat it on the next cover. The full tower detects every nontrivial rim word. A proof through its first stage alone would leave later covers open. Even full control of this tower would settle only this particular route to a counterexample.

The control in §300.4 defeats any proposed proof using a fixed number of Taylor coefficients at $+1$ and $-1$ uniformly in the number of pairs. Its first mismatch at order $k$ also rules it out as an exact counterexample. The next positive idea would need to use the full polynomial or explain why the required precision depends on the number of pairs. The elementary cover has a concrete algebraic model, the ring with independent square-zero variables $s_i$. A test that identifies the variables at the start discards the mixed term exhibited in the proof.

### Outcome and decision

[§301](sections/cup-paths.tex) answers the filled version of question 2. The Taylor expansion of the whole vector through order $m-1$ at one forces the expected homology after filling. The exterior loses precisely the dimension spanned by the lifted branch curves. Order $m-1$ is optimal for the filled conclusion, yet can miss a one-dimensional loss in the exterior for every $m\ge4$. Even the two intermediate conclusions about homology together leave a gap, as [one three-pair example](checks/rim-paths.py) shows.

Set aside further cover calculations unless there is an exact candidate or a mechanism connecting the ordinary polynomial to the missing geometric information. An exact vector identity with a nonzero branch class would disprove detection. A proof of vanishing for those classes alone would still start from a stronger hypothesis than the one in the conjecture.

## Earlier proposal on the cost of finite tests

**Find out whether the cost of passing the tests must grow.** [§303](sections/move-lift.tex) gives a proposed alternative reaching the original conjecture. At stage $j$, require equality to one in $(\mathbb Z/j!\mathbb Z)[q]/(q^{j!}-1)$. Also require that for some even $P\le j/2$, the knot cannot be unknotted using isotopy and insertions or deletions of $P$ half twists. The cost $b_j$ is the least number of independent cycles in any smoothing graph of such a knot.

- [§302](sections/finite-transfer.tex) supplies prime knots passing the ordinary test and failing a single third-color test. This makes the cost finite at all large stages. Those witnesses all have determinant greater than one. They do not satisfy the exact hypothesis.
- [§303.2](sections/move-lift.tex) converts enough precision relative to the cost into exact equality on a possibly different knot in the same move class. A single low-cost witness satisfying the displayed bound there would disprove detection. The construction preserves the obstruction to unknotting, with no assertion that it preserves primeness.
- If a counterexample exists, a fixed finite knot group coloring keeps it distinguishable at every sufficiently late stage. The least cost then stabilizes. If detection holds, the cost grows at least on the scale $\log j/\log\log j$. **Neither behavior has been established.** Proving even unboundedness along a subsequence would suffice by this argument.

### What the two new tests rule out

[§304](sections/six-transport.tex) supplies witnesses to the *finite* conditions at every stage $j\ge12$ with a single bridge bound, $P=6$, Alexander module zero, and a knot group mapping onto $S_5$ with meridians sent to transpositions. Every prescribed finite-type cutoff is allowed. The braid can even agree with the identity at the level of the full ordinary matrices over the specified finite rings. The braid changes with the requested tests. This settles one choice of cost. The bridge count can stay bounded. The construction has no such control of the smoothing rank.

There is a sharp target on actual braids. Two exactly proportional Jones cup vectors whose sets of extending transposition colorings differ would disprove detection by [§304.5](sections/six-transport.tex) and [§300.1](sections/cup-covers.tex). Every finite approximation to that collision can occur. On the proof side this target only concerns whole vectors, a stronger hypothesis than scalar equality for a single knot.

[§305](sections/plat-alternant.tex) allows finitely many polynomial tests over a common finite field, each reading arbitrary positions of the full coefficient sequences in finitely many colors. Even prime knots with this coloring and Alexander polynomial one can match all those readings. The argument does not give equality of the entire Laurent polynomial modulo a prime. In characteristic zero the signed identity excludes separation by a polynomial vanishing on all the colored witnesses and nonzero on the unknot. It allows the opposite direction of vanishing.

**Decision.** Keep the question about smoothing rank. Stop strengthening the list of finite tests unless the proposed test imposes a bound on that rank or supplies a way to use exact equality. An exact collision with unequal extension sets warrants immediate review.

The immediate proof question is how the cancellations in the ordinary bracket constrain **local twists on the diagram**. Fix the number of independent cycles and an even move length. Compression leaves an integer vector of twists. The coefficient equations in §303.2 constrain its residues. Does their cancellation force a sequence of moves to the unknot? The arithmetic supplies a new diagram with exact equality. A rule for realizing the cancellations by isotopies or moves would be the new geometric input. Test any proposed rule on the actual two-component Jones-trivial links in the earlier ledger and explain where connectedness enters. A more efficient bound on the same arithmetic alone would leave the question intact.

### One consequence on the original diagram

[§306](sections/cut-signs.tex) uses the full ordinary polynomial of a single knot. Separate terms whose powers cannot overlap. The twist lengths can then permit auxiliary sign changes that preserve the cleared identity. Mark the negative edges on the dual of the smoothing graph after combining parallel edges. The marked edges cannot connect that graph. More generally, if there is at least one marked edge, the intersection and twist form must become singular when restricted to potentials constant on the marked components.

When there are exactly two components and the smoothing rank is at least two, this gives a simple cycle of total twist zero. Its ribbon is an annulus on the spanning surface about an unknot with framing zero. Surgery in the four-ball lowers the first Betti number by two. At rank at least three the next coefficient limits how the cycle pairs with the rest of the graph. If two of the four vectors in §306.5 are nonzero, both must be differences across individual bridges. They record algebraic intersections only. [§307](sections/cut-freeze.tex) freezes the individual class totals on that cycle. The tetrahedral diagram in subsection 4 passes the determinant and total twist tests but fails at order four.

**What is still missing.** The algebra does not ensure a useful sign change. In a one-crossing-per-slot drawing all coordinate rows are short, so the test is silent. And the disk supplied by the annulus can meet other bands in the three-sphere. Even a disk in the exterior would simplify the surface, leaving the knot itself unchanged unless the simpler surface supports a further step.

### A move and a reason to stop here

[§308](sections/cut-ports.tex) addresses descent directly. After minimizing rank and slot count, at rank at least three the two-component condition forces the binary intersections with the cycle to be recorded by just two actual twist slots. If individual signed half twists around the cycle alternate, the two groups of arcs separate by height. A sphere allows us to move twists from one slot into the other and erase a slot. Odd transfers can change the knot by mutation. The argument is valid for a minimum over **all** counterexamples.

There is a second, independent test for this move. Fix the two transverse disks and the annulus over the cycle inside a neighborhood of the surface. In the complementary handlebody the least genus completing these pieces is the stable commutator length of their oriented essential boundaries minus half the number of trivial boundary loops. Genus zero is sufficient for the move. The tetrahedral diagram in §308.5 has determinant one and a whole constant Jones family, yet this prescribed genus is positive. The constant polynomial differs from one.

The last obstruction in §308 uses the mixed coefficients of a spanning-tree polynomial modulo two. No change of presentation retaining the same rank and all independent old twist parameters can give the nontrivial sign identity uniformly. A uniform method for adding inverse twists misses the issue. The diagram needs information specific to its actual polynomial. This leaves **both coverage and general descent open**.

### Controls on other routes

1. A colored proof must explain why *one* is exceptional. [§30](sections/dubrovnik-ideal.tex) separates knots at other common ordinary values. [§302](sections/finite-transfer.tex) shows that even at one, imposing arbitrarily many but finitely many ordinary tests over finite rings forces exactly the old divisor. There is no uniform continuity argument giving the third color at every finite target. [§167](sections/dyadic-insert.tex) separately addresses whole-polynomial congruences modulo powers of two.
2. The elementary formal control $H_1=0,\ H_2=(q+q^{-1}-2)^r$ illustrates the limited force of a fixed Taylor order. It already fails the root conditions of §30, for example at a primitive sixth root. Use the stronger control in [§83](sections/joint-lift.tex) instead. For $r\ge1$, $f=1+M(q)(q-q^{-1})^{2r}$ meets its conditions at the signs and the eighth root and starts differing from one in order $4+2r$ at one. The ordinary series is one in that completion. No single knot with that full pair is asserted.
3. Keep the cover calculation parked under the condition above. The AJ route needs information beyond the first color transfer. Return to it for detection only with a specified way to supply that information.

## How to decide whether to continue

- Start a direction by giving the unproved implication it would change, the precise input from a knot and a control that could invalidate it. Check the earlier ledger and the working notes for the same argument.
- On the proof side, require an explanation of why the input $V=1$ is exceptional. [§46](sections/satellite-probes.tex) has actual knots with equal ordinary polynomials and unequal third colors. A universal reconstruction of $J_3$ from $J_2$ fails.
- On the construction side, require exact equality and a separate geometric witness of nontriviality. The two may be proved with different tools.
- Stop a route when each new conclusion still assumes the same missing bridge. Keep useful Lean lemmas with their hypotheses visible. A new abstract calculation or an expanded list of examples does not by itself advance detection.

The external AI audit examined an earlier revision through §203. [Corrections and scope](CORRECTIONS.md) distinguish its findings from the later work. [Review guide](REVIEW.md) lists the formal and paper obligations. No human specialist review or priority claim is implied.

## The test after §330, now decided in §331

[§329](sections/reverse-pair.tex) puts the Euler sum and a proposed detector on the same cube. Asking whether every nonzero detector forces a nonunit sum still asks the full conjecture. A smaller question is when a single coefficient cancellation is realized by the actual differential. The long-distance example in §329 rules out requiring short entries of every homotopy.

[§330](sections/mixed-faces.tex) extracts a cycle restriction from $V=1$ alone, on every nonempty reduced diagram. The planar count makes (5) work simultaneously over many crossing choices. For a forest $F$ of reversed edges, the cancellations below the first mixed contribution lift to the actual reduced complex. At the boundary $g=2$, §330.7 now identifies the connecting map by restricting to diagrams with a single cycle. Its rank is the number of independent tight cycles after contraction and simplification. The proof uses smaller diagrams as restrictions of a complex. It never assumes their Jones polynomials are one.

**Next proof target.** In this same setting let $a$ be the dimension of the binary cycle space of the simplified contraction. Let $d$ be the dimension spanned by tight cycles. Let $S$ be the signed subset count on the left of (7). The single polynomial gives $S=a$, since the dual of the forest has only loops. The map calculation gives homology of rank $a-d$ at the first possible height of this row. Does $S=a$ force $d=a$? A sufficient inequality would be $S\le d$. This is a question about cycle dependence in a plane graph, with no knot detection statement among its hypotheses.

**Why try cut theory.** In the dual graph give positive edges weight $1$ and forest edges weight $-1$. A bond corresponds to a simple primal cycle. No pure negative cycle exists, pure positive cycles have length at least two, and mixed cycles have signed length at least two. Every nonempty cut splits into bonds, so tight cycles correspond to mixed cuts of minimum weight two. This turns the rank question into one about minimum cuts with signed capacities. The familiar uncrossing argument needs care. On a plane four-cycle with each side doubled and positive, put one negative edge on each diagonal, drawing one outside. Two adjacent pairs of vertices sharing one vertex give crossing cuts of weight two. Each singleton has weight three, so intersecting and taking the union lose tightness. This is a control on a graph argument only. No knot realization is required for this warning.

**Check before extending.** In the doubled-side square in §330.5, there are three contributing subsets and two lifts of the same cycle, yet $S=d=a=1$. Merely counting lifts would already fail there. A plane knot diagram with $S=a>d$ would refute the proposed implication. It would not refute Jones detection. In that event require a specific use of the rest of the polynomial before extending the calculation.

Even success would remove only one homology group. A general proof must also treat lower signed lengths, the remaining degrees and the passage to topology. A cycle in the subgraph can enclose omitted bands in the original drawing. No crossing reduction is established.
