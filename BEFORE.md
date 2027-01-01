# Frozen contract before timing or solving any of the eight decks

A–H are designed examples, not a random sample. No circuit results
have been run here. The last two are intended as hard-to-write
controls. All use the 95-pair comparison law of the supplied automatic
write study, terminal charge included, continuous voltages, continuing
solutions. No default simulator or silicon claim. Units are ps, mV,
fF, mS and Celsius. Each interval is closed and real. Supply and
temperature are common. Every gate shift (physical, per finger), shunt
(per node), enabled conductance (per switch and wire) and common
parameter is independently fixed for a run. A group is type, drain,
gate, source and count. Each row has its own copy of cell. W selects
that row. Lines L,H and sense A,B are shared. S = V minus enable.
Switches source current g(target − voltage), zero when off.

Logical 0 means X low, Y high. Start or finish a cycle with every
storage voltage within 90 of its designated rail, both lines within
75 of V and both outputs within 85 of V, on either side. Precharge
and reset are on at rest, targeting V. During preservation (all
unselected rows, all reads, idle) a low must stay ≤300 and a high
≥700. Require the selected pair after a write to have these levels
from the end of recovery. Same-bit writes must restore too. A read
of 0 requires B−A ≥500 throughout the last 4 ps of sense plateau,
read of 1 requires A−B ≥500. Prove operation at any row, including
immediate reversal, change of address and arbitrary repetitions. The
initial word counts until the first write to each row.

## Clock family

A common cycle C = 4 + 8k ≤ 644. All edge times below are exact.
W and enable have linear 12 ps rises and falls. Unless driven, W and
enable are zero. Reset is on except in the read sense interval.
Switch controls are ideal. Unselected words remain low.

* Read releases precharge and starts W at 0. Start enable at F in
  16,24,…,400. Turn off reset at F and back on at F+60. Enable holds
  high for 36 after rising. W and enable start falling at F+48.
  Precharge resumes at F+60.
* Write replaces precharge with the two write switches at 0. Use
  targets 0,V for 0 and V,0 for 1. W starts at 12, remains high
  P = 0,8,…,400 after its rise and falls. Switch back to precharge
  at 36+P.
* Allow at least 8 of recovery with precharge and reset. Idle holds
  those controls for C. Start after initial precharge in the stated
  band. Count all recovery time. No return-to-rails assumption.

## Scoring and falsification

Primary count = checked schedules plus checked impossibilities out
of 8. UNKNOWN, including exhausted search, scores neither. Require a
fresh from-netlist recomputation. For positives report the smallest
C actually proved by the search divided by the smallest C passing
simulation below. Both use the same family, with independently
chosen F,P. No claim of globally optimal physical timing. Missing
simulation gives no ratio, never a win. Show per-case wall time
for discovery plus fresh check and for simulation, serial, excluding
builds, Lean, queue wait and extra tests. Record first results and
identify any later improvements separately. Allow solver engineering,
no alterations of these cases, score or tests. Checkpoint per case.
A wrong acceptance kills the claim. Fewer than six decisions, no
positive multirow case at independent ±20 mV or wider, no proved
negative, or worst available ratio above 2 kills the practical goal.
Timing objective under 300 s per solve including fresh check, separate
from correctness.

Simulation is a finite benchmark, not a bound. Integrate the same
charges by implicit trapezoids at 1 ps, inspecting every integer ps,
including observation endpoints. Test all smaller legal cycles up to
first pass or the cap, reusing prefixes. A candidate must pass idle,
read, same write and flip write separately from all the test launches.
Use symmetry (read 0, write 0), one addressed row, identical other
rows per launch. Four joint corners are the product of (minimum V,
maximum T) or (maximum V, minimum T) and off word 0 or 1. Maximum
loads, weakest switches. Start storage 90 inward, lines L at V+75,
H at V−75, A at V+85, B at V−85. For a flip instead start selected
storage at the old rails. For the selected inverter gates on X use
the negative extreme and on Y the positive, both access shifts
negative. Off cells use the same choices. On sense inputs A use
negative and B positive, p gates on A negative and B positive.
Also require one central launch per operation with zero shifts, rail
starts, middle parameters and off word 1. Fail numerical errors
explicitly. Further independent, finer or history tests do not
change the denominator. An all-width certificate removes the need
to simulate a negative deck.
