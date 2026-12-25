# DSP Architecture

Migrated from the September two-layer DSP contract (`xc7a100t-product/docs/DSP_CONTRACT.md`
and `dsp/isa/*.yaml`), the July LOOM DSP architecture (`loom-fpga/docs/LOOM-DSP-ARCHITECTURE.md`),
and the July unified slot-engine notes.

The DSP engine is written in Python/Migen. No Vitis is required.

## Two layers, one assembler

The older LOOM engine executed a 256-bit macro list
(`ACTION, SRC_A, SRC_B, DST, PARAMs, STATE, FLAGS`) top to bottom every frame, with no
program counter and no branches. That list is only the high-level half.

```
Touchscreen GUI / GreyBox / local controller
        |  writes control-plane memory (high-level settings)
        v
   Assembler (host or on-box)
        |  expands high-level ops into micro-ops + sequencer graph
        v
   Sequencer (FSM)  --issues-->  Audio datapath
        |                          |
        |                          +-- DMA  <--> DDR3 (delay, history, tracks)
        v
   Local I/O (6 in / 8 out) + fabric streams
```

### Layer A: high-level ISA (control plane)

What the GUI understands. Enough opcodes for the assembler to build a node's task list
whenever settings change. Kinds named in the contract (names not locked): route, gain,
mix, filter, dynamics, delay-compensate, meter, conditional skip.

Control-plane memory uses the same map on every node. Changing a field invalidates that
node's assembled microprogram, and the assembler re-emits it.

### Layer B: microcode ISA (engine)

Each high-level instruction lowers to one or more micro-ops.

| Field | Purpose |
| --- | --- |
| opcode | Datapath primitive (multiply-add, biquad tap, dma_load, dma_store, ...) |
| src | Operand address (local in, fabric in, bus, DDR3 slot, immediate) |
| dst | Operand address (bus, local out, DDR3, meter) |
| cond | Optional predicate (flag, meter compare, sequencer state) |
| next | Sequencer edge (fall-through, skip, wait-dma, end-frame) |

DMA to DDR3 is a first-class micro-op family (read, write, stride) for delay alignment
and stateful effects.

### Sequencer, per audio frame

1. Latch inputs (local and fabric) and apply alignment delay.
2. Walk the microprogram with a state machine.
3. Conditionals may skip or choose a region of the list.
4. Issue DMA; the datapath stalls or double-buffers as specified.
5. Commit local outputs from this node's list.

At 48 kHz a frame is 20.83 us, which is 2,083 cycles at 100 MHz. The frame budget is a
constraint to set; it is not a reason to forbid branches.

### Rules carried over

- Do not implement RTL from the old 256-bit macro engine as-is.
- Do not invent high-level or micro opcodes before Gregory writes them.
- Firmware, assembler, and HDL must not each grow a private opcode table. The tables in
  `dsp/isa/` generate headers, packages, and docs.

## ISA tables: ready to populate

The September tables are still empty and marked `awaiting_author`:

- `hl_ops.yaml`: `schema: hl_ops/v0`, `ops: []`
- `micro_ops.yaml`: `schema: micro_ops/v0`, `ops: []`, with empty `seq_states` and `cond_codes`

Placeholder sequencer states in the comments: IDLE, FETCH, EVAL_COND, ISSUE, WAIT_DMA,
COMMIT_OUT, END_FRAME. Placeholder conditions: ALWAYS, SKIP_IF_FLAG, SKIP_IF_METER_LT.

Planned order: fill both tables, write the assembler with golden tests, then build the
sequencer, datapath, and DDR3 DMA in Migen.

## Candidate high-level actions from the July catalog

These July action bytes are candidates only. The contract says they may be reused as
high-level names if Gregory says so; they are not locked.

| Range | Actions |
| --- | --- |
| 0x00-0x0F routing and level | NOP, PASS, GAIN, MIX2, MIX3, CROSSFADE, PAN, MUTE |
| 0x10-0x1F filters | LPF1, HPF1, BIQUAD1, BIQUAD2, DC_BLOCK, ALLPASS, SHELF_LOW, SHELF_HIGH, NOTCH |
| 0x20-0x2F dynamics | COMPRESS, LIMIT, EXPAND, GATE, AGC, ENV_FOLLOW |
| 0x30-0x3F delay and reverb | DELAY, DELAY_FB, REVERB_TAP, REVERB_DIFF, CHORUS, FLANGER, CONVOLVE |
| 0x40-0x4F tracks | TRACK_PLAY, TRACK_REC, TRACK_LOOP, TRACK_PUNCH |
| 0x50-0x5F meters | METER_PEAK, METER_RMS, METER_VU, METER_PP, FFT_BIN |
| 0x60-0x6F utility | LATCH, SLEW, CLIP, SOFT_CLIP, DC_OFFSET, INVERT, STEREO_WIDEN, TUNER |
| 0x70-0x7F composite | LOOP_MIX, MULTI_TAP, AMP_SIM, CAB_SIM, USER_MACRO, CUSTOM |
| 0x80-0xFF | Reserved |

July macro fields, for reference when defining operands: ACTION 8, SRC_A 16, SRC_B 16,
DST 16, PARAM_A..D 32 each, STATE 32 (DDR3 pointer), FLAGS 32.

July address ranges (16-bit): TDM `0x0000-0x003F`, FT601 `0x0040-0x007F`, internal buses
`0x0080-0x0FFF`, SD tracks `0x1000-0x10FF`, meters `0x1100-0x11FF`, `0xFFFF` = none.

## Slot-command view (July)

The unified slot-engine notes describe the same idea from the UI side: one TDM slot
processor whose action list is edited by the GUI. Example commands: INPUT_GAIN_EQ,
TRACK_PLAY, TRACK_RECORD, OVERDUB_MIX, BUS_MIX, MASTER_OUT, METER, TRANSPORT_ARM,
LOOP_REGION. Slot-list edits are double-buffered and swapped at a frame boundary.
Standalone lists are short; expanded lists add FT601 / expansion slots. These command
names are design concepts, not a locked ISA.
