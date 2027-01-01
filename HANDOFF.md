# Handoff audit

Each row gives the latest proved return in ps for each obligation. The last step then covers every remaining duration. The cycle includes both clock-grid rounding and the minimum recovery rule.

| Cell | Off row | Idle | Read | Same write | Flip write | Cycle |
| --- | --- | --- | --- | --- | --- | --- |
| A | 36 | 36 | 104 | 102.5 | 194 | 196 |
| B | 48 | 36 | 106 | 136 | 170.5 | 172 |
| C | 72 | 72 | 136 | 160 | 227.6 | 228 |
| D | 48 | 48 | 108 | 147 | 178.5 | 180 |
| E | 72 | 72 | 134 | 148 | 188 | 188 |
| F | 156 | 120 | 128 | 178 | 243.6 | 244 |

The smallest inner margin in mV at return, across both signs of every applicable voltage and all covering leaves, follows. Zero is allowed by closed containment. Each of the charge tests used to prove a tighter exit or exclude contact is strict.

| Cell | Off row | Idle | Read | Same write | Flip write |
| --- | --- | --- | --- | --- | --- |
| A | 7 | 7 | 11 | 2 | 1 |
| B | 9 | 1 | 9 | 9 | 2 |
| C | 0 | 4 | 1 | 3 | 0 |
| D | 0 | 2 | 9 | 11 | 0 |
| E | 0 | 3 | 5 | 5 | 0 |
| F | 0 | 1 | 3 | 2 | 0 |

## How to use A

For A, release for a read at 0, raise W over 0–12, start sense at 32, sample anywhere from 76 through 80, then lower W and enable over 80–92. Reapply precharge and reset at 92. For a write, drive data from 0 through 92, raise W over 12–24, hold through 80 and lower over 80–92. Precharge resumes at 92. The next command in either case can start at 196.

These are the final certified voltage boxes in mV for canonical polarity. All use X low and Y high on exit. Supply ranges from 995 to 1005 mV. Swap each pair for the other polarity. The off-row proof shares the physical lines with the active proof.

| Phase | X | Y | L | H | A | B |
| --- | --- | --- | --- | --- | --- | --- |
| Off row | -30…29 | 922…1072 | — | — | — | — |
| Idle | -31…31 | 922…1075 | 987…1011 | 988…1011 | 980…1020 | 980…1020 |
| Read | -23…22 | 946…1041 | 941…1011 | 985…1016 | 966…1021 | 979…1028 |
| Same write | -22…21 | 951…1039 | 932…1011 | 989…1011 | 980…1019 | 979…1024 |
| Flip write | -22…22 | 916…1027 | 989…1011 | 989…1011 | 982…1018 | 982…1018 |

## Work by cell

The five coverage counts follow the same column order as above. A device query can require many interval subdivisions. Values are from fresh checking in the timed solve.

| Cell | Leaves | Steps | Device queries | Interval boxes | Check s |
| --- | --- | --- | --- | --- | --- |
| A | 1/1/1/1/1 | 294 | 36096 | 2369070 | 10.80062 |
| B | 1/1/1/2/2 | 476 | 50726 | 7268506 | 30.94766 |
| C | 1/1/1/1/2 | 544 | 63433 | 9672042 | 43.62629 |
| D | 1/1/1/1/3 | 504 | 65306 | 11832788 | 43.47382 |
| E | 1/1/1/1/8 | 1134 | 143139 | 26447210 | 225.73958 |
| F | 2/2/4/2/8 | 1978 | 238786 | 47619730 | 153.24807 |

## Shortest sampled schedules

The test uses implicit trapezoids and five fixed launches per operation. F is the sense start. P is the full-height write plateau. Times are ps.

| Cell | C | F | P |
| --- | --- | --- | --- |
| A | 156 | 16 | 40 |
| B | 124 | 16 | 48 |
| C | 172 | 16 | 48 |
| D | 132 | 16 | 40 |
| E | 148 | 16 | 48 |
| F | 172 | 16 | 56 |

