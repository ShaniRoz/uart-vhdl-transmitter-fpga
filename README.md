# UART Transmitter in VHDL for FPGA

This project implements a UART transmitter in VHDL for an FPGA development board.  
The design receives an 8-bit parallel value from switches, sends it serially through the UART TX line, and displays the selected byte on LEDs and seven-segment displays.

## Project Overview

The UART transmitter is built from several hardware modules:

- **Finite State Machine (FSM)** for controlling the transmission sequence.
- **Baud-rate timer** for generating bit timing based on a 50 MHz clock.
- **8-bit shift register** for serializing the transmitted byte, LSB first.
- **3-bit bit counter** for counting the transmitted data bits.
- **TX output flip-flop** for driving start bit, data bits, stop bit, and idle state.
- **Top-level FPGA wrapper** for board I/O, switches, push buttons, LEDs, seven-segment displays, and UART output.

## Main Features

- UART transmission at **115200 baud**.
- **8-bit data frame** transmission.
- Start bit, data bits, and stop bit handling.
- Transmission busy/ready indication.
- FPGA board interface using switches, keys, LEDs, seven-segment displays, and UART TX.
- Modular VHDL structure suitable for synthesis and testing.

## Repository Structure

```text
.
├── src/
│   ├── bit_counter3.vhd
│   ├── de0_uart_tx.vhd
│   ├── shift_reg8.vhd
│   ├── transmitter.vhd
│   ├── tx_ff.vhd
│   ├── tx_fsm.vhd
│   ├── uart_constants.vhd
│   └── uart_timer.vhd
├── docs/
│   └── assignment.pdf
├── quartus_archive/
│   └── transmitter.qar
├── .gitignore
└── README.md
```

## Important Files

| File | Description |
|---|---|
| `de0_uart_tx.vhd` | Top-level FPGA wrapper connecting the UART transmitter to board I/O. |
| `transmitter.vhd` | Structural UART transmitter module that connects the FSM, timer, counter, shift register, and TX flip-flop. |
| `tx_fsm.vhd` | Control FSM for UART transmission states. |
| `uart_timer.vhd` | Baud-rate timing module. |
| `shift_reg8.vhd` | 8-bit shift register used to serialize data. |
| `bit_counter3.vhd` | Counts the transmitted data bits. |
| `tx_ff.vhd` | Drives the UART TX output line. |
| `uart_constants.vhd` | Defines clock frequency and baud-rate constants. |

## How It Works

1. The user selects an 8-bit value using the board switches.
2. The selected byte is loaded into the transmitter.
3. A button press generates a send pulse.
4. The FSM sends:
   - idle high state,
   - start bit `0`,
   - 8 data bits, least significant bit first,
   - stop bit `1`.
5. The UART TX line outputs the serial frame at the configured baud rate.

## Tools and Technologies

- VHDL
- FPGA development flow
- Intel Quartus / ModelSim-compatible design files
- UART serial communication
- Digital logic design

## Notes

The `quartus_archive` directory contains a Quartus archive file for convenience.  
The VHDL source files under `src/` are the main files intended for review and version control.
