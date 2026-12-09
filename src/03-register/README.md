# register
This project builds on the binary clock. The learning goal is a small control
register that the rest of the design reads from, written to via the two
buttons on the board. The register has two fields:
- an enable bit, which starts and stops the binary clock
- a 2-bit rate select, which steps the binary clock through 1, 2, 4 and 8 Hz

One button toggles the enable bit, and the other steps the rate select (wrapping
back to 1 Hz after 8 Hz). On power-up the clock runs at 1 Hz.

Reuse of the previous 02-binary-clock project allows for minimal "boilerplate"
before being able to get to the actual learning goal of this project.

Additionally, whilst doing this I ended up with a reusable button entity
(synchroniser, debouncer and edge detector) that I'll be using in the projects
further on.

## Quickstart
Run these from this directory, inside the development shell (`nix develop`).
The order of the files matters in step 1, since `register.vhd` holds the package
that `top.vhd` uses.

- **1. Synthesize the netlist**
```sh
yosys -m ghdl -p "ghdl --std=08 register.vhd button.vhd rate-gen.vhd binary-clock.vhd top.vhd -e top; synth_gowin -top top -json top.json"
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

## Notes
During development I found edge cases where if the button press was not crisp
I would get multiple "presses" per press. Additionally, my button presses are
asynchronous on both assert and deassert so I have some non-clock alignment
in the mix. I'm going to add a synchroniser, debouncer, and edge detector
all in a button entity.

This project also happened to introduce a few things I didn't know/think about.
I had to learn about packages to make names for bitfields available, so I didn't
have to hardcode indices everywhere. Additionally, since I wouldn't want to
expose individual write ports per field, having one write port with a
read-modify-write (RMW) setup was necessary. Not sure how well that'll work for
UART; might have to look at other things.

Now, I do have a nice button.vhd I can reuse. Whilst doing this I
realised my initial setup would only allow a strobing button, not a
press-and-hold. So to fix I have a strobe output and a "stable" output
which doesn't go through the edge detector. It's only synchronised and
debounced. My register implementation likely can't be 1:1 for UART in the
future, but it's a good starting point.

### Technical Knowledge Notes
- Metastability is a problem for flip-flop sampling. A flip-flop doesn't read
instantaneously. It has a setup/hold time, and if the signal changes in that
window the flip-flop can get stuck at an in-between voltage before eventually
settling to either a '0' or a '1'. How long it takes to settle isn't
predictable. The 2-FF synchroniser deals with this by letting the first
flip-flop go metastable, which then gets a full clock cycle to settle before the
second flip-flop samples it. This doesn't make a failure impossible, but it
does make it very unlikely.

- Clock domain crossing is when a signal goes from a flip-flop in one clock domain
to a flip-flop in another. If the two clocks aren't related, the timing tools
can't guarantee the setup/hold time at the receiving flip-flop, so the signal
has to be synchronised on the receiving side. For a single bit the 2-FF
synchroniser works, but a multi-bit bus needs something like a handshake or an
async FIFO, since each bit could settle on a different clock cycle. My buttons
are really the same problem, they're just coming from a "domain" with no clock
at all.
