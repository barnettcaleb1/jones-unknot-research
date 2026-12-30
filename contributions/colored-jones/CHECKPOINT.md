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
2. Track the meridians independently in $(\mathbb Z/2)^m$. **Does the full Laurent identity force every moved pair rim to have zero binary edge chain in this cover?** Equivalently, is $D_1=0$? This is the next implication to attack. One surviving edge chain under the exact identity suffices to disprove Jones detection via the merging argument.
3. If the implication holds, identify a way to repeat it on the next cover. The full tower detects every nontrivial rim word. A proof through its first stage alone would leave later covers open. Even full control of this tower would settle only this particular route to a counterexample.

The control in §300.4 defeats any proposed proof using a fixed number of Taylor coefficients at $+1$ and $-1$ uniformly in the number of pairs. Its first mismatch at order $k$ also rules it out as an exact counterexample. The next positive idea would need to use the full polynomial or explain why the required precision depends on the number of pairs. The elementary cover has a concrete algebraic model, the ring with independent square-zero variables $s_i$. A test that identifies the variables at the start discards the mixed term exhibited in the proof.

## How to decide whether to continue

- Start a direction by giving the unproved implication it would change, the precise input from a knot and a control that could invalidate it. Check the earlier ledger and the working notes for the same argument.
- On the proof side, require an explanation of why the input $V=1$ is exceptional. [§46](sections/satellite-probes.tex) has actual knots with equal ordinary polynomials and unequal third colors. A universal reconstruction of $J_3$ from $J_2$ fails.
- On the construction side, require exact equality and a separate geometric witness of nontriviality. The two may be proved with different tools.
- Stop a route when each new conclusion still assumes the same missing bridge. Keep useful Lean lemmas with their hypotheses visible. A new abstract calculation or an expanded list of examples does not by itself advance detection.

The external AI audit examined an earlier revision through §203. [Corrections and scope](CORRECTIONS.md) distinguish its findings from the later work. [Review guide](REVIEW.md) lists the formal and paper obligations. No human specialist review or priority claim is implied.
