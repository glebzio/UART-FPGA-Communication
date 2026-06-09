# Full-Duplex UART Transceiver

Hardware UART implementation from scratch in Verilog.
Tested with Hercules terminal via FT232RL USB-TTL adapter.

## Specifications
- Baud rate: 9600 (parameterizable)
- Data bits: 8
- Parity: odd
- Stop bits: 1
- Full duplex (simultaneous TX and RX)

## Features
- TX: send byte via slide switches + button
- RX: received byte shown on 8 LEDs
- Parity error flag on status LED
- 2-FF synchronizer on RX input (metastability protection)