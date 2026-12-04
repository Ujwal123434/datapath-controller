# Datapath Designs

## 1. Repeated Addition Multiplier

Implements multiplication using repeated addition with a datapath and controller architecture.

- 16-bit datapath with registers for A (multiplicand), P (product) and B (multiplier counter).
- 16-bit adder for accumulating the product.
- Zero comparator to detect the end of the loop.
- 5-state FSM controller (S0 to S4) with `start` / `done` handshake.
- Inputs: `clk`, `start`, `data_in`
- Outputs: `done`, `eqz`
- Verified in simulation: `17 × 5 = 85`
- Designed and simulated using Vivado.

---
