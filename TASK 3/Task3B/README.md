# Task 3B: Path planner on the pipelined CPU

Runs the Task 3A program on the Task 2B processor in simulation.

The project is in `task3b_pl_riscv_cpu/`. Its own [README](task3b_pl_riscv_cpu/README.md) (from the e-Yantra boilerplate) gives the setup steps and memory map.

## Changes from Task 2B

- Pipeline registers `pl_reg_de.v`, `pl_reg_em.v` and `pl_reg_mw.v`
- Larger instruction and data memory for the C program
- A testbench that checks the message, every node of the path and the next run after reset

The saved simulation transcript ends with `No errors encountered, congratulations!`.
