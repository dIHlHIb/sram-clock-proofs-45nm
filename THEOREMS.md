# Which assumptions give an actual run?

The algebra, compactness, existence and memory implications are kernel
proofs. The real device instance is a mathematical reduction with
external interval tests. The relevant code is [Exist.lean](existence/Exist.lean)
and [Completion.lean](existence/Completion.lean). [BRIDGE](BRIDGE.md)
supplies the model and [INTERFACE](INTERFACE.md) details the comparison
predicates. No JSON, transistor formula or implementation of floating
arithmetic is a Lean axiom or a Lean-verified instance.

## Which theorem applies

Use a finite real coordinate product with its maximum norm. There are
2R+4 coordinates for R rows. The real line is both time domain and
scalar field. All functions in Lean are total. Irrelevant values off
their stated domains can be filled arbitrarily. A command starts at
time zero in its own coordinates.

* `eulerLimit` (line 173) takes a finite-dimensional real normed
  space, 0 ≤ T, any start and a field bounded by K ≥ 0 at **all**
  states on [0,T]. It gives the initial value, a K-Lipschitz path
  and local closed convex chord tests. A derivative equal to an
  arbitrary discontinuous field does not follow. A grid eventually
  contains each fixed pair of times. No assertion of uniform
  convergence of a simulator enters the proof.
* `inclusion` (231) takes the same horizon and initial value and one
  bounded member of F(t,x) at **every** time in [0,T] and state. At
  almost every interior time the whole slice must have compact convex
  values and satisfy `Upper` (225). For each x and ε > 0 this gives
  a common radius for nearby times **and** nearby states within which
  F(s,y) lies in F(t,x) plus the closed ε-ball. The radius may depend
  on t, x and ε. Pointwise continuity in x alone is insufficient.
  The exceptional null set is common to all states. Lipschitz
  differentiability and the chord tests place the derivative in F
  almost everywhere on (0,T).
* `constantCapacitance` (298) separately requires a continuous linear
  equivalence C, a compact D, 0 ≤ T, joint continuity of f on
  [0,T] × D and `Barrier` (290). For every b in [0,T], any continuous
  prefix from the given start in the interior with the within-prefix
  derivative equation C u′ = f on [0,b) must end in the interior.
  This tests b = 0, so an empty interior or a boundary launch fails.
  The result includes within-interval derivatives at both endpoints
  (no unique derivative is implied on a singleton). Time jumps in f
  violate the continuity hypothesis. The column has driven, nonlinear
  total charge and uses the inclusion theorem. Inverting its diagonal
  shunts alone would solve a different equation.
* `boxInverse` (466) needs a finite index type, coordinate bounds
  l ≤ r, joint continuity of Q on [0,T] × B, α ≠ 0, k < 1, and the
  uniform inequality
  ‖x − y − α(Q(t,x) − Q(t,y))‖∞ ≤ k ‖x − y‖∞ for **each** time and
  **every pair** in B = [l,r]. Its output is a continuous clamped
  inverse U on all charges. The lemma alone permits a degenerate box
  and can be vacuous on an empty time interval. These possibilities
  are excluded in the next theorem. A nonsingular Jacobian at samples
  would not supply this global inequality.

## Every argument of `chargeExist` (361)

Here Q(t,x) is total charge in fC, U(t,p) a reconstructed voltage,
and J(t,x) a set of joint stamped inflows in mA. Time is in ps.

| Argument | Obligation | How it is met or could fail |
|---|---|---|
| `hT` | 0 ≤ T | Each actual frame has finite T ≥ 84 ps. Zero is allowed in the lemma and as a prefix. |
| `h₀` | x₀ ∈ int B | Every launch lies in [−90,1120] mV inside [−160,1180]. A clamp-face start fails. |
| `hQ` | Q continuous jointly on [0,T] × B | [Charge seams](BRIDGE.md#branch-audit) and continuous prescribed ramps. A sudden step on a capacitive control could break it. |
| `hU` | U jointly continuous on [0,T] × all charges | Uniform contraction with α = 1/512 and k = 3191/3200. |
| `rangeU` | U(t,p) ∈ B for every p | Coordinate clamping in the fixed-point map. |
| `init` | U(0,Q(0,x₀)) = x₀ | `boxInverse` recovers every x ∈ B on its image. |
| `inv` | Q(t,U(t,p)) = p whenever U(t,p) is interior | At an interior fixed point no coordinate was clipped. Equality for arbitrary exterior charges is unnecessary. |
| `hne` | For all t in [0,T] and y in B some v ∈ J(t,y) has norm ≤ K | A scalar tuple exists on every finger, switches have a defined bounded mode even at a break. The full-domain check bounds all combinations. Empty fibres fail even at an exceptional time. |
| `hreg` | At almost every t in (0,T), `Upper` for J(s,U(s,p)) at all p and compact convex J(t,y) for all y ∈ B | [Closed graphs](JOINTS.md) on time slabs between the finitely many switch edges. The deterministic singleton fails the test on F. |
| `wall` | For every b ∈ [0,T] and every `Balance` prefix lying in B on [0,b], x(b) ∈ int B | The comparison works through the candidate hit itself. A test only at T, or only on paths already known to continue, would be insufficient. |

`Balance` (350) requires x(0) = x₀, continuous x, p(t) = Q(t,x(t))
on the **closed** interval, K-Lipschitz p there and at almost every
interior t a derivative of p belonging to J(t,x(t)). The result is
one such pair and interior membership throughout. It gives neither
uniqueness nor derivatives of voltage. Integration of the derivative
uses the fundamental theorem for absolutely continuous functions
outside Lean. Conversely any admissible absolutely continuous charge
has the same Lipschitz bound on a prefix in B by the uniform inflow
bound. The comparison therefore applies to **all** admissible paths.

A universal implication about prefixes might look empty when no
physical trajectory is known. The proof constructs p first using
the bounded field on **all** charges. Its x = U(t,p(t)) is continuous
and lies in B. For a possible first boundary hit b > 0, the interior
inverse gives the charge identity on [0,b). Closedness extends it to
b. The constructed pair now supplies every field of `Balance` on
[0,b], so `wall` really applies. `stay` (272) uses the least point
of the compact set of violations. It handles b = 0 with `h₀`.
No assumption on subsequent behavior of this prefix occurs.

## From frames to both quantifiers

[Completion.lean](existence/Completion.lean) adds four links.

1. `slabUpper` derives `Upper` after composition with U from compactness
   of the graph on a closed time neighborhood in B. Project the closed
   subset of triples whose speeds stay at least ε from every member of
   the base fibre. Its compact projection misses the base point.
2. `FrameData.complete` combines this with `boxInverse` and `chargeExist`.
   Its inputs are the physical data, horizon, box, launch, continuity,
   contraction, speed, regular modes and closed-prefix wall above.
   No inverse or completed solution is an input.
3. `Window.realLine` and `realCrossings` supply the ordered real line and
   its first and last crossings for a continuous function. Extend
   each finite continuous trace by its two endpoint values.
4. `Duty.realized` takes a circuit, its `Local` laws, physical frame
   data for each ready state and command, and a map recording any
   resulting voltage trajectory as a valid frame and end state.
   Given `Ready` and any list it constructs a `Run`, and proves
   `memory` for every such run. `Duty.witnessed` fixes the initial state,
   word, address and target **before** varying the schedule. For each
   schedule it needs readiness, its frame data, the same recording
   implication and `Exclusion.Tests` on every corresponding trace.
   It proves there is a completion for each schedule, every completion
   there misses the target, and no such schedule satisfies `Local`.

The recording function takes the actual terminal voltages and retains
the fixed parameters. Frame observables come from the whole continuous
path, including the closed read window. The trace predicate requires the
clock, equations, regularity, parameter and endpoint consistency.
It never assumes successful operation. Its instantiation, the
identification of all physical data, and the verification of `Local` and
`Exclusion.Tests` are external. A false recording implication, an empty
`Ready`, a schedule type with no members or unjustified local tests
would defeat the application. Rails witness readiness and (84,16,0)
is one legal (C,F,P). For varying extra dwells, fix the desired list
in advance and include its unused suffix in the state, or apply the
one-frame argument successively with the actual durations.

## Negative controls and dependencies

`Controls.blowup` disproves every compact barrier for x′ = x² from
1 to time 1. `discontinuous` disproves `Upper` for the prescribed
single-valued inward jump at zero. `singular` rules out a zero
equivalence on the reals and a solution of 0v = 1. These test
hypotheses and do not simulate a device. The [kernel replay](existence/kernel.py)
compiles the six source files, checks every reported theorem against
the exact axiom list `propext`, `Classical.choice`, `Quot.sound` and
fails on missing output or an admission. See [core](lean.log) and
[existence](existence/axioms.log).
