# Task 1A: Frequency scaler and PWM generator

## Modules

| File | Function |
|---|---|
| `code/frequency_scaling.v` | Divides the 50 MHz clock to 5 MHz |
| `code/pwm_generator.v` | Makes a 500 Hz clock and a 500 Hz PWM signal from the 5 MHz clock |
| `code/t1a_fs_pwm.bdf` | Block diagram that connects the two |
| `test/tb.v` | Testbench |

Paths are inside `t1a_fs_pwm/`.

## How it works

- The scaler toggles its output every 5 input cycles, so the period is 10 cycles (5 MHz).
- The 500 Hz clock toggles every 5,000 cycles of the 5 MHz clock.
- The PWM period is 10,000 cycles (2 ms). `pulse_width` runs from 0 to 20, and each step adds 5% duty cycle.

## Run

Open `t1a_fs_pwm/t1a_fs_pwm.qpf` in Quartus, run Analysis & Synthesis, then RTL Simulation.
