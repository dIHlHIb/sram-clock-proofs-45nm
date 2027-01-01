# Checks and attempts to falsify the schedules

## Release verification

The serial [proof replay](replay.py) compiled all six Lean files,
checked 19 theorem dependency lists, passed the [independent tests](RECHECK.md)
and rebuilt all 598,308 terminal responses. All eight streams matched
byte for byte, all 26 altered cases were refused and the archived
arithmetic passed. See the [fresh results](existence/fresh.log) and
[full-box records](existence/recheck.log). The accompanying reports
and logs were assembled after this run. The original solver source
manifests and all proof inputs are unchanged.

## Search experiments

The [second log](second.log) contains the timed solve, all repeats
and the negative tests. [Reproduction](REPRODUCE.md) gives commands.
The machine ran macOS on arm64, Python 3.14.8 and Lean 4.19.0. All
long calculations went through the shared machine's serial queue.
The sandbox declined explicit nice priority changes. Elapsed times
include any interruptions during computation.

## Fresh verification

The checker accepted the six schedules and two barriers from their
decks with the pinned comparison law. The timed checks issued 598,308
cache-miss requests across cases, covering 105,213,736
interval boxes including subdivisions. Requests can repeat after
eviction. The generator supplies no terminal answers. A second
from-deck pass using the same verifier with fresh interval evaluations
reproduced all eight results in a total of 343.71 s, rounded up.
The saved answers from that pass also reproduced all eight results
offline. This checks reproducibility. The two passes share the same
floating-point kernel.

[Lean output](lean.log) lists the theorem dependencies. The stock
Lean kernel checks the finite contact construction, signed charge
comparison, active and passive composition, last-write result
and abstract obstruction. These theorems are conditional on the
analytical interfaces in [Method](METHOD.md).

## Negative tests

After accepting unmodified A and G, the [mutation suite](negative.py)
rejected 26 altered inputs and claims. It tried, among other things,
an incomplete parameter split, a strobe shift, a missing idle proof,
confused old data, an invented exit bound and a shortened recovery.
The attempts to change driver strength and column length changed
**both** copies of the netlist. They failed the recomputed physical
comparisons. The witness tests changed the permitted point,
duration, access size and presence of a passive proof.

## Independent numerical challenges

The five-launch grid benchmark gave exactly the same (C,F,P) triples
on all six positive decks at internal steps of 1 and 0.5 ps, still
checking the integer-ps observations. Only the first run at 1 ps
supplies the frozen denominator. [Extra launches](LAUNCH.md) show
that a passing sampled schedule can violate the restart requirement
in further tests.

A separate transistor implementation, capacitance matrix and RK4
solver tested two 13-command histories on **each** working deck,
including reversed data, changed rows and idle. All 156 commands
passed at the proved clocks. The minimum sampled read differential
was about 950.89 mV, the smallest sampled retention margin exceeded
180 mV and the smallest restart margin exceeded 61 mV. Every
off-row state evolved separately. The challenger shares the model
parameter values with the checker. Its [source](second.cpp) and
[adapter](second.py) have their own derivative and integration
conventions. The observations are diagnostics, with no coverage
claim between samples or across the box.

At the obstruction points and maximum loads, a 400 ps write plateau
in a 644 ps cycle left X high. The independent solver's sampled minima
at 0.5 ps were 896.40 and 956.88 mV, rounded to the nearest 0.01 mV,
on G and H. See [both resolutions](corners.log). Only the barrier
proof justifies the all-width claim.
