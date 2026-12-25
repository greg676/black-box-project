# The Black Box Project

Vitis-free successor to the LOOM audio workstation. The Black Box Project migrates the
LOOM design (multichannel audio DSP with a touchscreen control plane) onto a Python/Migen
system controller, keeping the same hardware family.

- **System controller:** [greg676/dynamic-mcu](https://github.com/greg676/dynamic-mcu) — Migen/LiteX + VexRiscv, packaged as a configurable Vivado IP block with a configuration wizard.
- **Interconnect:** Vivado AXI SmartConnect, AXI DMA, and a TDM codec stream.
- **DSP engine:** a Python/Migen microcoded DSP sequencer and scheduler, driven by the touchscreen control plane.
- **Tools:** plain Vivado 2025.2 plus Python. No Vitis. Open-source C++ HLS (for example Bambu or Google XLS) is an optional later path, not a requirement.

The previous LOOM work lives in the private repo [greg676/loom](https://github.com/greg676/loom) and is kept as reference only.

## The three boxes

| Box | Role | Platform | Notes |
| --- | --- | --- | --- |
| **BlackRock** | Standalone system controller | Alchitry Pt V2 (`xc7a100tfgg484-2`) | CS42448 codec (6 in / 8 out = 3 stereo in, 4 stereo out), 2.4" ILI9341 320x240 display, XPT2046 resistive pen touch, FT601 USB 3.0. Runs on the wired BlackRock wide carrier board. |
| **BlackStone** | Expanding module | Arty Z7-20 (Zynq-7000) | PYNQ Linux, 1 GbE. |
| **GreyBox** | Optional DAW control plane | Kria KV260 (Zynq UltraScale+) | External monitor. When present it can master session output routing. |

Locked in by Gregory on 2026-12-25. See [docs/HARDWARE.md](docs/HARDWARE.md).

## Architecture (Vitis-free)

```mermaid
flowchart LR
    GUI["2.4in ILI9341 + XPT2046 pen<br/>4 tabs + Library"]
    MCU["dynamic-mcu<br/>Migen/LiteX VexRiscv<br/>packaged Vivado IP"]
    SC["Vivado AXI SmartConnect"]
    DDR["LiteDRAM<br/>256 MiB DDR3"]
    DMA["AXI DMA"]
    ASM["Assembler<br/>HL ops to micro-ops"]
    SEQ["Migen DSP sequencer<br/>and scheduler"]
    TDM["TDM codec stream"]
    CODEC["CS42448<br/>6 in / 8 out"]
    USB["FT601 USB 3.0"]

    GUI -- "control-plane settings" --> MCU
    MCU --> ASM
    ASM -- "microprogram" --> SEQ
    MCU <--> SC
    SC <--> DDR
    SC <--> DMA
    DMA <--> SEQ
    SEQ <--> DDR
    CODEC <--> TDM
    TDM <--> SEQ
    SEQ <--> USB
```

## Repository layout

```
black-box-project/
├── README.md
├── docs/
│   ├── HARDWARE.md               locked-in box specs and bench setup
│   ├── PIN-MAP.md                reconciled BlackRock Pt V2 pin map
│   ├── DSP-ARCHITECTURE.md       two-layer DSP contract and migrated action catalog
│   ├── GUI-CONTROL-PLANE.md      4-tab + Library touchscreen design
│   └── CONTROLLER-INTEGRATION.md dynamic-mcu as the system controller
├── hardware/                     board constraints, carrier notes, block-design wrappers
├── dsp/                          ISA tables, assembler, Migen DSP sequencer
└── firmware/                     controller firmware and GUI state machine
```

## Related repos

- [greg676/dynamic-mcu](https://github.com/greg676/dynamic-mcu) — Migen/LiteX system controller and packaged Vivado IP.
- [greg676/pvla](https://github.com/greg676/pvla) — PVLA logic analyzer IP (sibling Vivado IP + wizard effort).
- [greg676/loom](https://github.com/greg676/loom) — previous LOOM project (reference).

## Next milestones

1. Bring the `dynamic-mcu` packaged IP into a BlackRock block design with AXI SmartConnect (Vivado 2025.2), docs and constraints first.
2. Add the CS42448 TDM stream and I2C control as a peripheral on that interconnect.
3. Populate the high-level and micro-op ISA tables in `dsp/` (currently awaiting author), then write the assembler.
4. Bring up the ILI9341 + XPT2046 control plane and map widgets onto control-plane settings.
5. Keep the core board-agnostic so the same IP can later target BlackStone and GreyBox.
