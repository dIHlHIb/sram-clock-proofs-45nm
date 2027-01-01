# Clock guarantees for eight SRAM columns

**Under the joint convex current law, A–F each have a clock that meets
the memory contract from every allowed start, and G and H each have a
fixed start where every legal clock fails to write 0 over 1.**

For each A–F clock, every permitted fixed parameter assignment, initial
word, launch and finite command history admits at least one trajectory.
Every trajectory meets the memory contract. Each column uses its own
period across all addresses and commands. The G and H witnesses
select row 0. At the stated launch every legal timing admits a completed write,
and every such completion misses the target.

**The model matters.** At every cutoff it permits convex combinations
of limiting current triples on each finger. [An allowed F launch](JOINTS.md)
already has a discontinuous scalar current. Existence for the simulator's
single-valued cutoff rule remains open. The proofs combine [generic
Lean theorems](THEOREMS.md), [external interval checks](RECHECK.md)
and a [manual circuit argument](BRIDGE.md). They concern these equations
and precharged starts, with no silicon, uniqueness or optimality claim.

**Replay all proof checks** with `python3 -B replay.py` after setting
M and CARD as in [Reproduction](REPRODUCE.md). A card-free replay
with `--archive-only` trusts the saved device bounds.

## Schedules and historical search results

**First search 5/8, revised search 8/8 on the same designed inputs.**
The first run missed both goals frozen beforehand, six decisions and
300 s per solve. The search changed after examining those failures.
Both runs used the same score, grid and verifier. The second is not
an independent sample. The largest per-column ratio of a checked period to
its shortest passing sampled period was **244/172 = 61/43 ≈ 1.419**.
The longest revised solve including a separate from-netlist check took
**273.90 s** rounded up. These are measured times for that run.

| Certificate | Rows | Cycle ps | Sim ps | Ratio ↑ | Read enable ps | Write plateau ps | Solve s ↑ |
|---|---:|---:|---:|---:|---:|---:|---:|
| [A](final/A.json) | 2 | 196 | 156 | 1.2565 | 32 | 56 | 19.02 |
| [B](final/B.json) | 4 | 172 | 124 | 1.3871 | 32 | 88 | 45.09 |
| [C](final/C.json) | 8 | 228 | 172 | 1.3256 | 56 | 104 | 68.27 |
| [D](final/D.json) | 4 | 180 | 132 | 1.3637 | 32 | 96 | 65.16 |
| [E](final/E.json) | 16 | 188 | 148 | 1.2703 | 48 | 88 | 273.90 |
| [F](final/F.json) | 8 | 244 | 172 | 1.4187 | 48 | 120 | 197.15 |
| [G](final/G.json) | 4 | Blocked | — | — | — | — | 0.04 |
| [H](final/H.json) | 16 | Blocked | — | — | — | — | 0.03 |

[Both runs and recovery times](RESULTS.md) · [Frozen rules](BEFORE.md)
· [Netlists and boxes](CASES.md) · [Handoff audit](HANDOFF.md)
· [Math and trust boundary](METHOD.md) · [Reproduction](REPRODUCE.md)

## What repeats

Choose any initial word. Each cell starts within 90 mV of its
intended rails, both lines within 75 mV of supply and both latch
outputs within 85 mV of supply. The errors can have either sign.
For every allowed fixed parameter choice, a read reports the last
write **at that address** or its initialized bit. The differential
has the right sign and magnitude at least 500 mV for the entire
4 ps aperture. Unselected rows, reads and idle retain lows at or
below 300 mV and highs at or above 700 mV. Every operation returns
all voltages to the same bands for the updated word. Recovery can
be extended by any finite duration with precharge and reset on.

The program proves two write cases, equal and opposite old data.
The latter determines the common period in all six positive cases.
Each operation starts from the whole allowed set, including the
line and sense states left by its predecessor. In E, any of 16 rows
can be next, under all assignments of 424 independent gate offsets.

**Example E.** Read by releasing precharge and raising the word
over 0–12 ps. Release reset and start sense at 48 ps. Sample at
92–96 ps. Lower word and sense over 96–108 ps, then precharge and
reset through 188 ps. For a write, drive data over 0–124 ps, raise
the word over 12–24 ps, hold it up through 112 ps, lower it over
112–124 ps and recover through 188 ps. An idle command keeps
precharge and reset on. The initial precharge is a launch condition.
All subsequent precharges are included in the clock.

**Why the handoff matters.** On A, B and C a separate allowed
launch missed the restart band at the shortest sampled timing.
Two solvers saw these misses. For A the new high was about 898.45 mV
against a 905 mV requirement. It still represented a logical 1.
[The additional experiment](LAUNCH.md) did not change the score.

**Why G and H fail.** Use the [specified rail starts, shifts and
parameters](METHOD.md#obstruction), including negative access shifts
on the unselected rows. At least one completed write of 0 exists
for every legal clock. On every such write X stays above 856 mV
on G or 928 mV on H through setup, selection and precharge. The
required final X is at most 90 mV. The barrier even
admits any continuous word voltage between the rails starting at zero.
The archived tests use this particular launch. A universal clock must
also handle it. [The proof interface](INTERFACE.md) distinguishes
excluding successful completion from exhibiting a failing trace.
A failed search alone returns UNKNOWN.

## Arithmetic replay and a new search

Replay every integer comparison with archived terminal answers in
a few seconds using Python. This mode trusts the saved device bounds.
Rebuilding a digest can conceal a false bound. Use fresh verification
for an untrusted result.

    python3 -B archive.py final

For a fresh check supply the [external model input](REPRODUCE.md)
and set BUILD to an absolute private build directory. Then run

    python3 -B prepare.py
    sh build.sh oracle plan sim
    python3 -B bit.py cases/E.json "$BUILD/example.json"
    python3 -B check.py cases/E.json "$BUILD/example.json"
    python3 -B sim.py cases/E.json

[bit.py](bit.py) calls the separate [checker](check.py) before
releasing a local result. The checker derives the pins, clocks,
bounds and handoffs from the deck and proposed proof, without
consulting simulation, stored results or the search code.
[Format](FORMAT.md) describes the input family. [Duty.lean](Duty.lean)
proves column composition and the last-write theorem in Lean 4.
[Charge.lean](Charge.lean) proves the simultaneous comparison step.
[Premises and their checks](INTERFACE.md) · [Lean log](lean.log) · [Additional checks](CHECKS.md) · [Sources](SOURCES.md)

## Limits

* This is a symmetric 6T family with a lumped differential column,
  finite switched linear drivers, a regenerative latch and prescribed
  word and complementary sense ramps. The selected row can change.
  There is one bit per address. No independent columns, wire delays,
  power-up proof, supply transients, clock jitter or noise injection.
* The model uses large devices and shunts, fixed supply and
  temperature per history, and independent additive shifts on every
  gate. The [device law](DEVICE.md) differs from default PTM.
  Uniqueness is open. The results give no silicon
  or yield guarantee.
* Lean assumes local bounds and continuity properties. Circuit
  reduction, model evaluation, floating-point enclosures, the Python
  checker and their connection to those assumptions remain trusted.
* The numerator is the best verified schedule found. Optimality is
  open. The denominator is a sampled grid search on five launches.
  Some certified returns touch a closed restart threshold at the
  reported precision. No extra margin should be inferred.
* These are designed examples with two weak-access controls.
* The search is incomplete and can return UNKNOWN on an easily written
  column. On twelve further random columns it decided eleven. See
  [the second review](REVIEW.md).
  AI systems produced this research, and two AI systems from different
  makers reviewed it adversarially.
