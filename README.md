# eYRC 2026-27: Logic Quest (Team 6900)

Work for the **Logic Quest** theme of the [e-Yantra Robotics Competition](https://portal.e-yantra.org) 2026-27, run by e-Yantra, IIT Bombay.

## Problem statement

An alien civilization has left behind a mysterious message, split across four RFID blocks. A robot, the **RISC ROVER**, has to follow the marked paths on the arena, work out where each block belongs, and place the blocks in the right order to rebuild the message.

The theme is solved in hardware: digital logic written in Verilog, running on a DE0-Nano (Intel Cyclone IV) FPGA. In this repository the pieces are:

- a RISC-V (RV32I) processor, first single-cycle and then pipelined,
- an SPI master for the radio and RFID modules,
- a path planner in C that runs on that processor and decrypts PRESENT-80 encoded blocks,
- bring-up and testing of the robot hardware.

The official rules and task instructions are in the theme book on the e-Yantra portal.

## Tasks

| Task | What it covers | Status of the files here |
|---|---|---|
| [0](TASK%200/README.md) | Toolchain setup | Setup report generated |
| [1A](TASK%201/Task1A/README.md) | Frequency scaler and PWM generator | Saved simulation: no errors |
| [1B](TASK%201/Task1B/README.md) | Single-cycle RISC-V CPU | Saved simulation: no errors |
| [1C](TASK%201/Task1C/README.md) | Finding and adding missing instructions | **Saved build fails** |
| [2A](TASK%202/Task2A/README.md) | SPI master | Saved simulation: no errors |
| [2B](TASK%202/Task2B/README.md) | 5-stage pipelined RISC-V CPU | Saved simulation: no errors |
| [3A](TASK%203/Task3A/README.md) | Path planner with decryption (C) | Source and compiled program |
| [3B](TASK%203/Task3B/README.md) | Path planner on the pipelined CPU | Saved simulation: no errors |
| [4A](TASK%204/Task4a/README.md) | Arena | Photo |
| [4B](TASK%204/Task4b/README.md) | Robot hardware test | 33 of 33 required checks passed |

"Saved simulation" means the result file committed in this repository. It is not an official score.

## Tools

- Intel Quartus Prime Lite 20.1 and ModelSim
- `riscv64-unknown-elf-gcc` for the C program
- DE0-Nano board (Cyclone IV E, EP4CE22)

## Team

**Team 6900 — National Institute of Technology Goa (NIT Goa)**

| Team member | GitHub |
|---|---|
| Prabhat Kulkarni | [@prabhatkulkarni](https://github.com/prabhatkulkarni) |
| Aarush Akshit | [@anonymous-del-14](https://github.com/anonymous-del-14) |
| Neeraj G | [@ece1033-NeerajG](https://github.com/ece1033-NeerajG) |
| Vikhyat Jahade | [@vikhyatjahade0808](https://github.com/vikhyatjahade0808) |

**Competition material:** theme design, task boilerplate and testbenches are by [e-Yantra, IIT Bombay](https://e-yantra.org).
