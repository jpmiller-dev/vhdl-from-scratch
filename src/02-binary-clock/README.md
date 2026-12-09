# binary clock
This project, whilst also blinking LEDs, is intended to work towards
the "final project" of a full UART TX/RX that I can talk to/with a separate
device. The learning goal is to design a clock-enable strobe at 1 Hz, thus
turning the 6 onboard LEDs into a binary clock (counting seconds from 0–59;
press S1 to reset to 0).

This clock-enable strobe will essentially provide the same functionality the
Baud Rate Generator will fill (a pulse one sysclk cycle wide at a specific
frequency).

This is also my first design split into sub-entities, instantiated by a
top-level entity.

## Quickstart
Run these from this directory, inside the development shell (`nix develop`).

- **1. Synthesize the netlist**
```sh
yosys -m ghdl -p "ghdl --std=08 binary-clock.vhd -e top; synth_gowin -top top -json top.json"
```
- **2. Place and route** (checking timing against the board's 27 MHz clock)
```sh
nextpnr-himbaechel --json top.json --write pnrtop.json \
  --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=tangnano9k.cst \
  --freq 27
```
- **3. Pack the bitstream**
```sh
gowin_pack -d GW1N-9C -o top.fs pnrtop.json
```
- **4. Program the board** (to SRAM, so it's lost on power-cycle)
```sh
openFPGALoader -b tangnano9k top.fs
```
