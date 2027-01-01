# From one step to any history

## The claim

For a working clock, fix any simultaneous choice of parameters and
any permitted launch. In the [joint convex branch-limit model](BRIDGE.md)
a trajectory exists through every finite command history. Take any
such solution. For every finite
list of operations, the read subsequence is the one from the usual
functional memory initialized to that word. At every boundary, the
voltages belong to the launch set for the updated word. All unaddressed
rows, all rows in idle and the addressed row during a read satisfy the
continuous preservation levels. The read inequality holds over a
closed 4 ps window. The clock may stretch any recovery by any finite
amount. These claims apply to every finite prefix of a continuing
infinite run. No independence across steps, discretization of choices
or statement about probabilities is needed.

The initial launch set allows errors of either sign and includes the
exact rail state. No theorem here initializes unknown bits on power-up.
An idle period is a genuine operation with the same period. A stopped
clock with precharge and reset left on at the end of an operation is
covered by the last, arbitrary-duration step. An interrupted active
pulse is outside the claim.

## Circuit

[BEFORE.md](BEFORE.md) specifies the clocks, switching law, thresholds
and variation. [Device notes](DEVICE.md) specify the comparison model.
Consider storage X,Y in a particular row, two shared lines L,H and
two latch outputs A,B. Each row has its own access pair and word. Count
parallel devices separately. A group names drain, gate and source in
that order. L connects to X and the input gate of the n device on B.
H connects to Y and the input gate on A. The input pair sees the ideal
complement of enable at its sources. The p pair provides regeneration.
The reset on each output, precharge on each line and switched write
drivers are separate finite linear conductances. Only enable, word,
supply and driver targets are prescribed voltages. No line or dynamic
node is forced to a rail. In particular, the sense gate charges and
leakage load the lines during **writes and recovery** too.

With voltages in V, shunts in fF, current in mA and time in ps, the
total charge in fC is the shunt term plus *all* incident pin charges.
Its increment on every interval equals the integral of the sum of
the conductive inflows, including the switch currents. Assume
continuous voltages and locally absolutely continuous total charges.
At a conductance switch there is no charge jump. Ideal controlling
voltages have continuous ramps. For p polarity reflect all three
biases in the supply rail and negate terminal charges and currents
on the way back. Physical gate shifts precede this transformation.
A current returned by a pin is positive **into** the device.
At **all** current ties, including scalar cutoffs, use the convex
hull of joint limiting triples per finger under [this convention](JOINTS.md).
The gate current has its own stamp. All these
are assumptions on a mathematical device law.

## Local certificate

Each path consists of steps with integer times in fs. There is a
last step with duration code 0 meaning *every* nonnegative duration,
including zero. Only a constant-control suffix or a blocking witness
can use that code. A preceding step may be cut short for a prefix
argument. On a truncated step use the prefix budget as finish and the
guard as exit. The checker derives the enclosing word and tail ranges from
the input clock at both ends and all interior extrema, rounding out
in mV. It refuses to step across switch and observation boundaries.

Take both signs on each node. Write x for a signed voltage and
q = C x + D for its signed total charge. The incoming voltage has an
upper bound e from the previous step. At launch compute q's ceiling k
from the whole voltage box using the quiescent input values. The
first switch can change current but leaves all pin charges unchanged.
The next paragraph uses the actual fixed C.

A step gives a joint voltage guard, one upper wall g for each signed
node with e ≤ g. Let l be the negative of the opposite wall. A cut
m ∈ [l,g] selects the layer where a bound R on signed conductive
inflow is required. If m > l, bound q on [l,m] above by z, using
the shunt at m. At x < m it is strictly smaller than z since C > 0.
Thus q ≥ z implies x ≥ m. When m = l the whole box has the rate
bound, so omit z. For step duration d compute

    N = max(k + d R, z + max(0,d R))
    P = max(k,N).

For an unbounded step require R ≤ 0 and use zero cost. If q ends
below z, the second term suffices. Otherwise take the last crossing
of z from below and integrate on the remaining suffix, or integrate
from the start if always above z. This gives N at the end and P on
every prefix. For a missing z just use integration from the start.
For the Lean statement one can also choose a dummy cut strictly
below the minimum of q, small enough that its suffix budget never
binds, on the finite interval in question.

There is one guarded refinement on a flip. For x equal to X or −Y,
the other of these two coordinates j may have a smaller rate-domain
upper bound c. Verify a **lower** bound on qⱼ over the whole strip
x ≥ m, xⱼ ≥ c, strictly above Pⱼ. Thus the layer rate is valid whenever
the joint peaks have not been exceeded. The charge tests themselves
always use the original guard. The checker recomputes the rate bounds
first, then validates both exclusions against the resulting joint
peaks. The projection can be omitted by using c = gⱼ.

On x = g require a lower bound on q strictly greater than P, for
each face. All strict tests have integer gaps of at least one nano-fC
at both shunt endpoints. Use simultaneous charge walls P plus **half**
a nano-fC. Stop at the first contact with any voltage or charge wall.
All the layer, projection and wall inequalities hold on that closed
prefix, even at a tie. The prefix argument contradicts charge contact.
The lower bounds contradict voltage contact. This includes contact
at the initial instant. Finally check each proposed tighter voltage
exit e′ by a lower bound on q over [e′,g] strictly greater than N.
Carry both e′ and N. In particular a voltage endpoint box alone is
never used to reset charge during an operation.

[Charge.lean](Charge.lean) formalizes the suffix alternative, simultaneous
first contact and joint exit for a finite family on an ordered line.
[Comparison.lean](Comparison.lean) supplies the first-contact theorem.
Instantiate the line by the reals. The crossing hypotheses follow from
continuity on compact intervals. The flow hypotheses are the integrated
layer bounds above. A wall inequality gives strict exclusion even
though a closed guard is sufficient to continue.

## Shunts and arithmetic

At a fixed face, C only multiplies the signed voltage. Store a pair
of charge caps at its two allowed shunt endpoints and interpret the
line between them as an upper bound. Launch, cut and lower tests are
affine in C. Adding a common cost preserves affinity. The line joining
the maxima at the endpoints dominates each affine operand everywhere
by linear interpolation. Consequently the procedure is sound at every
real shunt choice, including independent choices on neighboring nodes.
Strict lower separation at both endpoints suffices throughout. A
singleton needs no interpolation.

For x in mV use 1000 C x in millionths of a fC, then add the integer
device estimate and multiply by 1000. A millionth of a mA times one
fs gives one nano-fC. A switch contributes 1000 g times a difference
in mV, in millionths of a mA. Use maxima at the interval endpoints
including both choices of conductance. All of this arithmetic in the
checker uses unbounded integers after outward device enclosure.

## Closing the column

The passive calculation follows two storage voltages with word zero
for arbitrary line voltages in [−160,V+230] mV, where V is the actual
supply in mV. In addition to the final launch set it proves a low in
[−164,200], a high in [V−200,V+200] and a lower low-node bound of
−120 after 12 ps and −90 after 24 ps. At an exact cut the preceding
exit fits the following guard. This gives the tighter inequality even when the
prefix being analyzed stops at the cut. A passive step straddling
a transition uses the tighter bound on its whole interval. The
active calculation uses the looser value on any step straddling a
transition. The right endpoint of an earlier interval does not alter
the integrated current bound.

Every inactive row is a real dynamical system. For either sign of any
line test, take a maximum between a passive low and high at each
access drain. Multiply by the finger count and by rows minus one.
The bound remains valid if each row has a different bit, state, load,
gate offset and charge history. There is no ordering assumption about
word patterns. For idle choose any one representative as the active
calculation with its word down.

To see that the two calculations can be used together, truncate the
interval at the **first** contact with a shared line limit. The passive
proof applies up to there, hence so does the active proof. The latter
keeps both lines strictly inside those limits, a contradiction. Thus
all passive storage bounds and all active bounds hold. The argument
works separately in each voltage and temperature region. The two
partitions need not coincide because they both cover the entire box.
The lower voltage bound of a region is used when imposing a maximum
above V. The upper voltage bound is used when imposing a minimum
below V.

## The handoff

Independently prove idle, read 0, write 0 over 0, and write 0 over
1. Reflection here means **permutation** of both storage wires in
every row, both lines, both latch nodes, all associated devices and
the two port targets. It supplies the other polarities. The paired
parameter ranges are identical, so the permuted sample belongs to the
same box. No individual sample needs matched transistors. A different
row may play the addressed role next.

For every path check the final voltage box against the same launch
set with the updated word. The prefix over the observation window
gives the reported bit. The last step covers any leftover duration
to the common clock and beyond. The actual analog state passes to
the next operation. Recomputing its launch charge ceiling is safe
because all dynamic voltages are in the launch bands, all prescribed
gate voltages have returned to their launch values, and the ceiling
was taken over the entire box. There is no hidden reset of the
storage, bit lines, latch, shunts or device offsets.

[Duty.lean](Duty.lean) packages these local prefix and endpoint
facts as Local.off, Local.active and Local.launch. The cycle theorem
uses the first line contact to join them and proves the new ready
state and preservation. The memory theorem inducts on a physical
run with that exact state handed to the next step. The latest and
read_after theorems reduce each read to the last write at its address
or the corresponding initial bit. The proof applies also to the same
fixed circuit parameters across an arbitrary number of commands.

## Obstruction

Fix row 0 and write 0 over 1. For G use 1020 mV, 10 °C and
shift magnitude 20 mV. For H use 1030 mV, 0 °C and 25 mV. Put
X high and Y low in row 0 and store 0 in every other row. Start
all storage voltages exactly at their designated rails and both
lines and outputs at supply. Set all shunts to their maxima and
all conductances to their minima. In row 0 choose positive extreme
shifts on the n and p groups with drain Y, negative extremes on
the other four groups. In the sense circuit choose positive extremes
on the n input with drain A and p feedback with drain B, negative
on the other two groups. Use negative extremes on every finger of
every passive row.

This last choice matters. In [check.py](check.py) the trap sets
positive offsets on zero-based groups 2, 3, 6 and 9. The line calls
for the other rows reuse groups 4 and 5, so their **access shifts
are fixed negative** too. The off-row proof allows these values.
Other passive choices for internal inverters, either passive bit,
and all allowed conductances are enclosed. This one state is fixed
before varying the schedule. W starts at zero as in the launch charge
calculation. Thereafter the barrier allows W anywhere in [0,V], the
tail at V, reset on, and each line driven by precharge or its write
switch. It covers every permitted setup, plateau, fall, recovery and
extra wait. If X stays strictly above 300 mV it cannot finish in the
low launch band. The same passive-prefix argument applies. The [existence supplement](BRIDGE.md) supplies
a continuing trace at this witness for each proposed clock under the
joint convex convention. Thus a single write refutes the universal
guarantee by Duty.blocked. The witness bounds apply only to the
specified starts. The negative concerns the
specified post-write contract, irrespective of later reads.

## Trust boundary

Lean does not parse JSON, run the device evaluator or establish the
real-analysis and KCL assumptions. The supplied checker, topology
specialization, interval reductions, compilation, arithmetic environment
and the mathematical reduction from the circuit to the Lean
hypotheses remain trusted. The scalar search and both numerical
simulations have no role in acceptance.
