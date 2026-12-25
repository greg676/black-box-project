# Controller Integration

How [greg676/dynamic-mcu](https://github.com/greg676/dynamic-mcu) becomes the BlackRock
system controller, without Vitis.

## What dynamic-mcu provides

dynamic-mcu is a Migen/LiteX + VexRiscv SoC for the Alchitry Pt V2. Its stages, as recorded
in that repo:

| Stage | Scope |
| --- | --- |
| 0 | Minimal VexRiscv, FTDI UART, BRAM, heartbeat LED |
| 1 | LiteDRAM DDR3, 256 MiB, plus memory test |
| 2 | LiteDRAM copy DMA and external JTAG debug |
| 3 | Board-agnostic MCU core with optional AXI interfaces (`S_AXI_DDR`, `M_AXI_DP`, `S_AXIS`/`M_AXIS`), packaged as Vivado 2025.2 IP `dynamic_mcu` 1.0 with a configuration wizard |

The end product of dynamic-mcu is that packaged, configurable Vivado IP block. Black Box
uses the IP; it does not fork the core.

## Planned BlackRock block design

```mermaid
flowchart TB
    MCU["dynamic_mcu IP<br/>VexRiscv + LiteDRAM"]
    SC["AXI SmartConnect"]
    DMA["AXI DMA / CDMA"]
    PER["Control peripherals<br/>codec I2C, display SPI, touch SPI, LEDs"]
    DSP["Migen DSP sequencer<br/>AXI-Lite control + AXI-Stream audio"]
    TDM["TDM codec stream<br/>CS42448"]
    FT["FT601 USB 3.0"]

    MCU -- "M_AXI_DP" --> SC
    SC --> DMA
    SC --> PER
    SC --> DSP
    DMA <--> DSP
    TDM <--> DSP
    FT <--> DSP
    MCU <-- "DDR3" --> MEM["256 MiB DDR3"]
```

Responsibilities:

- **Controller firmware** runs the touchscreen GUI, writes control-plane settings, and runs
  or triggers the assembler that emits the DSP microprogram.
- **AXI SmartConnect** joins the controller's data port to DMA, peripherals, and the DSP
  control registers. It is a standard Vivado IP and needs no Vitis.
- **DMA** moves delay lines, track audio, and history between DDR3 and the DSP engine.
- **TDM stream** carries the CS42448 channels (`C15`, `G22`, `G21`, `E18`, `F18`).
- **DSP sequencer** is Migen-generated Verilog with AXI-Lite and AXI-Stream ports, so it
  drops into the block design like any other IP.

## Console and debug on the wide carrier

- Console UART: FTDI USB serial, `AA21` FPGA TX / `AA20` FPGA RX. Not the CMSIS-DAP probe UART.
- JTAG pins: `Y3`, `AA3`, `AA1`, `AB1`. Signal roles on the Br Wide carrier differ from the
  native connector order; see [PIN-MAP.md](PIN-MAP.md) before connecting a debug probe.
- LED rule: every image blinks an onboard LED at a distinct rate.

## Open integration items

- Choose which dynamic-mcu IP options (DDR port, DMA, stream ports, debug) the BlackRock
  configuration enables.
- Decide whether the DSP engine owns its own DDR3 port or shares through the controller.
- Define the control-plane memory map shared by firmware, assembler, and sequencer.
