`t2a_spi/code/t2a_spi.v` is a parameterised SPI master.

| Setting | Default |
|---|---|
| Mode | 0 (CPOL = 0, CPHA = 0) |
| Bit order | MSB first |
| Word length | 8 bits |
| SCLK | 1 MHz from a 50 MHz clock (`HALF_PERIOD` = 25) |

A pulse on `start` loads `tx_data` and pulls `cs_out` low. `busy` stays high during the transfer, and `rx_data` holds the received word when it ends.

`CPOL`, `CPHA` and `LSB_FIRST` are declared as parameters, but the logic implements only the default mode 0, MSB first.

## Run

Open `t2a_spi/t2a_spi.qpf`, run Analysis & Synthesis, then RTL Simulation (testbench `.test/tb.v`).
