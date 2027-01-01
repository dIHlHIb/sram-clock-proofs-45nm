# A real cutoff occurs even at launch

**The existence result permits convex combinations of limiting pin
current triples. A fixed single-valued choice at the cutoffs has no
existence proof here.** Deck F admits a launch where a singleton law
fails the upper semicontinuity test used by Lean. Failure of that
hypothesis alone does not imply that solutions fail to exist.

## Exact convention

Use [finger.hpp](finger.hpp) in real arithmetic with the exact input
pairs identified in [DEVICE](DEVICE.md). The scalar reference for a
finger takes D as the high terminal at D = S. Use the exponential
at the two clip equalities, the exponential at equality in `tail`
and `leak`, and the log expression in `soften` at 34. In each case
these are the first arguments of scalar `join`. The length correction
`increase` is log(1 + cl·extra/Eav)/cl throughout, including zero.
At extra ≤ 10⁻¹⁰ the interval program also encloses its fallback.
Scalar `join` always returns its first argument. Thus this particular
comparison widens the certificate and adds no jump to the reference
function. Intersections that enclose true identities (such as the
two forms of `tr`) impose no further physical switching rule.

For each polarity and role, fix temperature and take the closure of
the graph of that reference **whole (D,G,S) current triple** over the
role bias box in [BRIDGE](BRIDGE.md). Use the convex hull of the
fibre at the actual bias. Constant sequences include the reference
value itself. Coincident cutoffs use limits of triples on the same
sequence of biases. Independently choosing three pin endpoints could
produce a triple that was never a joint limit. Different fingers
are allowed separate choices at their respective actual biases.
The physical law fixes every offset, temperature, supply, shunt
and conductance for the run.

At fixed t and x the admissible stamped inflows J(t,x) are the sums
of such pin contributions with the physical signs and switch terms.
A solution has continuous voltages, locally absolutely continuous
**total** charge p = Q(t,x) and p′ ∈ J(t,x) almost everywhere. A
single instant has zero integral weight. There is no requirement
that the set of all times spent on current thresholds have measure
zero. A trajectory staying on a threshold can use a combination there.
The per-finger graph is compact by boundedness and closure. Four
tuples suffice for a convex combination in three dimensions. A compact
product with a closed common-bias constraint and the weight simplex
therefore gives a compact graph again. On a closed time slab in one
switch mode, continuous bias maps and linear stamping preserve this
property and convexity of the fibres. This supplies `FrameData.modes`.

An alternative restriction can synchronize all fingers. On each mode
close the graph of the **whole column** reference current vector over
the compact time and physical box, using the same fixed parameters.
Include the one-sided endpoints of this mode. Convexify each fibre
in the finite-dimensional column space. This also has compact graph
and nonempty convex values, by the same argument with dimension plus
one weights. It is contained in the per-finger model at interior times,
so every comparison and the wall still hold. Existence follows by
applying the theorem again to this narrower inclusion. Neither version
establishes existence for the reference singleton.

## Which switches can occur

[Instrumentation](existence/joints.py) of the pinned evaluator and
[the interval test](existence/joints.cpp) track 25 comparisons per
role. For each listed threshold there are strict signs on both sides
at permitted *biases* of deck F. Vary the corresponding local inputs
continuously between them. Each comparison argument is continuous,
including across exchange, so an equality occurs somewhere. This
does not show that a trajectory visits it, nor that the coefficient
multiplying the branch is nonzero at every such equality. The
remaining comparisons were excluded by strict interval separation on
both halves of the entire larger role box over 0–85 °C.

| Role | Possible comparisons on the F bias box | Excluded |
|---|---|---:|
| Fixed n | drain diode −34, overdrive +34, accumulation softener −34, drain leak, both tails, extra | 18 |
| Fixed p | same | 18 |
| Access n | both diodes −34, overdrive −34, accumulation softener −34, both leaks, both tails, extra | 16 |
| Sense input n | both diodes −34, overdrive ±34, accumulation softener −34, both leaks, both tails, extra | 15 |

The 25 comparisons are ±34 for ten arguments (two diodes, gate
overdrive, two softeners, channel barrier, two edge barriers and
two body barriers), two excess thresholds arg/34, two leakage field
thresholds bgidl/100 and the extra comparison above. All 25 must be
present in each evaluation. At −34 the softener can inherit the
exponential floor jump even when its +34 linear branch is unreachable.
No threshold of the continuous smoothings, bias sign or source exchange
is counted here. At D = S, d and extra vanish, channel and impact
current vanish, and both tunneling fractions equal 1/2. Physical
junctions and edges stay on the same pins. Exchange by itself thus
does not cause a current jump or a charge jump.

## A singleton fails on this device

Use F in idle, 1 V, 60 °C, zero shifts, X high and Y zero. Take all
other voltages at their prescribed rails. Put X = 34v, where v is
the thermal voltage in the law. This lies strictly between 910 and
1000 mV, so this is an allowed initial state. Vary X alone slightly.
In the n pull-down drains and access sources attached to X,
the diode factor 1 − clip(−X/v) crosses from 1 − exp(−34) in the
left limit to 1 − small on the right. The instrumented full pin
evaluation proves exp(−34) > small and positive saturation baselines.
The current jumps have the same sign on all these pins. It excludes
every other scalar cutoff for each of the five groups incident on X.
A possible exchange at the opposite inverter does not break continuity.

Thus even the sum on X jumps in exact arithmetic. The change can
disappear on rounding a subtraction near one in binary64. In idle
the controls are constant. For each interior time, map the approaching
voltages to charges by Q. They converge by continuity, and U returns
their actual voltages. The two distinct one-sided limits preclude
`Upper` for **any singleton assignment at that seam**. It is immaterial
whether the actual idle trajectory stays there, since `Upper` must hold
at every state for almost every interior time.

[sim.cpp](sim.cpp) evaluates one floating-point tuple with a fixed
exchange order and fixed cutoff choices, uses implicit trapezoids and
checks samples. It has no operation for choosing a convex combination.
The second simulator has separate conventions. Even a converged
numerical step does not supply an exact trajectory of either law.
All comparison bounds still apply to any completed reference trajectory
because its exact tuples belong to the inclusion. Only existence for
that smaller single-valued law stays open.
