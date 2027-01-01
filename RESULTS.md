# Frozen timing comparison

C is the complete common period. F is read enable start. P is the
write plateau after the word rise. All clock quantities are in ps.
The two recoveries run with both reset and precharge on. Gap is the
minimum certified sense difference over the entire aperture. The
ratio uses the shortest verified proposal divided by the first
passing sampled period. The search can leave shorter clocks undecided.
Seconds include fresh interval verification. Build, Lean, queue wait,
supplemental attacks and later rechecks are excluded. Time spent
waiting *within* a run on the shared machine remains in wall time.

[Scoring rules](BEFORE.md) · [Cases](CASES.md) · [First log](first.log)
· [Revised search](SECOND.md) · [Second log](second.log)

The two NO rows are barriers at exact-rail launches. To infer an actual
bad run at each proposed schedule requires continuation at the witness.
The scores used this convention in both runs. The [later existence
argument](BRIDGE.md) supplies continuation under the joint convex
current convention. Deterministic cutoff existence remains open.

## Main engine, second run

| Case | Decision | C | F | P | Read recovery | Write recovery | Gap mV | Sim C | Ratio ↑ | Solve s | Sim s |
|:---|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| A | YES | 196 | 32 | 56 | 104 | 104 | 907 | 156 | 1.2565 | 19.01261 | 0.50579 |
| B | YES | 172 | 32 | 88 | 80 | 48 | 844 | 124 | 1.3871 | 45.08699 | 0.36657 |
| C | YES | 228 | 56 | 104 | 112 | 88 | 830 | 172 | 1.3256 | 68.26613 | 0.53436 |
| D | YES | 180 | 32 | 96 | 88 | 48 | 863 | 132 | 1.3637 | 65.16 | 0.39682 |
| E | YES | 188 | 48 | 88 | 80 | 64 | 666 | 148 | 1.2703 | 273.89307 | 0.40658 |
| F | YES | 244 | 48 | 120 | 136 | 88 | 517 | 172 | 1.4187 | 197.14308 | 0.59832 |
| G | NO | — | — | — | — | — | — | — | — | 0.03391 | — |
| H | NO | — | — | — | — | — | — | — | — | 0.02801 | — |

8 decisions.
Maximum ratio 61/43 ≤ 1.4187.
Total solve time 668.62380 s.

* G blocks at 1020 mV and 10 °C. X stays above 856 mV.
* H blocks at 1030 mV and 0 °C. X stays above 928 mV.

The second run is after inspecting the first. It uses the same
netlists, grid, charge law, acceptance test and numerical reference.
See [all return times and margins](HANDOFF.md). The second engine
searches several P values. In particular a longer plateau can reduce
the recovery time needed to return to the same high-node band.

## First run

| Case | Decision | C | F | P | Read recovery | Write recovery | Gap mV | Sim C | Ratio ↑ | Solve s | Sim s |
|:---|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| A | UNKNOWN | — | — | — | — | — | — | 156 | — | 1.28119 | 0.50271 |
| B | UNKNOWN | — | — | — | — | — | — | 124 | — | 6.0107 | 0.36608 |
| C | YES | 244 | 56 | 104 | 128 | 104 | 830 | 172 | 1.4187 | 38.22242 | 0.55868 |
| D | UNKNOWN | — | — | — | — | — | — | 132 | — | 10.5241 | 0.40013 |
| E | YES | 220 | 48 | 96 | 112 | 88 | 666 | 148 | 1.4865 | 20.97712 | 0.42327 |
| F | YES | 252 | 48 | 120 | 144 | 96 | 517 | 172 | 1.4652 | 321.03506 | 0.63079 |
| G | NO | — | — | — | — | — | — | — | — | 0.03439 | — |
| H | NO | — | — | — | — | — | — | — | — | 0.02624 | — |

5 decisions.
Maximum ratio 55/37 ≤ 1.4865.
Total solve time 398.11122 s.

* A had no accepted same-bit write proposal.
* B failed a read exit at 80 ps on face 8, gap −16,702,000.
* D failed a flip exit at 102 ps on face 4, gap −2,786,000.
* G blocks at 1020 mV and 10 °C. X stays above 856 mV.
* H blocks at 1030 mV and 0 °C. X stays above 928 mV.

The first run missed the six-decision goal and the 300 s goal.
A failed to propose the same-bit case because the first explicit
write step let the trial guard grow too far. On B and D the fresh
checker rejected unnecessarily tight intermediate voltage exits.
The recorded gaps are in nano-fC and describe failed comparisons,
with no implication of a physical violation. The revised search asks only for inclusion
in the next step and still requires every original restart bound.
See [SECOND.md](SECOND.md) for the independent search changes.

