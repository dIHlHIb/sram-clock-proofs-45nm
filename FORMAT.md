# What goes into a certificate

There is a single accepted topology, fully spelled out as grouped
netlists. See [A](cases/A.json). The checker validates D,G,S order,
node names, role, type, ranges, left/right group sizes and all three
pairs of switches. It accepts integer endpoints with 2–256 rows,
1–32 fingers per group, supply within 900–1100 mV, temperature within
0–85 °C, symmetric shifts within ±60 mV, shunts within 4–250 fF and
switch conductances within 1–200 mS. These are input limits. Only the
disclosed test points have results. The separate history challenger
has a 16-row limit.

The verifier accepts the following JSON structures. All numeric fields
are integers. Floating literals, duplicate object keys and additional
netlist fields are refused.

    [deck, "schedule", [C,F,P], [off,idle,read,same,flip]]
    [deck, "blocked", [supply,temperature], [offPath,trapPath]]

Each positive entry is a tree over the original supply-temperature
rectangle. A node is one of

    ["V",split,[left,right]]
    ["T",split,[left,right]]
    ["path",[chargeTolerance,currentTolerance],steps]

A split is internal and keeps the boundary in both children. A Path
in the negative form omits the "path" tag. Tolerances steer interval
subdivision. Every returned bound uses an interval endpoint. There are
no transistor answers or trusted time or voltage conclusions in a
certificate. The .result summaries and .bounds caches are independent
of fresh checking.

A step is a flat array

    [durationFS, projectionForX, projectionForMinusY, guard..., exit..., cut...]

Each block uses the two signs (+ then −) of X, Y, L, H, A, B, in that
order, with only X and Y in off. Entries are signed upper levels in
mV. A projection names the smaller allowable upper level on the
opposite charge-constrained coordinate. Set it to the corresponding
guard if unused. Zero time is allowed only as the final, arbitrary
dwell. A barrier consists of exactly one such step. The step procedure
and logical composition are detailed in [Method](METHOD.md).

## Discovery

The scalar search in plan.cpp caches point evaluations and adds padding
to extrema over device-box corners. These heuristics propose sufficient
wall positions and step deadlines. Each step estimates a cut by
balancing two charge costs. It also tests a stationary cut at a fast
drive and can use the opposite charge projection during a flip. It
iterates the joint guard until the proposed first-contact tests fit,
then estimates tighter exit voltages by bisection. It attempts an
indefinite suffix whenever recovery looks complete.

search.py first tries a time-independent counterexample at an adverse
corner for weak access. For clocks it assembles separate paths, trying
supply and temperature subdivisions and alternate time steps as needed.
It proposes F from the line load per access finger and P from storage
load and drive ratios, varies them on the frozen grid, then rounds up
the largest required time to the common legal period. The original engine stopped at
the first successful proposal. The main [bit.py](bit.py) engine adds
[an improvement search](SECOND.md) and minimizes the required exit
constraints before checking. The search does not prove optimality
or assume successful timing is monotone. The separate check is the
only acceptance test. See [Reproduction](REPRODUCE.md).
