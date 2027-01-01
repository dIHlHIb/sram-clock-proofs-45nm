# Second review by another program

An independent AI review tried to refute the claims and found no error
in an accepted answer. It changed documents only. No device law,
checker, search, netlist, certificate or theorem was edited. All
simulations below are tests, with no coverage claim.

## Replay

Every step of [replay.py](replay.py) passed on a clean copy, run as
consecutive parts. All 598,308 device answers were recomputed and match
the archives byte for byte. All 26 altered cases were refused.

## Attempts to break the clocks

* **Device law.** A third transcription agrees with finger.hpp within
  2e-15 fC and 5e-9 mA at 200,000 random biases.
* **Directed search.** About 9,150 launches at the proved clocks used
  extreme and random supply, temperature, shunts, conductances, gate
  shifts, starting voltages and off-row words. None crossed a contract
  limit or a certified wall. The smallest restart margins for A to F
  were 61.6, 74.4, 65.3, 70.5, 66.4 and 74.9 mV.
* **Sampled clocks.** The misses in [LAUNCH.md](LAUNCH.md) reproduce.
  ngspice with its own BSIM4 4.8.2, set to the same model options, and a
  separate integrator give the same first-write margins to 0.02 mV.
  Directed launches miss the band by 8.1, 3.9 and 2.6 mV on A, B and C.
  D, E and F still pass, by 1.5, 6.5 and 2.1 mV.
* **Histories.** 53 random histories with 2,040 commands, every row
  separate and no state reset, kept at least 66 mV of restart margin.

## G and H from other starts

The certificates start at exact rails. The same barrier test, with the
starting margins widened to the **whole launch band**, also succeeds at
all four supply and temperature corners with the adverse gate shifts and
largest shunts. X stays above 711 mV on G and 775 mV on H. This extra
computation is not part of the released certificates.

## Tampering

Nineteen consistent changes to a netlist, clock, step or wall of A were
refused by the fresh check. Two others were accepted correctly, since a
slightly longer recovery or tighter intermediate exit is still true.
A lowered device ceiling with every hash rebuilt **passes** the
card-free replay, which trusts saved bounds. The full replay refuses it.

## Columns outside the eight

Twelve columns were drawn once at random from ranges near A to F. The
released engine decided eleven. On the other, both proposals were
refused by the checker and the answer is UNKNOWN. Four more were
designed by hand with three rows.

| PD/PU/AX | Supply mV | Temp | ±Shift | Released engine |
|---|---|---|---:|---|
| 8/1/3 | 995–1005 | 25–40 | 8 | **UNKNOWN** |
| 8/3/2 | 995–1005 | 25–35 | 10 | 252 ps |
| 8/3/2 | 990–1010 | 20–50 | 15 | UNKNOWN |
| 8/3/1 | 990–1010 | 20–50 | 15 | blocked, X above 758 mV |

The first is easy to write. Its light line, 26–29 fF, moves too far in
the first time steps of the search. With 1 ps steps the same planner
proposes 196 ps and the unchanged checker accepts it. UNKNOWN never
means impossible.

## What remains trusted

The path from the transistor column to the Lean hypotheses is a written
argument with computed bounds. Lean never sees the actual column.
