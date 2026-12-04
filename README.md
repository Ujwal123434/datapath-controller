# Repeated Addition Multiplier (Verilog)

A sequential multiplier in Verilog that computes `P = A × B` by adding `A` to itself `B` times. The design is split into a **datapath** (registers, adder, comparator) and a **controller** (FSM), the standard way to partition a complex digital system.

## Overview

A fully combinational multiplier needs a large array of adders. This project takes the simplest sequential approach instead, **repeated addition**, which reuses a single adder over many clock cycles and trades speed for hardware size. To compute `17 × 5`, the hardware starts with `P = 0` and adds `17` five times, counting `B` down from 5 to 0.

The design follows the classic **datapath and controller** methodology used in RTL design:

- **Datapath:** the hardware that actually holds and processes data. It contains the registers for `A`, `P` and `B`, a 16-bit adder, and a zero comparator. It performs operations only when told to.
- **Controller:** a finite state machine (FSM) that decides *when* each operation happens. It drives control signals (`LdA`, `LdB`, `LdP`, `clrP`, `decB`) to the datapath in the correct order, and reads back a single status signal (`eqz`) to know when to stop.

Keeping the two parts separate makes the design easier to understand, debug and extend. The same datapath can be reused with a different controller, and the controller can be modified without touching the data-processing blocks. This is the same structure that scales up to more complex designs such as Booth's multiplier, GCD computation and processor control units.

### Key features

- 16-bit operands with a shared bus (`data_in`) for loading `A` and `B`
- 5-state FSM (`S0` to `S4`) with `start` / `done` handshake
- Modular design with one module per hardware block (`PIPO`, `CNTR`, `ADD`, `EQZ`)
- Self-contained testbench with `$monitor` output and VCD dump
- Verified in simulation: `17 × 5 = 85`

---

## Algorithm

```
Read A, B
P = 0
do {
    P = P + A
    B = B - 1
} while (B != 0)
STOP
```

> **Assumption:** `B` is non-zero (the loop always runs at least once).

---

## Architecture

```
            ┌──────────────┐   LdA, LdB, LdP, clrP, decB   ┌──────────────┐
 data_in ──►│              │◄──────────────────────────────│              │◄── start
            │   DATAPATH   │                               │  CONTROLLER  │──► done
            │              │──────────── eqz ─────────────►│    (FSM)     │
            └──────┬───────┘                               └──────┬───────┘
                   └─────────────────────── clk ──────────────────┘
```

### Datapath blocks

| Block | Module  | Function                                          |
|-------|---------|---------------------------------------------------|
| A     | `PIPO1` | Holds the multiplicand (parallel-in parallel-out) |
| P     | `PIPO2` | Accumulates the product, with synchronous clear   |
| B     | `CNTR`  | Holds the multiplier, loadable down-counter       |
| ADDER | `ADD`   | Computes `Z = X + Y` (A + P)                      |
| COMP  | `EQZ`   | Raises `eqz` when `B == 0`                        |

All registers are 16 bits wide and share a common `Bus` fed by `data_in`.

### Control signals

| Signal  | Direction       | Meaning                    |
|---------|-----------------|----------------------------|
| `LdA`   | controller → DP | Load A from bus            |
| `LdB`   | controller → DP | Load B from bus            |
| `LdP`   | controller → DP | Load P with adder output Z |
| `clrP`  | controller → DP | Clear P to 0               |
| `decB`  | controller → DP | Decrement B                |
| `eqz`   | DP → controller | B reached zero             |
| `start` | external → ctrl | Begin multiplication       |
| `done`  | ctrl → external | Multiplication finished    |

### Controller FSM

```
S0 ──start──► S1 ──► S2 ──► S3 ──eqz──► S4
                            ▲   │
                            └───┘ !eqz
```

| State | Action                                                     |
|-------|------------------------------------------------------------|
| S0    | Idle, wait for `start`                                     |
| S1    | `A = data_in` (assert `LdA`)                               |
| S2    | `B = data_in`, `P = 0` (assert `LdB`, `clrP`)              |
| S3    | `P = P + A`, `B = B - 1` (`LdP`, `decB`); loop until `eqz` |
| S4    | `done = 1`                                                 |

### Schematic

![RTL schematic](schematic.png)

---

## Repository structure

```
repeated-addition-multiplier/
├── ADD.v             # adder
├── CNTR.v            # register / down-counter B
├── controller.v      # FSM controller
├── EQz.v             # zero comparator
├── MUL_datapath.v    # top-level datapath
├── MUL_test.v        # testbench
├── PIPO1.v           # register A
├── PIPO2.v           # register P (with clear)
├── README.md
├── schematic.png     # RTL schematic (Vivado elaborated design)
└── waveform.png      # simulation waveform screenshot
```

---

## Simulation

The testbench loads `A = 17` (at t = 17) and `B = 5` (at t = 27), then pulses `start`.

### Run in Vivado

1. Create a new RTL project and add all `.v` files as **design sources**.
2. Add `MUL_test.v` as a **simulation source** and set `MUL_test` as the top module.
3. Click **Run Simulation → Run Behavioral Simulation**.
4. Run for at least `100 ns` and add `clk`, `start`, `data_in`, `DP.Y` (P), `DP.Bout` and `done` to the waveform.
5. For the schematic: **RTL Analysis → Open Elaborated Design → Schematic**.

### Run with Icarus Verilog (optional)

```bash
iverilog -o mul.out *.v
vvp mul.out
gtkwave mul.vcd
```

### Expected output

Columns: `time`, `P`, `done`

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

`17 × 5 = 85`. P increases by 17 on every clock, and `done` goes high once B reaches 0.

### Waveform

![Simulation waveform](waveform.png)

---

## Known limitations / next steps

- The controller uses `#` delays, which is fine for simulation but **not synthesizable**. For FPGA/ASIC, rewrite it with a synchronous reset, a separate `next_state` block and registered outputs (no delays).
- Operands are 16-bit and the product is truncated to 16 bits (no overflow flag).
- `B = 0` is not handled (the loop would run 65536 times).
- Possible upgrades: shift-add multiplier for comparison, Booth's algorithm, FPGA implementation on Basys3.

---

## Credits

Based on NPTEL *Hardware Modeling Using Verilog*, Lecture 25 (Datapath and Controller Design, Part 1) by Prof. Indranil Sengupta, IIT Kharagpur.

Author: UKL, [github.com/Ujwal123434](https://github.com/Ujwal123434)
