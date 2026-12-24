# Task 1B: Single-cycle RISC-V CPU

An RV32I processor that runs each instruction in one clock cycle.

## Layout (inside `t1b_riscv_cpu/`)

| Path | Contents |
|---|---|
| `code/riscv_cpu.v` | CPU core |
| `code/components/` | ALU, decoders, controller, datapath, register file, muxes |
| `code/instr_mem.v`, `code/data_mem.v` | Memories |
| `code/t1_riscv_cpu.v` | Top level with the CPU and both memories |
| `code/rv32i_test_1b.s`, `.hex` | Test program |
| `.test/tb_1b.v` | Testbench |

## Run

Open `t1b_riscv_cpu/t1_riscv_cpu.qpf`, run Analysis & Synthesis, then RTL Simulation with `tb_1b`.
