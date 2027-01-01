# Two full-box checks

The smallest certified margin of a row of the charge Jacobian is
**at least 1.44 fF**. The net conductive inflow has the inward sign
on all **312** coordinate faces across the eight boxes. The second
fact alone cannot establish voltage invariance. See the
[program output](existence/recheck.log).

## Independent derivative calculation

[rows.cpp](existence/rows.cpp) uses only the pinned input header,
its own [interval operations](existence/outward.hpp) and an independent
transcription of the relevant charge formulas. It imports neither
`finger.hpp` nor `ranges.hpp`. It uses the same real equations and
sufficient pin budgets as [the original calculation](BRIDGE.md).
It independently checks material signs, the charge overdrive,
the surface inequality and the saturation factor. Each full role
rectangle includes temperature and both closed orderings of D,S.
A split keeps both children including their common midpoint.
Restricting the lower terminal's upper bound and higher terminal's
lower bound keeps every feasible ordered pair. A failed domain or
loss check leads to refinement or a nonzero exit.

Each elementary binary operation is widened to its two neighboring
binary64 numbers with `nextafter`. Decimal constants have the same
initial widening. The assumptions are nearest rounding, gradual
underflow, correctly rounded conversion, basic operations and square
root, exact power-of-two decomposition, no contraction or reassociation.
The code checks finiteness and elementary environment conditions.
For exp it divides by 4096, bounds the degree-14 Taylor remainder on
[−1/8,1/8] by 2·(1/8)¹⁵/15!, widens by 10⁻²² and squares twelve times.
For log, reduce to m in [3/4,3/2) and use z = (m−1)/(m+1).
The series for log((1+z)/(1−z)) after factoring 2z has a nonnegative
remainder at most 0.21²⁶/(27(1−0.21²)) beyond z²⁴/25. The same
series supplies log 2 from 2 log(4/3) + log(9/8) and small log1p
from z = x/(2+x). [ledger.py](existence/ledger.py) checks both
remainder budgets with rationals. These calculations still trust
the code, compiler and floating environment.

The two independent variables are D and G for a fixed or sense
input device, D and S for an access device. The program differentiates
a reduced formula in those variables. In particular,

* For h = (a + √(a²+c))/2 use h/√(a²+c) for the partial in a and
  1/(4√(a²+c)) in c. Use the conjugate form at negative a. This
  also handles the two body smoothings and the centroid width.
* For the soft numerator the derivative in the positive scale
  is binary entropy, bounded by 3/4. For the drop ratio use
  V = vs·t + j·t/(1−t), y = 1−t. Then
  dy = y²(t dvs − dV)/(j + vs·y²). The partition values are
  evaluated after polynomial division.
* An overlap of slope a ≥ 0 contributes a on its diagonal and
  −a on the other dynamic column, if any. By the triangle inequality
  dropping this pair can only weaken dominance. Indeed the slope
  factor multiplying the extra overlap capacitance is
  1 − b′ + b′/√(1−4b/κ) in [0,1], since b ≤ 0 and 0 ≤ b′ ≤ 1.
  Junction derivatives are nonnegative and at most the capacitance
  times 1 − grade·min(0,bias)/potential. The constant gate-to-bulk
  term is nonnegative too. The loss calculation discards all three
  contributions. The upper diagonal calculation restores their
  separate ceilings. In reflected coordinates two sign changes
  cancel for derivatives with respect to dynamic voltage.

| Device | D ≥ S leaves | D ≤ S leaves | Loss budgets in fF, in dynamic pin order |
|---|---:|---:|---|
| Fixed n | 427 | 2,058 | 1.25, 0.75 |
| Fixed p | 447 | 2,496 | 1.25, 0.75 |
| Access n | 77,212 | 64,900 | 0.72, 1.50 |
| Sense input n | 3,408 | 11,487 | 2, 2 |

Each of the 162,435 leaves passed both loss bounds and diagonal ≤ 8 fF
per dynamic pin. The printed decimal summaries are diagnostic only.
The decisions use outward endpoints. The separate exact expansion
counts 156 physical nodes. On an E line the 16 rows supply 48
access drains and the sense circuit adds two gates. The lower bound
is 40 − 48·0.72 − 2·2 = 1.44 fF and the diagonal ceiling is
43 + 50·8 = 443 fF. These are the extremal **certificate bounds**,
with no claim of attaining them. A 38 fF minimum gives −0.56 fF
and is rejected. Losing this test would leave invertibility undecided.

## Conductive current on the faces

[faces.cpp](existence/faces.cpp) is a new recursive enclosure of each
dynamic pin incidence on both voltage faces. It shares the original
outward device evaluator and arithmetic. It uses no certificate,
corner criterion or stored terminal answers. Free nodes range over
[−160,1180] mV. Supply, shift and temperature cover [970,1030] mV,
±25 mV and [0,85] °C. Word and sense sources may independently take
their entire ranges. Apply shifts before p reflection and negate
the returned p current. At a high wall require positive current into
the device, at a low wall negative. Each enabled switch targets a
strictly interior voltage, while a disabled switch contributes zero.

Of the sixteen role, pin and face combinations, fifteen pass a
strict favorable sign. The exception is the sense input gate at the
upper line face. For example on F at 0 °C with V = 1 V, take the
line and drain at 1180 mV, gate shift −25 mV and source at 1000 mV.
Its current into the gate is strictly negative, about −1.46·10⁻¹¹ mA.
This is a box example, with no claim that a frame reaches the face.
For the entire face that current exceeds −10⁻¹⁰ mA per finger, while
each attached access drain draws more than 2·10⁻¹⁰ mA. The worst
guaranteed count 2R·AX − N is 6. Thus on every upper line the sum
draws strictly more than 6·10⁻¹⁰ mA. [The ledger](existence/ledger.py)
checks both lines on every deck by expanding each finger separately.
The other nodes have only favorable incident pin signs.
The same bounds hold for convex combinations by linearity.

These are signs of **charge rates**. Even with constant drives,
off-diagonal capacitances mix the coordinates. For example a matrix
with rows (2,1) and (1,2) sends voltage velocity (1,−3) to current
(−1,−5). A negative first current is compatible with a rising first
voltage. Ramps can add a driven charge term too. The decisive wall
test remains the [closed-prefix comparison](BRIDGE.md#4-why-first-contact-cannot-occur).
The independent census found all 4,936 voltage guards inside
[−137,1166] mV. Extending a G face to 1180 mV fails strict containment.
A mere census of guards would not prove they are valid. Fresh
verification supplies those inequalities.
