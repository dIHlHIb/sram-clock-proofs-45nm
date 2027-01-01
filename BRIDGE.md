# From total charge to a completed frame

**Existence holds for the continuous-charge, joint convex branch-limit model.**
For A–F this covers every allowed launch and fixed parameter assignment
at its certified timing. For G,H it covers the archived rail witness for
every proposed legal timing. The logical condition of a continuing
solution can be removed in this model, subject to the external device
and comparison checks. The result requires convex combinations of
limiting **tuples** at every current tie, including scalar cutoffs.
This is an explicit model qualification beyond an exchange-only
reading of the original convention. Existence for a deterministic
cutoff rule stays open. [Current conventions and a discontinuity at
launch](JOINTS.md) define the exact model. The timing and threshold
tests and the archived evaluator are unchanged.

[All theorem hypotheses](THEOREMS.md) · [Independent full-box
calculations](RECHECK.md) · [One-command replay](REPRODUCE.md)

## 1. What is proved formally

In [Exist.lean](existence/Exist.lean) the state space is any finite
dimensional real normed space. Use a finite real coordinate product
with maximum norm for a column. Time begins at 0 and T is finite.
A time shift gives any start time.

* Circuit.constantCapacitance takes C as a continuous linear equivalence,
  so the inverse laws are data. For a matrix use its multiplication map
  and verified inverse. The field f need only be jointly continuous on
  [0,T] times a compact D. Barrier says that any continuous prefix
  starting at x₀, solving C u'=f in the interior until b, ends in the
  interior even at b. This includes b=0. A strict energy enclosure
  inside D suffices. The conclusion gives a trajectory with one-sided
  derivatives at the ends. This is a Peano theorem with no Lipschitz
  condition on f. It works for every start satisfying the barrier.
* Circuit.eulerLimit uses the directed set of all finite time grids.
  Each eventually contains any given two times. The chord between
  two grid points passes every convex test passed by all intervening
  left velocities. A product-compactness cluster limit is Lipschitz.
  The grid speed bound and convergence at a single base time force
  nearby velocities into any locally valid closed convex test set.
  Applying this to balls proves differentiability for continuous
  fields. The arbitrary zero extension outside D is discarded by
  first contact.
* Circuit.inclusion applies the same argument to compact convex speed
  sets F, using a bounded choice and the tests F(t,x) plus a closed
  ε-ball. Upper means joint upper semicontinuity at that time for every
  state. It is required almost everywhere in time, so finitely many
  switches are harmless. Lipschitz differentiability almost everywhere
  and ε tending to zero give a derivative in the prescribed set.
* Circuit.boxInverse constructs the continuous clamped inverse from a
  uniform contraction inequality. Circuit.chargeExist then constructs
  x and p with continuous voltages, Lipschitz total charge, p=Q(t,x)
  and p' in J(t,x) almost everywhere. Its wall premise refers only to
  a closed prefix lying in the box. In particular it does not ask for
  a solution beyond a possible first contact. The application uses the
  usual fundamental theorem for absolutely continuous functions to
  integrate the almost-everywhere equation, outside Lean.
* Circuit.Controls.blowup disproves every compact barrier for x'=x²,
  x(0)=1, T=1 using (1−t)⁻¹. discontinuous disproves Upper at every
  time for the singleton law +1 at x≤0 and −1 otherwise. singular
  excludes an invertible zero operator and the equation 0v=1.
  The [axiom log](existence/axioms.log) lists only propext,
  Classical.choice and Quot.sound. These are generic theorems, with
  no JSON or transistor evaluation in the kernel.
* [Completion.lean](existence/Completion.lean) proves upper
  semicontinuity from compact graphs, combines the inverse with
  existence, proves the crossing property for real continuous
  functions and constructs runs and failed writes from the frame
  assumptions. [The premise ledger](THEOREMS.md) specifies what
  still has to be supplied by hand.

## 2. The state is charge

Work in V, ps, mA, fF and fC. Let B=[−0.160,1.180] on every physical
dynamic coordinate. It strictly contains every launch. For the fixed
device assignment let Qᵢ(t,x) be its shunt times voltage plus every
physical pin charge. Let J be the sum of the incoming conductive
currents, including linear switches. For p devices reflect D,G,S in
the supply after applying the physical gate offset, then negate the
returned charges and currents. Both signs cancel in the Jacobian.
The model is dQ/dt ∈ J. Treating the shunts alone as C in a voltage
ODE would omit both nonlinear coupling and driven charge.

[cover.cpp](existence/cover.cpp) checks the following complete domains
in mV with temperature 0–85 °C, including both exchange orientations.

| Role | D | G including shift | S | Dynamic pins | Upper bounds on row loss in fF |
|---|---|---|---|---|---|
| 0,1 fixed n,p | −220…1200 | −250…1230 | 0 | D,G | 1.25, 0.75 |
| 2 access n | −160…1180 | −25…1055 | −160…1180 | D,S | 0.72, 1.50 |
| 3 input n | −160…1180 | −185…1205 | 0…1030 | D,G | 2, 2 |

Supply is 970–1030 mV, gate error at most 25 mV. For example reflected
D lies in [−210,1190] and reflected G in [−235,1215]. Gates of access
devices and sources of input devices are continuous prescribed signals.
All four domains are independent supersets. A repeated finger may
have its own shift. Each dynamic pin has just one other dynamic pin
on that finger. Row loss is the magnitude of its cross derivative
minus its own derivative. Each own derivative is at most 8 fF.
The first pass evaluates all charges and all currents as well as
derivatives. Its 11,012 accepted boxes give finite bounds, with
reported maxima below 4 mA and 2 fC per pin. A much looser bound
suffices. For example 10¹⁵ mA in the maximum norm covers the program's
10¹² per pin cap, fewer than 100 incident pins, and the switches.

### Branch audit

The reference is [finger.hpp](finger.hpp) under [DEVICE.md](DEVICE.md).
The coverage tests require its full interval evaluation to succeed.
All divisions, roots, powers, logs, exponential arguments, material
conditions, shortTerm restrictions, diode limits and the positive
overdrive, saturation and surface tests are checked in the enclosures.
A failed domain test subdivides or rejects. The rationalized inv for
negative a equals (a+rod)/2 since rod²−a²=0.004u. The two junction
branches agree at zero with derivative equal to the capacitance.
On a fixed exchange half V is the ordered difference. All the
positive-part, minimum and maximum maps are continuous. The
inversion radical is strictly greater than |a| since u > 0, so
the positive-part insertion on inv is inactive. The same holds
for surface − u. The value of t is in [0,1) by the root identity
V = vs·t + 0.02·t/(1−t), so clipping y does not change its value.
In polyGate the positive part enters squared and the first derivatives match.
At D=S the common low terminal and V=0 give t=0, y=1. Both partition
polynomials give 30/60. Junctions remain on their physical pins,
overlaps are unchanged, and gate charge uses the same symmetric
quantities. Thus the entire Q agrees at exchange. Different one-sided
derivatives are permitted. The controls changing discontinuously
affect only conductive current. These facts prove joint continuity
of Q including the switching times.

The current has genuine scalar cutoffs. Clip uses decimal limits
outside ±34, tail changes at arg/34, leak at bgidl/100 and soften
has its own comparison at 34 in addition to clip. Include joint
limits at these changes. The small-excess length fallback is an
extra interval enclosure, as detailed in [JOINTS](JOINTS.md).
Smooth rationalizations and range intersections in the evaluator are arithmetic enclosures. They are
not extra switching surfaces of Q. At exchange the channel and impact
terms go to zero and the two fractions agree at 1/2. Keep all pins
of one limiting current tuple together, including the gate. For
coincident cutoffs use the closed graph of actual limiting tuples
and its fibrewise convex hull. It suffices to take limits within
the allowed domain. The interval hulls contain every such limit.

On a fixed switch interval each device has finitely many continuous
pieces with bounded limits. The closure of the tuple graph is compact
over the compact role bias domain at fixed temperature, and projects
onto that whole domain. Its fibrewise convex hull is compact as a graph by
taking at most four limiting triples at the same point and the compact
simplex of weights. A finite product at shared inputs and linear
stamping preserve compactness and convexity of fibres. Nonempty values
follow by choosing a tuple on each device. A sequence violating Upper
has a convergent subsequence of speeds whose limit belongs to the
fibre, a contradiction. This applies also after composition with the
continuous inverse below, even for unbounded input charge since its
output is in B. The finitely many switch times can use either bounded
mode. For a pin-level measurable realization, on each mode restrict
the compact product graph to tuples stamping to the given speed.
Recursively select the first closed dyadic subcube meeting the fibre.
Each feasibility set projects a compact graph and is Borel. Evaluating
at measurable (t,x,p') and taking nested limits gives measurable joint
choices almost everywhere.

### Arithmetic and derivative cross-check

The original two passes use ranges.hpp with the assumptions and rational error
budgets of DEVICE.md. Each midpoint belongs to both children. On
a fixed exchange half lower the upper endpoint of the low terminal
to the high terminal's upper endpoint and raise the lower endpoint
of the high terminal to the low terminal's lower endpoint. This
only drops impossible points. All surviving points are covered,
including the common diagonal. The gradient calculation uses ordinary
interval operations, with inc for monotone values, never a monotone
endpoint rule for a derivative without an identity. For example, the
soft numerator s log(1+exp(ov/(2s))) has partials in s given by binary
entropy in [0,log 2] and in ov by half the sigmoid. The partition
variable satisfies vs t²−(V+vs+j)t+V=0. Its differential is
(1−t)(dV−t dvers)/rad where dvers denotes the differential of vs.
The derivative of inv in u is (inv/rod) da/du + 0.001/rod.
For the gate width use 1+J/r=4 link lD/(r(r−J)) when J<0.
The two partition derivatives have numerators y(4+12y+4y²) and
y(16+18y+6y²) over 15(1+y)³. These formulas can be inspected in grad.

[dual.py](existence/dual.py) and [dual.hpp](existence/dual.hpp)
independently differentiate the pinned charge source by two-variable
interval automatic differentiation, without these hand reductions.
They remove the current suffix, split D and S at zero and select
the junction formula by the sign of the entire half. inc evaluates
derivatives on the full argument interval. The cut on y only narrows
its value, using 0≤t≤1 from the smaller quadratic root. Both checks
passed the same targets. They share the primitive arithmetic, model
constants, subdivision infrastructure and endpoint reductions.
See [first log](existence/first.log) and [second log](existence/dual.log).
Neither is a formal floating-point proof. A [third calculation](RECHECK.md)
uses an independent transcription, monotone overlap and junction
bounds, adjacent representable numbers and separate series bounds.

## 3. The inverse, including the largest fanout

At fixed t integrate along the straight segment between x and y in B.
It can change side only finitely often at exchange, zero junction
bias or the polyGate threshold. The last two give matching first
derivatives. The choice of inversion formula is an identity.
On an identically tied segment either continuous restriction gives
the same tangent derivative. Thus Q(t,x)−Q(t,y)=M(x−y) for the
integrated Jacobian. The row loss bound survives integration by the
triangle inequality. This argument uses simultaneous row estimates,
not a combination of unrelated coordinate secants.

For counts PD, PU, AX, N, P and row count R subtract the following
from each minimum shunt, in fF.

* Storage loses at most 2(PD+PU)+1.5 AX.
* Each line loses at most 0.72 R AX+2 N.
* Each output loses at most 2(P+N).

[stamps.py](existence/stamps.py) also expands every actual incident pin
and compares the counts. The table gives lower bounds for diagonal minus
absolute off-diagonal sum by family and upper bounds on the
diagonal by deck, in fF.

| Deck | Cell | Line | Output | Diagonal upper bound |
|---|---:|---:|---:|---:|
| A | 9 | 23.12 | 4 | 156 |
| B | 7.5 | 23.36 | 6 | 218 |
| C | 7 | 26.48 | 4 | 189 |
| D | 8 | 30.48 | 3 | 264 |
| E | 9.5 | 1.44 | 6 | 443 |
| F | 9.5 | 32.72 | 4 | 275 |
| G | 12.5 | 39.12 | 6 | 222 |
| H | 10.5 | 32.48 | 3 | 292 |

Hence the row norm of I−M/512 is at most 1−1.44/512 < 1.
Consequently the inverse on the actual charge image is Lipschitz
with constant at most 1/1.44 V/fC. For arbitrary p take the fixed
point U of x ↦ clamp_B(x−Q(t,x)/512+p/512). This is exactly the
row premise of boxInverse with α=1/512. It returns x on p=Q(t,x).
At an interior fixed point it forces Q(t,U)=p. No clamp current
is introduced. The [stamp log](existence/stamps.log) records a
deliberately reduced E shunt that loses the certificate.

## 4. Why first contact cannot occur

Take any closed prefix satisfying Balance in B, through a proposed
contact b. At almost every time the signed charge derivative has the
checked layer bound, by linearity even at a convexified tie. Integrate
on the last qualifying suffix. The prefix peak, strip test, joint
projection, shunt interpolation and strict face comparison are those
in [INTERFACE.md](INTERFACE.md). Use only completed steps and a
truncation of the step containing b. Never spend a future negative
credit. An indefinite step can be cut at any finite time. The physical
box need not sit inside every local guard at launch of later steps.
It is the preceding proved exit that supplies entry.

For clarity, first stop at a possible broad line contact on this
prefix. The passive bounds through that instant give the active bounds
through the same instant and exclude equality. Thus passive and active
guards apply through b. This reasoning works also for the one-step
trap at the exact witness. The [fresh check](existence/fresh.log)
recomputed the original inequalities from the external card.
Every one of the 4,936 guards, including passive cells and both signs,
is inside [−137,1166] mV. The broader line ranges used as hypotheses
of passive tests are not the proved line exits. The actual guards
are strictly inside B. Consequently x(b) is interior. These charge
walls supply the invariance proof. A bare conductive current sign at
a voltage face would miss both the mutual and driven charges.
[All 312 face signs](RECHECK.md#conductive-current-on-the-faces)
were also checked separately. The upper-line calculation needs the
sum of incident currents.

Apply chargeExist with p(0)=Q(0,x₀). The only prospective issue is
a first hit of the clamp. Until then Q(t,x)=p, and by continuity the
identity extends to the hit itself. Thus Balance holds on that very
prefix, which the preceding comparison puts strictly inside B. This
proves existence through the entire proposed end time without using
success or continuation in the premise.

## 5. Quantifiers

Apply this once per command of A–F, carrying the actual voltages and
all fixed choices. At each boundary the same launch controls give
the same charge. The certified restart permits the next application.
Induction constructs a run for every finite history, and Duty.memory
applies to every run. Successive choices also supply consistent finite
prefixes for an infinite history. Recovery can be extended finitely.

For G and H choose [one fully specified launch per deck](METHOD.md#obstruction)
with maximum shunts, the indicated shifts and (1020 mV,10 °C)
or (1030 mV,0 °C). In particular the passive access shifts must be
fixed consistently with the trap's drain calls.
For each permitted schedule take the completed write just constructed.
Exclusion rules out success on that actual trace. X stays above 856
or 928 mV respectively and cannot finish at ≤90 mV. This supplies
Duty.blocked with a failing trace for each schedule. It suffices to
refute the universal contract. The numerical witness bounds do not
cover arbitrary starts on G,H. Other memory and comparator models
can reuse the theorems but require their own stamps and prefix tests.

The mathematical method is classical. See the [SIAM chapter on
differential inclusions](https://epubs.siam.org/doi/abs/10.1137/1.9781611977981.ch5)
and the separate [Mathlib Peano work](https://github.com/leanprover-community/mathlib4/pull/42148).
No priority claim is made.
