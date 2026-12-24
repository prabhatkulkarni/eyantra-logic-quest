# Task 2B: 5-stage pipelined RISC-V CPU

The stages are Fetch, Decode, Execute, Memory and Writeback. The block diagram is in `pl_riscv_cpu/assets/architecture.pdf`.

## Hazard handling

| Hazard | Solution |
|---|---|
| Result needed by the next instructions | Forwarding from the Memory and Writeback stages |
| Value from a load needed immediately | One-cycle stall |
| Taken branch or jump | Flush the two younger instructions |

The logic is in `code/components/hazard_unit.v` and `branching_unit.v` (BEQ, BNE, BLT, BGE, BLTU, BGEU). The decoder also handles JAL, JALR, LUI and AUIPC.

## Run

Open `pl_riscv_cpu/pl_riscv_cpu.qpf`, run Analysis & Synthesis, then RTL Simulation (testbench `.test/tb.v`).

The saved Fitter report fails because the design asks for 292 pins and the device has 154. The project is checked by simulation.
