# Device and arithmetic assumptions

Each grouped MOS represents parallel 0.50 µm by 45 nm fingers of
the supplied write comparison law. The scalar specification is
[finger.hpp](finger.hpp) interpreted over real arithmetic with
the indicated branch limits. The 95 ordered model pairs are the
binary64 inputs identified by [prepare.py](prepare.py). Use the decimal constants as in the upstream law. Two of them are card values typed into finger.hpp: cgidl and the bottom junction grading. They equal the values in the pinned card. The adopted 45 nm HP
BSIM4 comparison convention selects cvchargemod 1, omits the oxide ratio factor in p gate leakage and omits gate and body resistances. For the pinned card this factor equals 1, so leaving it out changes nothing. Supply and temperature are constant along a history.
At every current tie allow the convex hull of limiting joint
pin tuples, including the scalar cutoffs. [The exact tie rule](JOINTS.md)
fixes the real scalar reference, which branches enter its graph and
the meaning of an admissible solution. [The bridge](BRIDGE.md)
proves existence for this interpretation. Geometry subtracts twice WINT from the drawn width for the channel.
Drain and source areas are 0.050 and 0.055 µm², perimeters 0.80 and
0.70 µm and free sidewalls 0.30 and 0.20 µm. The series term and
temperature correction are doubled relative to the 1 µm version.

## Terminal enclosures

[oracle.cpp](oracle.cpp) returns signed, scaled upper bounds for
individual pins. It evaluates both closed exchange halves, retaining
the physical junctions, and narrows each box to the coordinate
projections of the half. Empty halves can be dropped. Both children
of each midpoint split share the boundary. Scalar corners and the
tolerance steer the subdivision only. On any accepted box use the
actual interval upper endpoint even if it exceeds the target. Take the
largest and round upward after scaling. If an operation fails, subdivide
or reject. No device sample can be accepted in place of an enclosure.
Linear bounds valid on both branch limits hold on their convex hull.
The single-pin evaluator skips the other outputs, which do not enter
the requested formula.

## Why the endpoint tests enclose the branch

The [earlier review](https://github.com/dIHlHIb/transistor-window-proofs-45nm/blob/main/REVIEW.md)
motivated these reductions. The necessary signs come from the
input tests in [rows.cpp](existence/rows.cpp), the constructor and
the successful full-domain evaluations. The explicit arguments of
each increasing function are evaluated together at their lower
endpoints and together at their upper endpoints. Variables captured
from the surrounding calculation retain their full intervals.

* The derivative of (x + √(x²+c))/2 lies between zero and one
  for c > 0. This gives the two body smoothings, accumulation,
  surface and gate-width monotonicities, with the signs shown
  in the evaluator. In poly depletion the subtracted term has
  derivative bounded by 1 − 1/√(1+2y/poly) for nonnegative excess
  y. Thus the corrected gate voltage is nondecreasing.
* Junction charge for positive bias integrates a positive multiple
  of (1+t/P)^(−grade) from zero to the bias. It increases both
  with the bias and with P. The nonpositive quadratic has the same
  monotonicities. [Overlap and partition derivatives](RECHECK.md)
  and the explicit polynomials in [BRIDGE](BRIDGE.md) give
  nonnegative slopes for the remaining charge endpoint tests.
* The normalized saturation root f obeys
  f/(1−f) = Y + j(2−f) with Y,j positive. The left side increases
  from 0 to infinity and the right side decreases, so 0 < f < 1
  and the root increases with Y and j. For saturation a, applied
  drop V and smoothing δ, the effective drop d satisfies
  V = d + δd/(a−d), 0 ≤ d < a. Therefore d increases with V
  and a, and extra = V − d increases with V and decreases with a.
  The same identity for the charge partition gives the bounds on t.
* Channel conductance x/(1+Rx) increases for x ≥ 0 and R > 0.
  The centroid capacitance increases with overdrive. The length
  correction log(1+cz)/c is the integral of 1/(1+ct) from 0 to
  z ≥ 0, increasing in z and decreasing in c > 0.
* The two tunneling numerators before regularization integrate
  t exp(−t) and (d−t) exp(−t) from 0 to d. Each lies between
  exp(−d)d²/2 and d²/2. Adding half the denominator regularizer
  to each numerator preserves the fraction bounds [exp(−d)/2,1/2].
  The leakage factor z³/(0.0002+z³) increases for z ≥ 0.
* s log(1+exp(f x/s)) increases in x and is nondecreasing in positive
  s for f>0. The derivative in s is binary entropy in natural units.
* The saturation root d satisfies d/(1−Ad/w)=E+z(2w−Ad), 0≤Ad/w<1.
  The two sides move in opposite directions as d increases. Thus d
  increases with w,E,z and decreases with A.
* For effective drop d, put k=W C(u) u/L, h=1/μ, j=1/(2 velocity L),
  b=A/(2w), D(d)=h+jd+Rk(1−bd) and f(d)=dk(1−bd)/D(d). Subtract f(o)
  at a fixed binary64 center o. Exact expansion gives

      f(d) = f(o) + (d−o)[k(1−b(d+o))−f(o)(j−Rkb)]/D(d).

  Intersect that range with the direct one. The lower bound 1−bd≥1/2
  is used only on the actual drop.

## Arithmetic

[ranges.hpp](ranges.hpp) assumes IEEE binary64 nearest rounding, gradual
underflow, correctly rounded basic operations and square root, no
reassociation, no fused contraction and ordinary decimal conversion.
It widens basic results r by |r| times 2⁻⁵⁰ plus 10⁻²⁸⁰. Exponential
uses degree 12 after division by 4096, twelve squarings and relative
padding 3×10⁻¹¹. Log uses power-of-two reduction, the odd series through
degree 35 and padding 2×10⁻¹². There are separate small log1p and atan
rules. [errors.py](errors.py) checks rational error budgets. The model,
endpoint reductions, branch implementation, floating environment,
compiler and checker remain trusted. There is no machine-checked theorem
of their correctness. The point solver has its own cutoff and smoothing
conventions and shares the extracted parameters. Agreement is a test,
never an enclosure.
