# Hardware

Locked in by Gregory on 2026-12-25. Earlier September notes left the BlackRock / BlackStone
board assignment open; this page is the current mapping.

## Box family

| Box | Role | Board | FPGA | Interfaces |
| --- | --- | --- | --- | --- |
| **BlackRock** | Standalone system controller | Alchitry Pt V2 | Artix-7 `xc7a100tfgg484-2` | CS42448 codec, 2.4" ILI9341 + XPT2046 pen touch, FT601 USB 3.0, 256 MiB DDR3 |
| **BlackStone** | Expanding module | Arty Z7-20 | Zynq-7000 | PYNQ Linux, 1 GbE |
| **GreyBox** | Optional DAW control plane | Kria KV260 | Zynq UltraScale+ | External monitor |

## BlackRock

| Item | Spec | Source |
| --- | --- | --- |
| FPGA | Artix-7 XC7A100T, FGG484, speed grade -2; 63,400 LUTs, 126,800 registers, 240 DSP slices | vault `HARDWARE.md` |
| Clock | 100 MHz onboard oscillator (`W19`) | `alchitry.xdc` |
| Reset | Active-low reset (`N15`) | `alchitry.xdc` |
| DDR3 | 256 MiB, MT41K128M16, 16-bit | vault `HARDWARE.md`; dynamic-mcu Stage 1 |
| Codec | CS42448, 6 analog inputs / 8 analog outputs (3 stereo in, 4 stereo out), TDM, 48 kHz, 12.288 MHz MCLK | slot-engine notes; Gregory 2026-12-25 |
| Codec control | I2C on `B20` (SCL) / `C14` (SDA); address straps `a0`=`E13`, `a1`=`E14`; reset `D14` (active low) | `alchitry.xdc` |
| Display | 2.4" ILI9341, 320x240, SPI | Gregory 2026-12-25 |
| Touch | XPT2046 resistive pen touch, PENIRQ `R4` | Gregory 2026-12-25; `alchitry.xdc` |
| USB 3.0 | FT601 FIFO bridge on the Ft+ add-on | `loom-fpga/PIN-MAP.md` |
| Console UART | FTDI USB serial: `AA21` FPGA TX, `AA20` FPGA RX (host device seen as `/dev/ttyUSB1` on the bench) | `alchitry.xdc`; dynamic-mcu |
| JTAG | `Y3`, `AA3`, `AA1`, `AB1` on the Bank C connector | `alchitry.xdc`; see pin-role notes in [PIN-MAP.md](PIN-MAP.md) |
| Onboard LEDs | `led[0..7]` = `P19, P20, T21, R19, V22, U21, T20, W20` | `alchitry.xdc` |

### Carrier and bench setup

- BlackRock uses Gregory's already-wired **BlackRock wide carrier board**, replacing the bench BlackRock wiring. The two boards (Pt V2 and the codec/display side) connect onto that carrier.
- Stack described in the older stack map: Pt V2, then Ft+ (codec, FT601, display/touch/SD/flash connections), then the Br wide breakout headers.
- **Console UART is the FTDI USB chip (`AA21`/`AA20`), not the CMSIS-DAP probe UART.**
- JTAG stays on the same JTAG pins (`Y3`/`AA3`/`AA1`/`AB1`).
- `F19`/`B15` are the touch UART (`t_rx`/`t_tx`), not the USB console.
- `E13`, `E14`, `D14`, `T5`, `U5` are touch-header / codec-control pins, not onboard LEDs.

### Standing LED rule

Every gateware image and application must blink an onboard LED at a clearly distinct rate,
so it is obvious which design is running. The shared convention used by dynamic-mcu:

| LED | Pin | Meaning |
| --- | --- | --- |
| `led[0]` | `P19` | Branch heartbeat (dynamic-mcu uses 15 Hz) |
| `led[1..3]` | `P20`, `T21`, `R19` | Live status (PLL lock / DMA done / spare) |
| `led[4..7]` | `V22`, `U21`, `T20`, `W20` | 4-bit binary version/stage ID (`led[4]` LSB) |

## BlackStone

Arty Z7-20 (Zynq-7000) expanding module with PYNQ Linux and 1 GbE. Pin and slot details
are not migrated yet.

## GreyBox

Optional Kria KV260 (Zynq UltraScale+) DAW control plane with an external monitor.
When GreyBox joins a session, the older product notes say it masters output assignment.

## Workflow

Plain Vivado 2025.2 for synthesis, implementation, and block designs. Python/Migen/LiteX
generates the controller and DSP logic. No Vitis.
