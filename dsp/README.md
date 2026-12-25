# dsp/

The microcoded DSP engine:

- `isa/` — high-level opcode and micro-op tables. These are the single source for firmware, assembler, and HDL, and are waiting for Gregory to fill them in.
- Assembler that lowers control-plane settings into a microprogram, with golden tests.
- Migen sources for the sequencer, scheduler, datapath, and DDR3 DMA.

See [docs/DSP-ARCHITECTURE.md](../docs/DSP-ARCHITECTURE.md).
