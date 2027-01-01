# Further experiment on the same frozen cells

After first-pass failures on A, B and D, before the second scored
batch, two changes to the untrusted search proved useful in isolation.
A's same-value drive needed shorter time steps. Two other proposed
exits failed at the original precision. For each non-final exit, try
the intersection of its own guard and the next guard. This only asks
for voltages sufficient for the next step. The checker must still
prove the exit from the actual incoming charge bound. The verifier
and the final restart test are unchanged.

Also try a smaller time step, tighter terminal tolerances and a local
grid search in P to reduce the period. An earlier strobe cannot help
if writing dominates. Keep F fixed in this additional search. Reuse
the original selected P and try offsets +16, −16, +8, −8 ps, retaining
only improvements large enough to remove a clock grid point. Use no
simulation output. If verification fails, try the linked version alone.
Count both attempts toward elapsed time. This is still an incomplete
solver. Same score, frozen device laws, simulation and correctness
conditions throughout. Report first and second results separately.
