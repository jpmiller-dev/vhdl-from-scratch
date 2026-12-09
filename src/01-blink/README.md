# blink
A simple blinking LED, the "hello world" of embedded. This however,
will be slightly more complex in that I want to use all six of the LEDs on the
board. Otherwise, this is the bare bones of what I can learn. 

## Quickstart
Run these from this directory, inside the development shell (`nix develop`).

- **1. Synthesize the netlist**
```sh
yosys -m ghdl -p "ghdl --std=08 blink.vhd -e blink; synth_gowin -top blink -json blink.json"
```
- **2. Place and route** (checking timing against the board's 27 MHz clock)
```sh
nextpnr-himbaechel --json blink.json --write pnrblink.json \
  --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=tangnano9k.cst \
  --freq 27
```
- **3. Pack the bitstream**
```sh
gowin_pack -d GW1N-9C -o blink.fs pnrblink.json
```
- **4. Program the board** (to SRAM, so it's lost on power-cycle)
```sh
openFPGALoader -b tangnano9k blink.fs
```
