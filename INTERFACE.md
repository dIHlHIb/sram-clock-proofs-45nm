# What the proof needs from the circuit

**The [existence supplement](BRIDGE.md) discharges continuation**
under the joint convex branch-limit convention at all ties. The ledger
below describes the original comparison implications separately.

This is a review of the original certificates. The following instantiations
and calculations connect [Method](METHOD.md) to the formal results by hand.
The Lean kernel checks the implications in the theorem files. The external
checker supplies the numbers. Neither invokes the other.

## Signed comparison

Take the ordered line to be the reals, with time in fs, voltages in mV
and charge in billionths of a fC. The five laws of Window.Line are real
order, the subtraction identity and additivity of inequalities.
Window.Crossings.first and .last follow from the intermediate value
theorem and the minimum and maximum of a nonempty closed level set on a
compact interval. [Window.realCrossings](existence/Completion.lean)
proves this real instance. Extend each restricted continuous trace by its endpoint
values to obtain functions on the entire line. Regularity of voltages and
local absolute continuity of total charge are solution conditions. This
argument does not require monotone voltages or differentiable pin charges.

Take the IDs in Charge.Band to be every signed dynamic node of the local
calculation. Both signs refer to the same physical trace. The following
items establish Charge.Tests for each step.

| Premise | Circuit argument and check |
|---|---|
| order, regularV, regularQ | Nonnegative durations and the preceding continuity argument. A zero duration code is instantiated with an arbitrary finite dwell. |
| start | At launch enclose every voltage and terminal charge, including unselected access drains on the lines. At a later step retain the last exit and charge cap. The entry fits the guard. Controls that affect charge are continuous at switches. |
| wall | Use a peak equal to the computed prefix budget plus half a charge unit. On a guard face the signed charge lower bound exceeds the budget by at least one unit. It contradicts the peak even at a tie. |
| project | If the exit equals the guard, use Safe. Otherwise the lower bound on the entire strip from the exit to the guard exceeds the final budget. |
| flow | For voltage below the cut the charge is strictly below its cut ceiling since the shunt is positive. On the complementary layer use the signed inflow bound. For a narrowed flip layer the joint high strip has charge above the other peak and is excluded by Safe. Integrate the KCL inequality almost everywhere on the suffix. |
| prefixBound, exitBound | With seed k, charge cut z, rate R and full duration d, let N be max(k+dR, z+max(0,dR)). Every prefix costs at most max(k,N). The last suffix costs at most z+max(0,dR). At the end the seed term costs at most k+dR. These imply the weak final inequalities and the strict peak inequalities. |

Use actual shunts in this argument. Launch and strip tests are affine
in each node's own shunt. The straight line between the two endpoint
maxima majorizes each affine competitor. This also preserves the gap of
one unit in strict tests at both ends. If the whole guard has a rate bound,
choose a dummy charge cut smaller than both the minimum charge on the
compact trace and N−max(0,dR). For unbounded dwell the rate is nonpositive,
so zero cost is valid throughout. For a **truncated** step use the original
peak, set finish to the original prefix budget and exit to the guard.
A full-step negative transport credit cannot be spent early.

Charge.suffix, .joint and .step then apply. To infer *strict* exclusion
of a signed voltage face combine Stay with Tests.wall again. Merely reading
the weak inequality in Stay would be insufficient. The extra lemmas
Window.guards and .deadline are unnecessary here.

## From steps to a frame

Choose addresses 0 through rows−1 and one fixed anchor for idle. A state
contains all physical node voltages and fixed parameters. Ideal word and
sense controls have returned to their quiescent values at each boundary.
The trace relation requires the clock, the equations and continuity
conditions, consistent endpoints and unchanged parameters. It imposes no
success condition. The frame records both signs of both lines, with
upper limits V+230 and 160 for positive and negative signs respectively.
Use the following meanings.

* reset means both lines are within 75 mV of supply and both outputs
  within 85 mV. stores means both cell voltages are within 90 mV of
  their respective rails. Together these are exactly Ready.
* passive is the time-dependent storage envelope in Method, using the
  bit to assign high and low. kept means the continuous 300/700 mV
  inequalities over the full frame. For a write, the selected cell
  instead meets the target restart box at the end and through the
  allowed extension.
* For a read let reads contain the indicated bit if its signed
  differential meets 500 mV throughout the closed aperture. Use the
  empty list for an invalid aperture and for commands without a read.
  This decoding is unambiguous. Instantaneous sampling anywhere in
  the aperture gives the same answer. The checker covers exactly
  F+44 through F+48 by consecutive closed guards.

Duty.Local.launch uses reset and the continuity of the lines.
Duty.Local.off needs only the particular cell's starting bit and the
line bounds up to the chosen time. Its access sources see both lines
over the entire broad range even at launch. At 12 or 24 ps a step
straddling the boundary has the tighter passive guard already. At
an exact cut the preceding exit fits the following guard by the
entry test, even if a prefix stops there. An indefinite off step uses
the tightest bound. This gives Quiet, plus final stores and kept at stop.

Duty.Local.active assumes the addressed cell's launch, reset, line
bounds and the passive envelopes. The checker uses the worst of high
and low per unselected access drain, sign and query, even at launch.
This suffices without any assumed word or matching offsets for the
other rows. Region splits cover closed intervals with their common
boundary. Different trees can be used for each obligation at the
same physical parameters. Strict face exclusion gives the no-contact
conclusion. At stop the final inner box, observation and retention tests
give reset, stores, reads and kept. Flip and same writes are distinct.
Swapping each pair and its associated parameters maps a possible trace
to the opposite polarity in the same box. Row relabeling is valid because
each has the same template. These are permutations of a whole parameter
assignment, never changes to the physical parameters between cycles.

Duty.cycle closes the two line assumptions by first contact. Duty.Run
passes the very same end state into the next command. Duty.memory proves
the ready state, output log and preservation for that run. Applying it
to each prefix gives every intermediate handoff. Duty.latest and
.read_after identify the last write at that row. Infinite histories
enter only by their finite prefixes. [Duty.realized](existence/Completion.lean) now constructs a run
given the physical frame data and recording implication. The
instantiation of these data is external.

## What a negative certificate establishes

For the archived G and H cases take the particular exact-rail launch
and adverse choices in Method. For example G's first trap guard for X
is [856,1042] mV. X = 1110 mV is allowed for a high at that supply but
lies outside this guard. H's first guard also excludes allowed launches.
The archived bounds therefore apply to the witness. The arbitrary
duration code and full word range cover every width at that witness.
Off cells have their own proof. For any candidate trace, first contact
excludes escape from the shared line limits as in the positive proof.
Thus the final X cannot be low.

[Exclusion.lean](Exclusion.lean) is a review addition. Instantiate runs
by traces at this witness and good by a successful final write. The
passive and active prefix facts just described give Exclusion.Tests,
with the trap replacing the positive active path. Exclusion.noSuccess
rules out any successful completion. A clock required to provide a
successful completion at **every** allowed launch therefore cannot work.

Duty.blocked has a different conclusion and hypothesis. It requires
an actual bad trace for each candidate schedule and concludes that no
schedule satisfies Local. The [supplement](BRIDGE.md) supplies the required trace for the
specified joint convex model. [Duty.witnessed](existence/Completion.lean)
combines these implications with one fixed launch for all schedules. For a single-valued cutoff interpretation
this remains a premise. The two negative conclusions should
not be interchanged.
