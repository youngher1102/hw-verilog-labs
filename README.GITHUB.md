# hw-verilog-labs

Small Verilog practice modules (CS background → digital design).  
Simulated with [Icarus Verilog](http://iverilog.icarus.com/).

## Modules

| Folder | Description |
|--------|-------------|
| `counter/` | Enable counter with async active-low reset |
| `fsm/` | Moore FSM detecting serial pattern `1011` |
| `fifo/` | Synchronous FIFO (optional stretch goal) |

## Setup

```bash
brew install icarus-verilog
# optional: brew install --cask gtkwave
```

Or use [EDA Playground](https://www.edaplayground.com/) (Icarus Verilog).

## Run tests

```bash
make -C counter test
make -C fsm test
make -C fifo test
```

Each prints `PASS` on success. Waveforms: `make -C <dir> wave` (needs GTKWave).

## What I changed / learned
- Fixed `counter` testbench races by driving `rst_n`/`en` and sampling `q` on negedge (avoid same-edge race with the DUT).
- Ran Icarus Verilog locally: `counter`, `fsm` (detect `1011`), and `sync_fifo` all print `PASS`.
- Practiced two-process Moore FSM style (state register + combinational next-state), consistent with HDLBits FSMs.
