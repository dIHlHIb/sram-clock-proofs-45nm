# The restart test changes a timing decision

At the shortest schedules passing the frozen simulation test, **three
of six** cases miss the required restart band in a further numerical
experiment. The first command is a write of 0 over 1. The new high
node Y should be at least V−90 mV. The two solvers give the following
signed margins in mV. Negative means late. All thresholds and the
primary score are unchanged.

| Cell | Simulated C | P | Required Y | RK4 at 0.5 ps | Trapezoids at 0.125 ps |
|---|---:|---:|---:|---:|---:|
| A | 156 | 40 | 905 | −6.553 | −6.552 |
| B | 124 | 48 | 890 | −3.014 | −3.014 |
| C | 172 | 48 | 910 | −1.505 | −1.504 |
| D | 132 | 40 | 900 | +2.251 | +2.252 |
| E | 148 | 48 | 895 | +7.479 | +7.482 |
| F | 172 | 56 | 880 | +3.331 | +3.334 |

A high near 898 mV still represents a 1. A restart miss means the
argument for composing the next operation from the stipulated box
would be invalid. No wrong read or physical failure follows from that
miss alone. These are post-freeze numerical challenges. They do
not establish impossibility for those clocks. The proved clocks must
also work from these launches.

Use minimum supply, maximum temperature and shunts, weakest switches,
negative shifts on X inverter gates and both access devices, positive
on the Y inverter gates. The sense shifts and initial line and
output voltages are as at the frozen extreme. Start the addressed
storage pair at X = V+90 mV and Y = 90 mV. The frozen flip trials
started that pair at the old rails.

The differentiated solver runs the full mixed history with alternating
off words and independent ±90 mV initial rail errors, trial 1 in
[second.cpp](second.cpp). The initial signs follow the fixed generator
there. The worst return is command 1, node Y of row 0 in all six
runs. [probe.py](probe.py) adds only the indices and voltage to its
diagnostics. [Raw values](probe.log) are in V. The independent
implicit solver uses all off words 0 and both voltages on each off
row 90 mV below their intended rails. It reruns the first operation
with three time resolutions. [Raw values](launch.log) give Y and
the margin in V. For A the complete initial state coincides. The
different off patterns on larger columns are intentional.

After [building](REPRODUCE.md) the main and second solvers, run here.

    sh probe.sh
    python3 -B probe.py ABCDEF 1
    python3 -B probe.py ABCDEF 2
    c++ -O3 -std=c++17 -fno-fast-math -ffp-contract=off -I"$BUILD" -shared -fPIC launch.cpp -o "$BUILD/launch.so"
    python3 -B launch.py
