# UART Transmitter and Receiver with Parity-Based Error Detection

## Overview

This project implements a Universal Asynchronous Receiver-Transmitter (UART) using Verilog HDL. It consists of an 8-bit UART transmitter and receiver, supporting serial data communication with even-parity generation and checking.

The design uses finite-state machines (FSMs) to control data transmission and reception. The transmitter sends data serially, while the receiver reconstructs the original 8-bit data and checks for parity errors.

The complete design is simulated and verified using Icarus Verilog on EDA Playground.

## Features

- 8-bit serial data transmission and reception.
- Configurable baud-rate timing through the `CLKS_PER_BIT` parameter.
- LSB-first data transmission.
- 8E1 frame format:
  - 1 start bit
  - 8 data bits
  - 1 even-parity bit
  - 1 stop bit
- Even-parity generation at the transmitter.
- Parity checking at the receiver.
- TX-RX loopback integration.
- Testbench-based functional verification.

## Design Description

### 1. UART Transmitter

The transmitter uses a finite-state machine with five states:

- **IDLE:** Waits for a transmission request.
- **START:** Sends the start bit (LOW).
- **DATA:** Transmits the 8-bit input, LSB first.
- **PARITY:** Sends the calculated even-parity bit.
- **STOP:** Sends the stop bit (HIGH).

The parity bit is calculated using the reduction XOR operator:

```verilog
parity_bit <= ^data_in;
```

### 2. UART Receiver

The receiver uses a finite-state machine to detect the start bit, receive the data, check parity, and validate the stop bit.

Its outputs include:

- `rx_data`: Reconstructed 8-bit data.
- `rx_valid`: Indicates successful reception with valid parity and stop bit.
- `parity_error`: Indicates a parity mismatch.

### 3. Baud-Rate Timing

The `CLKS_PER_BIT` parameter controls the number of system-clock cycles assigned to each UART bit.

For simulation, the parameter is set to 16 to reduce simulation time. In practical hardware, it should be configured according to the system clock frequency and desired baud rate.
