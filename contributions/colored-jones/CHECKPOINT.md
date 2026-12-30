# Jones detection after the December review

**Decision, 30 December 2026.** The goal remains a proof or a verified counterexample for knots in the three-sphere. We have neither. Much of the paper explains what follows *after* acquiring more information than one Jones polynomial. The immediate question is where that additional information could come from.

## Decision after the audit and the joint test

**Keep the goal. Stop treating a new reduction as evidence that a solution is close.** Claude's audit covered the draft through §203. The strongest later change is a candidate descent starting with the *ordinary* polynomial and one specified extra test. We have not found a way to obtain the extra test. This remains a low-confidence route to a full solution.

### What to pursue

Take a knot in bridge position. Draw one half as the standard closing arcs $w$. The other half is a system $T$ of trivial arcs with a possibly very complicated marking. Its bracket vector $x$ can be calculated from its diagram. The Jones polynomial supplies a single pairing against $w$. It does not give all the entries of $x$.

[§314.9](sections/half-turn.tex) separates two issues in the full conjecture.

1. Can we move the ends, by a motion extending over the actual closing arcs, so that a full twist of the first three points preserves the other half's vector up to the specified framing? There is a single scalar test. Glue that half to its mirror with the twist inserted. Its reduced bracket, multiplied by $A^6$, should be $d^{m-1}$ for $m$ bridges and $d=-A^2-A^{-2}$. This is the new equality we need to get from $V=1$.
2. Does that fixed vector imply fixed arcs? A sufficient test uses hyperbolic knots formed by gluing one half to its mirror after a half-turn of the entire sphere. At each fixed odd bridge count bound the Seifert genus among such knots with polynomial one. The bound can depend on the bridge count and can be arbitrarily large. A collision of two marked rational tangles would violate the bound, by a pair of fixed motions that drive up distance. This is a conditional argument. We have no collision.

The two together give a sphere meeting the knot twice. Cutting it apart replaces the knot by two knots with polynomial one, each with fewer bridges. This gives an actual induction. On six ends the first step is simply to kill the coefficient of $(16)(25)(34)$ as an entire Laurent polynomial. A second entrance to this problem is the integral reflection in §314.2. A certificate that it cannot come from a braid for an actual input would refute detection.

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
