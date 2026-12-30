# Jones detection after the December review

**Decision, 30 December 2026.** The goal remains a proof or a verified counterexample for knots in the three-sphere. We have neither. Much of the paper explains what follows *after* acquiring more information than one Jones polynomial. The immediate question is where that additional information could come from.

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

## What to try next

Start from a single knot with $V_K=1$. The first question is what constrains **two strands following that same knot**. Two separate copies merely give a product of scalars. Two parallel strands have an additional summand, the color of dimension three. The proposed implication A says that the action on this summand must also be trivial. An argument which silently replaces a parallel by separated copies assumes the desired step.

Use two controls before extending the theory.

1. In [§46](sections/satellite-probes.tex) the knots $8_9$ and $4_1\mathbin{\#}4_1$ have equal ordinary polynomials and unequal third colors. Identify the exact step that needs the value **one** and fails for this pair. This is a test of any proposed rule for passing equality across cabling.
2. In [§1](sections/color-interpolation.tex) set $H_0=1$, $H_1=0$, $H_2=(q+q^{-1}-2)^r$ and later coefficients zero, for any $r\ge0$. This varies the [November test of propagation](https://github.com/barnettcaleb1/jones-unknot-research/blob/9d150c8bdff36c0b3e8698112f0cb1c488e2c95f/archive/collab/SCAFFOLD.md#L185). The third color differs from one by $H_2(Y_3-Y_1)(Y_3-Y_2)$, of order $2r+4$ at one since each difference has order two. Thus agreement can last through any prescribed Taylor order. Name the input from an embedded classical knot that excludes the entire family. No knot realizing it is asserted.

The first useful output would be a restriction on the second coefficient for actual knots on this fiber, with a proof using that input. A proof of A would still leave D. Keep the independent disproof option open if an actual knot violates A or D.

## How to decide whether to continue

- Start a direction by giving the unproved implication it would change, the precise input from a knot and a control that could invalidate it. Check the earlier ledger and the working notes for the same argument.
- On the proof side, require an explanation of why the input $V=1$ is exceptional. [§46](sections/satellite-probes.tex) has actual knots with equal ordinary polynomials and unequal third colors. A universal reconstruction of $J_3$ from $J_2$ fails.
- On the construction side, require exact equality and a separate geometric witness of nontriviality. The two may be proved with different tools.
- Stop a route when each new conclusion still assumes the same missing bridge. Keep useful Lean lemmas with their hypotheses visible. A new abstract calculation or an expanded list of examples does not by itself advance detection.

The external AI audit examined an earlier revision through §203. [Corrections and scope](CORRECTIONS.md) distinguish its findings from the later work. [Review guide](REVIEW.md) lists the formal and paper obligations. No human specialist review or priority claim is implied.
