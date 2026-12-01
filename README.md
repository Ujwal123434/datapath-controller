Repeated Addition Multiplier (Verilog)


A sequential multiplier in Verilog that computes `P = A × B` by adding `A` to itself `B` times. The design is split into a datapath (registers, adder, comparator) and a controller (FSM), the standard way to partition a complex digital system.

---
Algorithm
```
Read A, B
P = 0
do {
    P = P + A
    B = B - 1
} while (B != 0)
STOP
```
Assumption: `B` is non-zero (the loop always runs at least once).
---
Architecture
```
            ┌──────────────┐   LdA, LdB, LdP, clrP, decB   ┌──────────────┐
 data_in ──►│              │◄──────────────────────────────│              │◄── start
            │   DATAPATH   │                               │  CONTROLLER  │──► done
            │              │──────────── eqz ─────────────►│    (FSM)     │
            └──────┬───────┘                               └──────┬───────┘
                   └─────────────────────── clk ──────────────────┘
```
Datapath blocks
Block	Module	Function
A	`PIPO1`	Holds the multiplicand (parallel-in parallel-out)
P	`PIPO2`	Accumulates the product, with synchronous clear
B	`CNTR`	Holds the multiplier, loadable down-counter
ADDER	`ADD`	Computes `Z = X + Y` (A + P)
COMP	`EQZ`	Raises `eqz` when B == 0
All registers are 16 bits wide and share a common `Bus` fed by `data_in`.
Control signals
Signal	Direction	Meaning
`LdA`	controller → DP	Load A from bus
`LdB`	controller → DP	Load B from bus
`LdP`	controller → DP	Load P with adder output Z
`clrP`	controller → DP	Clear P to 0
`decB`	controller → DP	Decrement B
`eqz`	DP → controller	B reached zero
`start`	external → ctrl	Begin multiplication
`done`	ctrl → external	Multiplication finished
Controller FSM
```
S0 ──start──► S1 ──► S2 ──► S3 ──eqz──► S4
                            ▲   │
                            └───┘ !eqz
```
State	Action
S0	Idle, wait for `start`
S1	`A = data_in` (assert `LdA`)
S2	`B = data_in`, `P = 0` (`LdB`, `clrP`)
S3	`P = P + A`, `B = B - 1` (`LdP`, `decB`); loop until `eqz`
S4	`done = 1`
Schematic
![RTL schematic](schematic.png)
---
Repository structure
```
repeated-addition-multiplier/
├── ADD.v             # adder
├── CNTR.v            # register/counter B
├── controller.v      # FSM controller
├── EQz.v             # zero comparator
├── MUL_datapath.v    # top-level datapath
├── MUL_test.v        # testbench
├── PIPO1.v           # register A
├── PIPO2.v           # register P (with clear)
├── README.md
├── schematic.png     # RTL schematic
└── waveform.png      # GTKWave simulation screenshot
```
---
Simulation
The testbench loads `A = 17` (at t = 17) and `B = 5` (at t = 27), then pulses `start`.
Run with Icarus Verilog:
```bash
iverilog -o mul.out *.v
vvp mul.out
gtkwave mul.vcd
```
Expected output (`time  P  done`)
```
  0   x  x
  6   x  0
 35   0  0
 45  17  0
 55  34  0
 65  51  0
 75  68  0
 85  85  0
 88  85  1
```
`17 × 5 = 85`. P goes up by 17 on each clock and `done` goes high once B reaches 0.
Waveform
![GTKWave waveform](waveform.png)
---
Known limitations / next steps
The controller uses `#` delays and an `initial`-style testbench flow, which is fine for simulation but not synthesizable. For FPGA/ASIC, rewrite with a synchronous reset, a `next_state` block and registered outputs (no delays).
Only 16-bit operands, and the product is truncated to 16 bits (no overflow flag).
`B = 0` is not handled (the loop would run 65536 times).
Possible upgrades: shift-add multiplier for comparison, Booth's algorithm (Lecture 27), FPGA implementation on Basys3.
---
