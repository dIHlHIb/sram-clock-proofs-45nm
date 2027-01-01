# Run serially, offline

Use Python 3.11+ and a C++17 compiler. Commands below assume a
Unix-like system and are run in this directory. Use strict binary64
nearest-rounding arithmetic with gradual underflow. The only tested
platform is macOS arm64. Keep generated model files outside this
package. All commands are local. The scripts make no network requests.

## One command for all proof checks

Use a clean copy of this directory, Python 3.11+, C++17, the
Lean 4.19.0 executable, a matching prebuilt Mathlib 4.19.0 checkout
with its dependency libraries, and the external card described below.
Set M to that checkout and CARD to the model file. Put lean on PATH
or set LEAN to its absolute executable. Optional CXX sets the compiler.
Optional BUILD selects a private scratch parent outside this tree.
With those inputs available, run

    python3 -B replay.py

No other project directory, precomputed header, second evaluator,
proposal engine, network access or library build by Lake is needed.
The script creates an empty temporary build directory, uses one
step at a time, removes the temporary build on normal exit and
never rewrites a certificate. It verifies the four manifests,
runs Lean with one worker, checks the printed dependencies, verifies
the two arithmetic budgets and stamp calculations, and rechecks
joint thresholds, face signs and all three full-box derivative
calculations. It then builds the oracle, verifies A through H using
fresh terminal queries, compares each generated answer stream with
its archive, runs the altered-certificate controls and replays the
integer checker offline. A different byte stream fails this strict
reproduction test even if it would independently verify a proof.
This checks the proofs. Discovery times and simulator benchmarks
are historical measurements and have separate commands below.

[The kernel driver](existence/kernel.py) reads the checkout's
.lake/build/lib/lean and package libraries. If only the four support
modules listed in that driver are missing, it compiles those into an
isolated overlay. A more incomplete tree needs a prebuilt dependency
set. The external card must match the pinned field digest. No card
data is in the distribution. Fresh verification without that input
is unavailable.

With Lean and Mathlib but without the card or C++ compiler use

    python3 -B replay.py --archive-only

This reduced replay trusts the saved device answers **and** the
reported all-bias calculations. It reruns both integer ledgers and
the Lean proofs. With only Python available the following arithmetic
check is also useful.

## With or without the model input

    shasum -a 256 -c FROZEN.sha256
    python3 -B archive.py final

This second command runs the ordinary checker with archived device
answers. It recomputes the queries, every charge step, coverage, clocks
and handoffs. It **trusts** the saved terminal answers. Each .bounds
file contains a SHA-256 digest and a stream of signed big-endian 32-bit
answers to cache misses. Hash the corresponding requests (13 signed
big-endian 32-bit integers per request) followed by the answer stream.
The digest checks stream identity only. A changed stream with a
new digest can contain false ceilings. The standalone checker in
the next section recomputes the device bounds without any archive.
Use the one-command replay above for the additional Lean, existence
and reproduction checks.

## Fresh device verification and synthesis

Supply your own 45 nm HP bulk PTM card. The reference raw card has
SHA-256
`c9ed2e513523c57a76912a35b2860cb85e4aaa3402b69757d84efa9cc2fb8410`.
See the [PTM project](https://mec.umn.edu/ptm/) and
[reference repository](https://github.com/CMU-SAFARI/CROW/blob/master/SPICESim/PTM_transistors/HP/45nm_HP.pm)
identified by the supplied studies. prepare.py requires the 95 used
pairs and field names to hash to
`0724eba9bb125061eeddb3f6b26936503b414cfd3d398d5330e643decc3d0f8b`.
The experiments used the normalized version supplied with the earlier
automatic write project. Only those fields are relied upon. The build
also pins the emitted header. Supply no other headers or libraries in
the build directory.

    export BUILD="$PWD/../local"
    export CARD=/absolute/path/to/45nm_HP.pm
    mkdir -p "$BUILD"
    python3 -B prepare.py
    sh build.sh oracle
    for tag in A B C D E F G H
    do
        python3 -B check.py "cases/$tag.json" "final/$tag.json" || exit 1
    done
    python3 -B negative.py final

check.py needs only oracle.so. It does not load the proposal engine,
simulation, score files or saved terminal answers. To rebuild all
answer streams in a writable copy run `python3 -B archive.py final --build`.
This repeats full interval verification and replaces .bounds files.
For new proofs use new destination paths.

    sh build.sh plan sim
    python3 -B bit.py cases/A.json "$BUILD/new.json"
    python3 -B check.py cases/A.json "$BUILD/new.json"
    python3 -B sim.py cases/A.json
    python3 -B bit.py --batch "$BUILD/batch"

Use `python3 -B batch.py "$BUILD/first"` to reproduce the initial
search engine separately. Its archived output is in proofs/ with
first.log. The updated engine's output is in final/ with second.log.
`python3 -B results.py final` and `python3 -B details.py final` regenerate
the numerical tables. Missing results raise an error. The .pending
artifacts from unsuccessful first attempts are unnecessary.

Start a new measurement with an empty destination. A resumed batch
skips existing result files. The table scripts read checkpoint data.
They do not verify timing or simulation metadata. A standalone check
of every deck as above avoids depending on the batch's file selection.

The batch checkpoints a result after each deck. Use the same batch
folder to resume at a case boundary. A .pending file carries no
claim. A malformed request, numerical problem, failed comparison
or exhausted proposal search gives UNKNOWN or a nonzero process
exit. Never infer impossibility from any such outcome.

## Original comparison theorems only

The four original comparison and exclusion files use Lean 4.19.0
with its standard library. The existence and completion files need
Mathlib as described above. Use an absolute path to a local executable.

    export BUILD="$PWD/../local"
    mkdir -p "$BUILD"
    LEAN=/absolute/path/to/lean sh lean.sh

The scripts print dependencies of the main theorems. There are no
admitted proofs. Read [Method](METHOD.md) for the exact separation
between analytical assumptions, interface lemmas and numeric checks.

## Additional numerical tests

For the second device evaluator put the unmodified second/mos.hpp from
the [read law](https://github.com/dIHlHIb/sram-read-restore-cycle)
in the private BUILD directory. Its SHA-256 must be
`85cf12af2464d6ca1fa614ddbd6488cb5745e164d55e8ea02ed300c8405e0f5e`.
The adapter writes an equivalent 130-field input and changes the
card length check to that exact size. Use the model setup above.

    python3 -B second.py
    sh build.sh second
    python3 -B challenge.py final
    python3 -B corners.py

The score simulator stamps the physical charge equations using
finger.hpp at points and solves implicit trapezoids with a secant
update. At a switch both endpoints of the new interval use the new
switch value. For each command and parameter candidate, retain
launches that have not yet violated a continuous sample requirement
and continue from each cached endpoint to test later cycles. A missed
restart can pass later. A missed read window for given F cannot.
Every admissible C is tried in increasing order until a joint success
or the cap. At each C the independent read and write choices are
searched in increasing order, with early exit on the first success.
There is no monotonicity assumption on pulse width. Scores compare
sufficient continuous-time proofs with an integer-time sample test
on five launches. The two minima need not be close.

The independent challenge explicitly instantiates every storage pair.
It groups only identical parallel shifts. It differentiates the second
device implementation, solves the full capacitance system at every
Runge–Kutta stage and includes the time derivatives of both ideal
ramps. Two histories use the low-supply hot extreme with grouped
shifts and the high-supply cold extreme with mixed per-finger shifts.
Storage starts at ±90 mV rail errors and lines and outputs at opposing
limits. The commands mix both data values, immediate reversals,
same writes, reads at different rows and idle. Voltages and parameters
persist between commands. A negative test drives the longest pulse at
the adverse high-supply cold point. Variations in smoothing, branch
cutoffs, arithmetic and time discretization matter. All trajectory
tests are diagnostics.

## Optional historical search and simulation experiment

After preparing the model and second evaluator and building all four
libraries, run `python3 -B experiment.py "$BUILD/all"` to reproduce
the second search, fresh verification, arithmetic replay, half-step
tests, additional histories and negative tests in one serial process.
The saved file of console output is [second.log](second.log). The
first and second source manifests record the exact solvers used.
The corner-only follow-up uses corners.py and [corners.log](corners.log).
The nominal negative trials in challenge.py use mixed load endpoints.
corners.py sets all shunts to their upper endpoints as in the
obstruction proof.
