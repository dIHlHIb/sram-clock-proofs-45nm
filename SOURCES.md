# Context and credit

A targeted public search for SRAM formal verification, reachability
under transistor variation, analog circuit verification, sense timing
and memory refinement found substantial related work. These results
do not establish priority.

* [Formal verification of PowerPC arrays using symbolic trajectory
  evaluation](https://www.cs.york.ac.uk/rts/docs/SIGDA-Compendium-1994-2004/papers/1996/dac96/pdffiles/42_1.pdf)
  is an early example of formal array verification.
* Ray and Bhadra, [A Mechanized Refinement Framework for Analysis of
  Custom Memories](https://www.cs.utexas.edu/~hunt/FMCAD/2007/abstract.html),
  relate interacting machines to a read/write memory. Their abstract
  discusses validation of local operating assumptions by analog
  simulation.
* [Dang, Donzé and Maler](https://www-verimag.imag.fr/~tdang/Papers/dac04.pdf)
  use hybrid-system reachability on analog and mixed-signal circuits.
  [Song et al.](https://mason.gmu.edu/~spudukot/Files/TCAD14.pdf)
  analyze SRAM stability and process variation by reachability,
  including nonlinear error control and splitting.
* Yan and Greenstreet established an **invariant set over whole clock
  periods** for a transistor toggle circuit under continuous nonlinear
  differential equations. See [Circuit Level Verification of a High-Speed
  Toggle](https://cs.utexas.edu/~hunt/FMCAD/2007/presentations/fmcad07-yan-greenstree-talk.pdf)
  (FMCAD 2007) and [Faster Projection Based Methods for Circuit Level
  Verification](https://www.aspdac.com/aspdac2008/Archive_Folder/5A_Slides/5A-3.pdf)
  (ASP-DAC 2008). The return to a common starting band used here is an
  argument of that kind. Their circuit has no addresses, read and write
  commands or write obstruction.
* Critical pulse width has a long history in SRAM design. See
  [Wang, Nalam and Calhoun](https://doi.org/10.1145/1393921.1393954)
  and the earlier supplied write package.

Additional comparisons in the review include [switch-level memory
verification](https://www.cs.cmu.edu/~bryant/pubdir/tcad91.pdf),
[read and write timing with parametric timed automata](https://largo.lip6.fr/~ema/pub/rr-lsv-2006-14.pdf)
and [steady-state variation analysis of a ten-cell array](https://past.date-conference.com/proceedings-archive/2013/PDFFILES/10.5_3.PDF).
All three precede this work. The relation between physical and abstract
memory, formal timing analysis and analog SRAM verification each have
substantial precedents. I found no matching proof of the combined
contract in the works examined. Priority remains open.

The specific contribution tested here is a single constructive chain
from a restricted nonlinear charge netlist to a repeatable mixed
schedule or an all-width write obstruction. The same checker covers
the two-way dependency between passive rows and active lines, every
shared state at recovery and the arithmetic needed by the comparison.
The new Lean proofs handle the charge-step alternative, column
composition and address-indexed last-write semantics.

## Supplied work

* The supplied automatic write package is the source of the unmodified
  device evaluator, interval oracle, error budgets, identity and model
  reader, the terminal section of DEVICE.md, the optional second reader
  and parts of the proposal cache and fresh checker. It also supplies
  the affine load comparison and conditional projection technique.
* The supplied transition package is the source of Comparison.lean
  and the starting point of the implicit solver. Its
  [device review](https://github.com/dIHlHIb/transistor-window-proofs-45nm/blob/main/REVIEW.md)
  describes the terminal reductions. The local sense and column
  packages motivated the differential latch and the signed per-row
  bounds. This version uses the ideal complementary sense source of
  the former and finite resistive reset.
* The three supplied SRAM studies motivate the use of all-time
  barriers, the wider restart sets and the powered driver handoff.
  See the [read law](https://github.com/dIHlHIb/sram-read-restore-cycle),
  [retention study](https://github.com/dIHlHIb/sram-hold-charge-certificate)
  and [write study](https://github.com/dIHlHIb/sram-write-cycle-device-margins).
  The independent simulator uses the read study's scalar law and
  the half-width geometry of the later write work.
* The inherited code is under the included MIT [license](LICENSE).
  No model card, derived parameter table or compiled program is
  included. Binary .bounds files contain query answers for these cases.
  No prior timing conclusion is used in the checker. AI-produced research, without human engineering review.
