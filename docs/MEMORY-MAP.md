# BlackRock Memory Map and Internal Control/Status Register Specification

Revision 0.1, 2026-12-27. Applies to BlackRock on the Alchitry Pt V2
(xc7a100tfgg484-2) and on the Au V2 bench board (xc7a35tftg256-2); the address
map is identical on both. Pin maps: [PIN-MAP.md](PIN-MAP.md),
[PIN-MAP-AU-V2.md](PIN-MAP-AU-V2.md). Toolchain: Vivado 2025.2 plus
Python/Migen, no Vitis.

Status legend used throughout:

- **Verified**: read from the packaged IP CSR files
  (`dynamic-mcu/ip_repo/dynamic_mcu_1.0/csr.csv`,
  `dynamic-sdio/ip_repo/dynamic_sdio_1.0/doc/csr.csv`) or from the Stage 1
  block-design scripts in `hardware/`.
- **Specified**: proposed BlackRock register layout for blocks not yet written
  in RTL (`blackrock_sysctrl_0`, `blackrock_tdm_0`, `blackrock_i2s_mic_0`,
  `blackrock_ui_dma_0`, `blackrock_dsp_0`, the boot ROM auto-loader). These
  are the design baseline for implementation and may change in review.

All registers are 32-bit, little-endian at the AXI4-Lite interface unless
noted. LiteX multi-word CSRs are big-endian word order (high word at the lower
address). Access: RW read/write, RO read-only, W1C write 1 to clear,
WO write-only (reads as 0).

## 1. Top-level VexRiscv address map (verified)

| Start | End | Size | Region | Notes |
| --- | --- | --- | --- | --- |
| `0x0000_0000` | `0x0000_FFFF` | 64 KiB | Boot ROM | `config_cpu_reset_addr = 0`; holds the LiteX BIOS today, planned BlackRock SPI-flash auto-loader (section 8) |
| `0x1000_0000` | `0x1000_7FFF` | 32 KiB | On-chip SRAM | |
| `0x4000_0000` | `0x4FFF_FFFF` | 256 MiB | LiteDRAM DDR3 | Cached; partition plan in section 2 |
| `0x8000_0000` | `0x83FF_FFFF` | 64 MiB | `M_AXI_DP` AXI4-Lite peripherals | I/O, uncached; section 3 |
| `0xF000_0000` | `0xF000_FFFF` | 64 KiB | LiteX internal CSRs | Section 6 |
| `0xF00F_0000` | `0xF00F_00FF` | 256 B | VexRiscv debug | External JTAG bridge |

CPU: VexRiscv_Debug, RV32IM, 100 MHz, 8 KiB L2. Interrupts: timer0 = 0,
uart = 1, ext_irq = 2 (`csr.csv`).

## 2. 256 MiB DDR3 partition plan (specified)

The dynamic_mcu SDK linker script keeps firmware, BSS and stack inside the
first 16 MiB (`_stack_top = 0x4100_0000`) and leaves `0x4100_0000` upward for
DMA buffers.

| Start | End | Size | Use |
| --- | --- | --- | --- |
| `0x4000_0000` | `0x40FF_FFFF` | 16 MiB | Firmware text/rodata/data/BSS, stack, heap (auto-loaded from SPI flash) |
| `0x4100_0000` | `0x417F_FFFF` | 8 MiB | CS42448 TDM DMA rings: 6-in capture and 8-out playback, double/multi buffered |
| `0x4180_0000` | `0x41BF_FFFF` | 4 MiB | MEMS I2S mic DMA ring |
| `0x41C0_0000` | `0x427F_FFFF` | 12 MiB | ILI9341 framebuffers (320x240 RGB565 = 153,600 B each, double buffered) and UI assets loaded from flash |
| `0x4280_0000` | `0x42FF_FFFF` | 8 MiB | SDIO DMA staging buffer |
| `0x4300_0000` | `0x437F_FFFF` | 8 MiB | DSP microcode, sequencer graph and control-plane memory |
| `0x4380_0000` | `0x438F_FFFF` | 1 MiB | Touch event ring (optional, `blackrock_ui_dma_0`) |
| `0x4390_0000` | `0x43FF_FFFF` | 7 MiB | Reserved |
| `0x4400_0000` | `0x4FFF_FFFF` | 192 MiB | DSP delay / reverb / track pool |

Sizes are a planning baseline; ring depths are set by firmware.

## 3. M_AXI_DP peripheral map

Each slave gets a 64 KiB window, matching the Stage 1 block design.

| Base | Block | Function | Status |
| --- | --- | --- | --- |
| `0x8000_0000` | `axi_dma_0` | AMD AXI DMA, DDR3 to/from audio streams | In Stage 1 BD |
| `0x8001_0000` | `blackrock_sysctrl_0` | System control, status, codec/display pins, hardware backlight PWM, touch IRQ | Specified; Stage 1 BD currently has `axi_gpio_0` here |
| `0x8002_0000` | `dynamic_sdio_0` | `greg676:user:dynamic_sdio:1.0` 4-bit SDIO + DMA | In Stage 1 BD, verified CSRs |
| `0x8003_0000` | `axi_iic_0` | CS42448 I2C master, 7-bit address `0x4A` default | In Stage 1 BD |
| `0x8004_0000` | `axi_spi_display_0` | ILI9341 display SPI, command/init path | In Stage 1 BD |
| `0x8005_0000` | `axi_spi_touch_0` | XPT2046 touch SPI, manual/diagnostic path | In Stage 1 BD |
| `0x8006_0000` | `axi_spi_flash_0` | External SPI flash (firmware/asset store) | In Stage 1 BD |
| `0x8007_0000` | `blackrock_tdm_0` | CS42448 6-in / 8-out 48 kHz TDM controller | Specified |
| `0x8008_0000` | `blackrock_i2s_mic_0` | MEMS I2S mic RX controller | Specified |
| `0x8009_0000` | `blackrock_dsp_0` | Migen two-layer DSP sequencer control plane | Reserved, Stage 2 |
| `0x800A_0000` | `blackrock_ui_dma_0` | Display SPI TX DMA + touch auto-scan controller | Specified (added 2026-12-27) |
| `0x800B_0000` | — | Next free window | |

### 3.1 Current Stage 1 `axi_gpio_0` at `0x8001_0000` (verified, to be replaced)

| Offset | Register | Bits |
| --- | --- | --- |
| `+0x00` | GPIO_DATA (channel 1, outputs) | [0] codec_rst_n, [1] codec_a0, [2] codec_a1, [3] disp_rst_n, [4] disp_dc, [5] disp_pwm (static level today), [7:6] spare |
| `+0x04` | GPIO_TRI | Direction |
| `+0x08` | GPIO2_DATA (channel 2, inputs) | [0] touch PENIRQ (active low, synchronized), [1] spare |

`blackrock_sysctrl_0` replaces this block at the same base and adds the
hardware PWM backlight generator and the debounced touch interrupt.

## 4. ext_irq[7:0] interrupt assignment

`ext_irq[7:0]` is the dynamic_mcu external interrupt aggregator: active-high,
level-sensitive, combined onto VexRiscv interrupt 2. LiteX event CSRs:
`ext_irq_ev_status` `0xF000_2000` (RO), `ext_irq_ev_pending` `0xF000_2004`
(RW, write 1 to clear pending), `ext_irq_ev_enable` `0xF000_2008` (RW).
Bit i of each CSR is `ext_irq[i]`.

| Bit | Stage 1 BD today (verified) | Target BlackRock map (specified) |
| --- | --- | --- |
| 0 | `axi_dma_0` MM2S | `axi_dma_0` MM2S |
| 1 | `axi_dma_0` S2MM | `axi_dma_0` S2MM |
| 2 | `dynamic_sdio_0` | `dynamic_sdio_0` |
| 3 | `axi_iic_codec` | `axi_iic_0` |
| 4 | display SPI | `axi_spi_display_0` OR `blackrock_ui_dma_0` display DONE/ERR |
| 5 | touch SPI | `blackrock_sysctrl_0` touch IRQ OR `blackrock_ui_dma_0` touch EVENT_IRQ |
| 6 | flash SPI | `axi_spi_flash_0` |
| 7 | `axi_gpio_0` | `blackrock_tdm_0` OR `blackrock_i2s_mic_0` OR `blackrock_dsp_0` |

Sources sharing a bit are OR-combined; firmware reads each block's own IRQ
status to find the source. Disabled blocks are tied to 0 in the BD.

## 5. BlackRock custom register specifications (specified)

### 5.1 blackrock_sysctrl_0 — `0x8001_0000`

| Offset | Register | Access | Reset | Description |
| --- | --- | --- | --- | --- |
| `+0x00` | `BOARD_ID` | RO | `0x4252_0401` | Identification |
| `+0x04` | `SYS_STATUS` | RO | — | Live system status |
| `+0x08` | `LED_CTRL` | RW | `0x0000_0001` | LED ID 4 pattern control |
| `+0x0C` | `CODEC_CTRL` | RW | `0x0000_0000` | CS42448 RSTC, A0, A1, MCLK enable |
| `+0x10` | `DISP_CTRL` | RW | `0x0000_0000` | Display reset, DC, backlight enable |
| `+0x14` | `DISP_PWM_PERIOD` | RW | `0x0000_0FA0` | Backlight PWM period in 100 MHz cycles (4000 = 25 kHz) |
| `+0x18` | `DISP_PWM_DUTY` | RW | `0x0000_0000` | Backlight PWM high time in 100 MHz cycles |
| `+0x1C` | `TOUCH_IRQ_CTRL` | RW | `0x0000_1002` | Touch interrupt enable, edge, debounce |
| `+0x20` | `TOUCH_IRQ_STATUS` | RO / W1C | `0x0000_0002` | Latched touch event and raw PENIRQ |
| `+0x24` | `IRQ_STATUS` | RO | `0x0000_0000` | sysctrl interrupt summary |

**BOARD_ID (+0x00, RO)**

| Bits | Field | Value |
| --- | --- | --- |
| [31:16] | `MAGIC` | `0x4252` ("BR") |
| [15:8] | `LED_ID` | `0x04` (Black Box Bot, 4 quick blinks + 0.5 s off) |
| [7:0] | `REV` | `0x01` register-map revision |

**SYS_STATUS (+0x04, RO)**

| Bits | Field | Description |
| --- | --- | --- |
| [0] | `RST_RELEASED` | Board reset released |
| [1] | `DDR3_READY` | LiteDRAM initialization complete, if exported by dynamic_mcu; otherwise reads 0 |
| [2] | `BOOT_DONE` | Set by firmware after auto-load completes (via `LED_CTRL`/`SYS_CTRL` scratch, bit stored in sysctrl) |
| [3] | `PENIRQ_RAW` | Raw synchronized PENIRQ pin level (active low) |
| [7:4] | `STAGE_ID` | Stage ID shown on `led[7:4]` |
| [9:8] | `BOARD` | 0 = Pt V2, 1 = Au V2 |
| [31:10] | — | Reserved, read 0 |

**LED_CTRL (+0x08, RW, reset `0x0000_0001`)**

| Bits | Field | Description |
| --- | --- | --- |
| [0] | `LED_ID_EN` | 1 (default): `led[0]` runs the hardware LED ID 4 pattern |
| [1] | `SW_LED0` | `led[0]` value when `LED_ID_EN` = 0 |
| [2] | `SW_LED_EN` | 1: `led[3:1]` driven from `SW_LED[3:1]` |
| [7:5] | `SW_LED[3:1]` | Software LED values |
| [31:8] | — | Reserved |

`led[7:4]` always show the Stage ID.

**CODEC_CTRL (+0x0C, RW, reset 0)**

| Bits | Field | Description |
| --- | --- | --- |
| [0] | `RSTC` | Level driven on codec RSTC. 0 = held in reset (default), 1 = released |
| [1] | `A0` | I2C address strap A0 |
| [2] | `A1` | I2C address strap A1 |
| [3] | `MCLK_EN` | 1 = drive 12.288 MHz MCLK; 0 = MCLK held low |
| [31:4] | — | Reserved |

Release order: set A0/A1, enable MCLK, then release RSTC, then configure over I2C.

**DISP_CTRL (+0x10, RW, reset 0)**

| Bits | Field | Description |
| --- | --- | --- |
| [0] | `DISP_RST_N` | Level driven on display reset. 0 = held in reset (default) |
| [1] | `DISP_DC` | Command/data level for the command path (`axi_spi_display_0`). The UI DMA drives DC itself during pixel blits |
| [2] | `BL_EN` | 1 = backlight PWM output enabled; 0 = backlight pin low |
| [3] | `DC_OWNER` | RO status: 1 while `blackrock_ui_dma_0` owns DC/CS |
| [31:4] | — | Reserved |

**DISP_PWM_PERIOD (+0x14, RW, reset 4000)** and **DISP_PWM_DUTY (+0x18, RW, reset 0)**

The backlight pin is high while the PWM counter is below DUTY and the counter
wraps at PERIOD. Frequency = 100 MHz / PERIOD. The 25 kHz default is above the
audible range and avoids visible flicker. DUTY is clamped to PERIOD in
hardware; DUTY = PERIOD gives full brightness. Brightness (%) = 100 x DUTY / PERIOD.

**TOUCH_IRQ_CTRL (+0x1C, RW, reset `0x0000_1002`)**

| Bits | Field | Description |
| --- | --- | --- |
| [0] | `IRQ_EN` | 1 = latched touch event contributes to the sysctrl interrupt |
| [1] | `FALLING_EDGE` | 1 (default) = latch on debounced PENIRQ falling edge (pen down); 0 = latch while PENIRQ is low |
| [2] | `AUTOSCAN_EN` | 1 = a debounced pen-down also starts the `blackrock_ui_dma_0` touch auto-scan |
| [15:8] | `DEBOUNCE` | Debounce time in units of 1 us (100 cycles). Default 16 us |

**TOUCH_IRQ_STATUS (+0x20)**

| Bits | Field | Access | Description |
| --- | --- | --- | --- |
| [0] | `LATCHED` | W1C | Set by a qualified pen event; write 1 to clear |
| [1] | `PENIRQ_RAW` | RO | Synchronized PENIRQ pin, active low (0 = pen down) |
| [2] | `PEN_DOWN` | RO | Debounced pen-down state, active high |
| [31:3] | — | RO | Reserved |

**IRQ_STATUS (+0x24, RO)**: [0] touch latched and enabled.

### 5.2 blackrock_tdm_0 — `0x8007_0000`

| Offset | Register | Access | Reset | Description |
| --- | --- | --- | --- | --- |
| `+0x00` | `TDM_CTRL` | RW | `0x0000_0000` | Enable, loopback, test tone, soft reset |
| `+0x04` | `TDM_STATUS` | RO / W1C | — | Lock, errors, FIFO levels |
| `+0x08` | `TDM_SLOT_MASK` | RW | `0x0000_FF3F` | Active slots, 6 in / 8 out |
| `+0x0C` | `TDM_FRAME_CNT` | RO | `0x0000_0000` | 48 kHz frame counter |
| `+0x10` | `TDM_IRQ_EN` | RW | `0x0000_0000` | Interrupt enables |
| `+0x14` | `TDM_IRQ_STAT` | RO / W1C | `0x0000_0000` | Interrupt status |

**TDM_CTRL (+0x00)**

| Bits | Field | Description |
| --- | --- | --- |
| [0] | `TX_EN` | Enable playback slots to DOUT |
| [1] | `RX_EN` | Enable capture slots from DIN |
| [2] | `LOOPBACK_EN` | Route captured input slots to output slots inside the FPGA |
| [3] | `TONE_1KHZ_EN` | Replace playback data with an internal 1 kHz sine test tone |
| [4] | `SOFT_RST` | Reset TDM state machines and FIFOs; self-clearing |

**TDM_STATUS (+0x04)**

| Bits | Field | Access | Description |
| --- | --- | --- | --- |
| [0] | `AUDIO_PLL_LOCK` | RO | 12.288 MHz audio clock locked |
| [1] | `TX_UNDERRUN` | W1C | Playback FIFO ran dry |
| [2] | `RX_OVERRUN` | W1C | Capture FIFO overflowed |
| [3] | `FRAME_SYNC_OK` | RO | LRCLK framing aligned |
| [15:8] | `TX_FIFO_LEVEL` | RO | Playback FIFO level |
| [23:16] | `RX_FIFO_LEVEL` | RO | Capture FIFO level |

**TDM_SLOT_MASK (+0x08)**: [5:0] RX slot enables (6 inputs), [15:8] TX slot
enables (8 outputs). Reset enables all slots.

**TDM_IRQ_EN / TDM_IRQ_STAT**: [0] TX underrun, [1] RX overrun, [2] frame
(period) tick, [3] frame sync lost. STAT bits are W1C.

### 5.3 blackrock_i2s_mic_0 — `0x8008_0000`

| Offset | Register | Access | Reset | Description |
| --- | --- | --- | --- | --- |
| `+0x00` | `MIC_CTRL` | RW | `0x0000_0000` | RX enable, stereo, channel select, soft reset |
| `+0x04` | `MIC_STATUS` | RO / W1C | — | Overrun, clip, FIFO level |
| `+0x08` | `MIC_PEAK_L` | RO | `0x0000_0000` | Left peak meter |
| `+0x0C` | `MIC_PEAK_R` | RO | `0x0000_0000` | Right peak meter |
| `+0x10` | `MIC_SAMPLE_CNT` | RO | `0x0000_0000` | Samples captured |

**MIC_CTRL (+0x00)**: [0] `RX_EN`, [1] `STEREO_EN` (capture both LRCLK
phases), [2] `LR_SEL` (which phase is the mono channel when stereo is off),
[3] `SOFT_RST` (self-clearing).

**MIC_STATUS (+0x04)**: [0] `RX_OVERRUN` W1C, [1] `CLIP_FLAG` W1C (sample
reached full scale), [15:8] `FIFO_LEVEL` RO.

**MIC_PEAK_L / MIC_PEAK_R**: [23:0] peak absolute sample value since last read;
reading clears the peak.

### 5.4 blackrock_ui_dma_0 — `0x800A_0000` (display SPI TX DMA + touch auto-scan)

Removes CPU polling from the display and touch paths. The DMA master reads the
DDR3 framebuffer through `S_AXI_DDR`. `axi_spi_display_0` and
`axi_spi_touch_0` stay in the design for initialization commands, display ID
reads and diagnostics; a hardware mux gives the UI DMA ownership of the display
SPI pins, DC and CS only while a blit is running, and of the touch SPI pins
only while an auto-scan is running.

| Offset | Register | Access | Reset | Description |
| --- | --- | --- | --- | --- |
| `+0x00` | `UI_ID` | RO | `0x5549_0100` | "UI", revision 1.0 |
| `+0x04` | `DISP_DMA_CTRL` | RW | `0x0000_0000` | Start, IRQ enable, byte order, abort |
| `+0x08` | `DISP_DMA_STATUS` | RO / W1C | `0x0000_0000` | BUSY, DONE_IRQ, ERR |
| `+0x0C` | `DISP_SRC_ADDR` | RW | `0x41C0_0000` | DDR3 source address of the rectangle/scanlines |
| `+0x10` | `DISP_XFER_LEN` | RW | `0x0000_0000` | Bytes to stream (RGB565: 2 bytes per pixel) |
| `+0x14` | `DISP_LINE_CFG` | RW | `0x0000_0000` | [15:0] line stride in bytes, [31:16] bytes per line; stride 0 = contiguous |
| `+0x18` | `DISP_WIN` | RW | `0x0000_0000` | Optional: [15:0] width-1, [31:16] height-1 of the dirty rectangle, for information |
| `+0x1C` | `DISP_SPI_CLKDIV` | RW | `0x0000_0002` | SPI clock divider from 100 MHz |
| `+0x20` | `TOUCH_SCAN_CTRL` | RW | `0x0000_0411` | Auto-scan enable, averaging, IRQ enable |
| `+0x24` | `TOUCH_STATUS` | RO / W1C | `0x0000_0000` | DATA_VALID, PEN_DOWN, EVENT_IRQ, BUSY |
| `+0x28` | `TOUCH_XY` | RO | `0x0000_0000` | [11:0] X, [27:16] Y, 12-bit filtered |
| `+0x2C` | `TOUCH_Z` | RO | `0x0000_0000` | [11:0] Z1, [27:16] Z2 |
| `+0x30` | `TOUCH_RING_ADDR` | RW | `0x4380_0000` | DDR3 touch event ring base |
| `+0x34` | `TOUCH_RING_CTRL` | RW | `0x0000_0000` | [0] ring enable, [15:8] ring size in 16-byte entries (log2) |
| `+0x38` | `TOUCH_RING_WPTR` | RO | `0x0000_0000` | Next ring entry index written by hardware |
| `+0x3C` | `TOUCH_SPI_CLKDIV` | RW | `0x0000_0032` | Touch SPI divider (XPT2046 max about 2 MHz) |
| `+0x40` | `UI_IRQ_STAT` | RO / W1C | `0x0000_0000` | [0] display done, [1] display error, [2] touch event |

**DISP_DMA_CTRL (+0x04)**: [0] `START` (WO, self-clearing), [1] `IRQ_EN`,
[2] `SWAP_BYTES` (RGB565 byte order on the wire), [3] `ABORT` (WO),
[4] `AUTO_DC` (1 = drive DC high for pixel data during the blit).

**DISP_DMA_STATUS (+0x08)**: [0] `BUSY` RO, [1] `DONE_IRQ` W1C,
[2] `ERR` W1C (AXI read error or abort), [31:8] bytes remaining RO.

Typical blit: set the ILI9341 address window with `axi_spi_display_0`
(commands), write `DISP_SRC_ADDR` and `DISP_XFER_LEN`, set `START`; the
DMA streams pixels and raises DONE_IRQ.

**TOUCH_SCAN_CTRL (+0x20, reset `0x0000_0411`)**: [0] `AUTO_EN` (default 1:
debounced PENIRQ falling edge starts a scan), [1] `IRQ_EN` (default 1),
[2] `RING_EN`, [3] `MANUAL_START` WO (scan now), [7:4] `AVG_N` samples
averaged per axis (default 4), [15:8] `SCAN_PERIOD` repeat interval while the
pen stays down, in units of 100 us (default 0 = one scan per pen-down).

Hardware sequence per scan: X, Y, Z1, Z2 conversions on the XPT2046, discard
outliers, average, apply the calibration matrix from the flash preset area in
firmware if desired, then set DATA_VALID and EVENT_IRQ.

**TOUCH_STATUS (+0x24)**: [0] `DATA_VALID` RO (cleared by reading
`TOUCH_XY`), [1] `PEN_DOWN` RO (debounced), [2] `EVENT_IRQ` W1C,
[3] `BUSY` RO (scan in progress), [4] `RING_OVF` W1C.

### 5.5 blackrock_dsp_0 — `0x8009_0000` (reserved, Stage 2)

Window reserved for the Migen two-layer DSP sequencer control plane. Register
layout follows once the DSP ISA tables (`dsp/isa/`) are authored.

## 6. dynamic_mcu LiteX CSRs — `0xF000_0000` (verified)

| Base | Block |
| --- | --- |
| `0xF000_0000` | `axis_dma` (AXI-Stream to/from DDR3 DMA) |
| `0xF000_0800` | `ctrl` |
| `0xF000_1000` | `ddrphy` |
| `0xF000_1800` | `dma` (LiteDRAM copy DMA + cycle counter) |
| `0xF000_2000` | `ext_irq` |
| `0xF000_2800` | `identifier_mem` |
| `0xF000_3000` | `leds` |
| `0xF000_3800` | `sdram` (DFII) |
| `0xF000_4000` | `timer0` (interrupt 0) |
| `0xF000_4800` | `uart` (interrupt 1) |

| Address | Register | Access |
| --- | --- | --- |
| `0xF000_0000` | `axis_dma_writer_base` | rw |
| `0xF000_0004` | `axis_dma_writer_length` | rw |
| `0xF000_0008` | `axis_dma_writer_enable` | rw |
| `0xF000_000C` | `axis_dma_writer_done` | ro |
| `0xF000_0010` | `axis_dma_writer_loop` | rw |
| `0xF000_0014` | `axis_dma_writer_offset` | ro |
| `0xF000_0018` | `axis_dma_reader_base` | rw |
| `0xF000_001C` | `axis_dma_reader_length` | rw |
| `0xF000_0020` | `axis_dma_reader_enable` | rw |
| `0xF000_0024` | `axis_dma_reader_done` | ro |
| `0xF000_0028` | `axis_dma_reader_loop` | rw |
| `0xF000_002C` | `axis_dma_reader_offset` | ro |
| `0xF000_0800` | `ctrl_reset` | rw |
| `0xF000_0804` | `ctrl_scratch` | rw |
| `0xF000_0808` | `ctrl_bus_errors` | ro |
| `0xF000_1000` | `ddrphy_rst` | rw |
| `0xF000_1004` | `ddrphy_dly_sel` | rw |
| `0xF000_1008` | `ddrphy_half_sys8x_taps` | rw |
| `0xF000_100C` | `ddrphy_wlevel_en` | rw |
| `0xF000_1010` | `ddrphy_wlevel_strobe` | rw |
| `0xF000_1014` | `ddrphy_rdly_dq_rst` | rw |
| `0xF000_1018` | `ddrphy_rdly_dq_inc` | rw |
| `0xF000_101C` | `ddrphy_rdly_dq_bitslip_rst` | rw |
| `0xF000_1020` | `ddrphy_rdly_dq_bitslip` | rw |
| `0xF000_1024` | `ddrphy_wdly_dq_bitslip_rst` | rw |
| `0xF000_1028` | `ddrphy_wdly_dq_bitslip` | rw |
| `0xF000_102C` | `ddrphy_rdphase` | rw |
| `0xF000_1030` | `ddrphy_wrphase` | rw |
| `0xF000_1800` | `dma_engine_reader_base` | rw |
| `0xF000_1804` | `dma_engine_reader_length` | rw |
| `0xF000_1808` | `dma_engine_reader_enable` | rw |
| `0xF000_180C` | `dma_engine_reader_done` | ro |
| `0xF000_1810` | `dma_engine_reader_loop` | rw |
| `0xF000_1814` | `dma_engine_reader_offset` | ro |
| `0xF000_1818` | `dma_engine_writer_base` | rw |
| `0xF000_181C` | `dma_engine_writer_length` | rw |
| `0xF000_1820` | `dma_engine_writer_enable` | rw |
| `0xF000_1824` | `dma_engine_writer_done` | ro |
| `0xF000_1828` | `dma_engine_writer_loop` | rw |
| `0xF000_182C` | `dma_engine_writer_offset` | ro |
| `0xF000_1830` | `dma_cycles` | ro |
| `0xF000_2000` | `ext_irq_ev_status` | ro |
| `0xF000_2004` | `ext_irq_ev_pending` | rw |
| `0xF000_2008` | `ext_irq_ev_enable` | rw |
| `0xF000_3000` | `leds_out` | rw |
| `0xF000_3800` | `sdram_dfii_control` | rw |
| `0xF000_3804` .. `0xF000_3818` | `sdram_dfii_pi0_command`, `_command_issue`, `_address`, `_baddress`, `_wrdata`, `_rddata` | rw (rddata ro) |
| `0xF000_381C` .. `0xF000_3830` | `sdram_dfii_pi1_*` (same order) | rw (rddata ro) |
| `0xF000_3834` .. `0xF000_3848` | `sdram_dfii_pi2_*` (same order) | rw (rddata ro) |
| `0xF000_384C` .. `0xF000_3860` | `sdram_dfii_pi3_*` (same order) | rw (rddata ro) |
| `0xF000_4000` | `timer0_load` | rw |
| `0xF000_4004` | `timer0_reload` | rw |
| `0xF000_4008` | `timer0_en` | rw |
| `0xF000_400C` | `timer0_update_value` | rw |
| `0xF000_4010` | `timer0_value` | ro |
| `0xF000_4014` | `timer0_ev_status` | ro |
| `0xF000_4018` | `timer0_ev_pending` | rw |
| `0xF000_401C` | `timer0_ev_enable` | rw |
| `0xF000_4800` | `uart_rxtx` | rw |
| `0xF000_4804` | `uart_txfull` | ro |
| `0xF000_4808` | `uart_rxempty` | ro |
| `0xF000_480C` | `uart_ev_status` | ro |
| `0xF000_4810` | `uart_ev_pending` | rw |
| `0xF000_4814` | `uart_ev_enable` | rw |
| `0xF000_4818` | `uart_txempty` | ro |
| `0xF000_481C` | `uart_rxfull` | ro |

## 7. dynamic_sdio CSRs — `0x8002_0000` (verified)

Offsets are relative to `0x8002_0000`.

| Offset | Register | Words | Access |
| --- | --- | --- | --- |
| `+0x0000` | `identifier_mem` ("dynamic-sdio litesdcard 1.0") | mem | ro |
| `+0x0800` | `sdcard_phy_card_detect` | 1 | ro |
| `+0x0804` | `sdcard_phy_clocker_divider` | 1 | rw |
| `+0x0808` | `sdcard_phy_init_initialize` | 1 | rw |
| `+0x080C` | `sdcard_phy_cmdr_timeout` | 1 | rw |
| `+0x0810` | `sdcard_phy_dataw_status` | 1 | ro |
| `+0x0814` | `sdcard_phy_datar_timeout` | 1 | rw |
| `+0x0818` | `sdcard_phy_settings` | 1 | rw |
| `+0x081C` | `sdcard_core_cmd_argument` | 1 | rw |
| `+0x0820` | `sdcard_core_cmd_command` | 1 | rw |
| `+0x0824` | `sdcard_core_cmd_send` | 1 | rw |
| `+0x0828` | `sdcard_core_cmd_response` | 4 | ro |
| `+0x0838` | `sdcard_core_cmd_event` | 1 | ro |
| `+0x083C` | `sdcard_core_data_event` | 1 | ro |
| `+0x0840` | `sdcard_core_block_length` | 1 | rw |
| `+0x0844` | `sdcard_core_block_count` | 1 | rw |
| `+0x0848` | `sdcard_block2mem_dma_base` (HI `+0x0848`, LO `+0x084C`) | 2 | rw |
| `+0x0850` | `sdcard_block2mem_dma_length` | 1 | rw |
| `+0x0854` | `sdcard_block2mem_dma_enable` | 1 | rw |
| `+0x0858` | `sdcard_block2mem_dma_done` | 1 | ro |
| `+0x085C` | `sdcard_block2mem_dma_loop` | 1 | rw |
| `+0x0860` | `sdcard_block2mem_dma_offset` | 1 | ro |
| `+0x0864` | `sdcard_mem2block_dma_base` (HI `+0x0864`, LO `+0x0868`) | 2 | rw |
| `+0x086C` | `sdcard_mem2block_dma_length` | 1 | rw |
| `+0x0870` | `sdcard_mem2block_dma_enable` | 1 | rw |
| `+0x0874` | `sdcard_mem2block_dma_done` | 1 | ro |
| `+0x0878` | `sdcard_mem2block_dma_loop` | 1 | rw |
| `+0x087C` | `sdcard_mem2block_dma_offset` | 1 | ro |
| `+0x0880` | `sdcard_ev_status` | 1 | ro |
| `+0x0884` | `sdcard_ev_pending` | 1 | rw |
| `+0x0888` | `sdcard_ev_enable` | 1 | rw |

Event bits (`sdcard_ev_*`, order of declaration in
`dynamic-sdio/cores/dynamic_sdio_core.py`): [0] card_detect, [1] block2mem_dma,
[2] mem2block_dma, [3] data_done, [4] cmd_done. The `irq` output is
level-high and drives `ext_irq[2]`.

## 8. External SPI flash: BlackRock firmware and asset code store (specified)

The dedicated external SPI flash on Br B39..B42 (Pt V2 `W4`/`AA4`/`V4`/`Y4`,
Au V2 `P11`/`P13`/`P10`/`N13`), a W25Q64 (8 MiB) or W25Q128 (16 MiB), is
BlackRock's own code store. It is separate from the onboard FPGA configuration
flash, which only holds the bitstream. It supports standalone auto-load and run
on power-up with no host PC.

### 8.1 Boot flow

1. The FPGA configures from its onboard configuration flash.
2. The VexRiscv starts at `0x0000_0000` in the boot ROM.
3. The ROM auto-loader initializes DDR3, then reads the flash table of contents
   at flash offset `0x000000` through `axi_spi_flash_0` (JEDEC ID first to
   detect W25Q64 vs W25Q128).
4. It reads the Slot A boot header, checks magic and header CRC, copies the
   payload into DDR3 at the load address (`0x4000_0000`), and verifies the
   payload CRC32.
5. If Slot A fails, it repeats with Slot B (recovery). If both fail, it stays
   in the ROM console on the FTDI UART and reports the error.
6. It optionally copies UI fonts/icons and DSP microcode presets into their
   DDR3 regions, then jumps to the entry point. Firmware then loads calibration
   and user presets.

The auto-loader is planned ROM firmware; the current dynamic_mcu ROM is the
LiteX BIOS and does not yet implement it.

### 8.2 Boot header (64 bytes, at the start of each firmware slot)

| Offset | Field | Description |
| --- | --- | --- |
| `+0x00` | `magic` | `0x4258_4657` ("BXFW") |
| `+0x04` | `hdr_version` | Header format version |
| `+0x08` | `fw_version` | Firmware version |
| `+0x0C` | `payload_len` | Payload length in bytes |
| `+0x10` | `load_addr` | DDR3 load address, `0x4000_0000` |
| `+0x14` | `entry_point` | DDR3 entry address |
| `+0x18` | `payload_crc32` | CRC32 of the payload |
| `+0x1C` | `flags` | Slot valid, image type |
| `+0x20`..`+0x38` | reserved | |
| `+0x3C` | `hdr_crc32` | CRC32 of header bytes `+0x00`..`+0x3B` |

### 8.3 Flash partition table

Sized to fit a W25Q64; the upper 8 MiB exists only on a W25Q128.

| Flash offset | Size | Partition |
| --- | --- | --- |
| `0x000000` | 64 KiB | Table of contents, boot slot selection, boot counters |
| `0x010000` | 2 MiB | Slot A: primary firmware |
| `0x210000` | 2 MiB | Slot B: fallback / recovery firmware |
| `0x410000` | 512 KiB | Calibration and user presets (XPT2046 calibration matrix, codec defaults, mixer presets) |
| `0x490000` | 1.5 MiB | UI fonts, icons and UI assets |
| `0x610000` | 1.5 MiB | DSP microcode presets |
| `0x790000` | 448 KiB | Reserved |
| `0x800000` | 8 MiB | W25Q128 only: expansion (samples, projects, logs) |

## 9. Open items

- `blackrock_sysctrl_0`, `blackrock_tdm_0`, `blackrock_i2s_mic_0` and
  `blackrock_ui_dma_0` are specified, not yet implemented or built.
- Au V2 display DC/RST sit on 1.35 V bank 15 pins; see PIN-MAP-AU-V2.md.
- Boot ROM auto-loader and flash partition contents are a proposal for review.
