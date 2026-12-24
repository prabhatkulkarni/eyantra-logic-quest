# Task 1C: Finding and adding missing instructions

A second copy of the single-cycle CPU, tested with `code/rv32i_test_1c.s`, which targets instructions the core does not yet handle (LUI, AUIPC, JALR).

## Current state: does not build

The saved Quartus report ends in Analysis & Synthesis errors, and the saved simulation result is `Errors`.

Known problems in the committed code:

1. `datapath.v` connects ALU ports `.alucontrol` and `.result`, but `alu.v` names them `alu_ctrl` and `alu_out`.
2. The ALU control is 4 bits in the controller and datapath, but 3 bits in `alu_decoder.v` and `alu.v`. The codes for SRA and SRL get cut to ADD and SUB.
3. `alu.v` has no shift-right operation.
4. `main_decoder.v` has no case for JALR (opcode `1100111`).

## Run

Open `t1c_riscv_cpu/t1_riscv_cpu.qpf`; the testbench is `.test/tb_1c.v`.
