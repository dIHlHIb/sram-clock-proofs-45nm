# Netlist guide

These are the inputs fixed in [the manifest](FROZEN.sha256) at
[15:30:22 UTC](FROZEN.utc), before the first solve. Each file
is a column netlist with an explicit row template. Supply is in
mV, temperature in °C, gate shift radius in mV, shunts in fF.
Counts are per side. PD is the n pull-down, PU the p pull-up, AX
the access device, N the sense input and P the sense feedback.

| Cell | Rows | PD/PU/AX | N/P | Supply | Temp | ±Shift | Storage | Line | Output |
|---|---:|---|---|---|---|---:|---|---|---|
| [A](cases/A.json) | 2 | 6/1/2 | 2/2 | 995–1005 | 20–40 | 12 | 26–28 | 30–33 | 12–13 |
| [B](cases/B.json) | 4 | 8/2/3 | 2/2 | 980–1000 | 10–50 | 15 | 32–34 | 36–39 | 14–15 |
| [C](cases/C.json) | 8 | 6/1/2 | 2/2 | 1000–1020 | 25–65 | 20 | 24–26 | 42–45 | 12–13 |
| [D](cases/D.json) | 4 | 10/2/4 | 3/3 | 990–1010 | 0–50 | 18 | 38–40 | 48–51 | 15–16 |
| [E](cases/E.json) | 16 | 8/2/3 | 2/2 | 985–1015 | 20–70 | 20 | 34–36 | 40–43 | 14–15 |
| [F](cases/F.json) | 8 | 9/2/3 | 3/3 | 970–1030 | 0–85 | 25 | 36–38 | 56–59 | 16–17 |
| [G](cases/G.json) | 4 | 7/4/1 | 2/2 | 980–1020 | 10–70 | 20 | 36–38 | 46–49 | 14–15 |
| [H](cases/H.json) | 16 | 9/6/1 | 3/3 | 970–1030 | 0–85 | 25 | 42–44 | 50–53 | 15–16 |

The switch pairs in each netlist give independent conductance ranges.
For example, E has two 12–14 mS precharge switches, two 32–35 mS
write switches and two 8–10 mS latch resets. Its sixteen rows give
32 storage nodes. With the two lines and the two sense outputs that
makes 36 dynamic voltages. There are 424 independent finger shifts.
Every row can be the next addressed row. For a fixed addressed bit
the other 15 bits give 32,768 possible patterns. The proof uses
per-row inequalities, so no patterns need enumeration.

The cases were constructed from the design families in the supplied
packages. They were selected to vary drive, mismatch, loading,
temperature, supply and row count, with two weak-access controls.
Their frequencies have no statistical significance.
