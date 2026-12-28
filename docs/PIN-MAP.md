# BlackRock Pin Map (Alchitry Pt V2, xc7a100tfgg484-2)

Organized by functional subsystem (revised 2026-12-27). Each table lists the Br
carrier header pin, the signal, its direction as seen from the FPGA, the Pt V2
ball and the Au V2 ball on the same carrier, plus notes. The Au V2 bench board
is covered in the same layout in [PIN-MAP-AU-V2.md](PIN-MAP-AU-V2.md).
Register and address map: [MEMORY-MAP.md](MEMORY-MAP.md).

Source: Gregory's handwritten Bank A and Bank B pinout cards for the BlackRock
wide carrier board (2026-12-26). Every peripheral has its own dedicated bus, so
no SDIO/SPI pins are shared. The carrier plugs into the bottom-side connectors
of the Pt V2. Card pins were checked against the Alchitry Labs V2 bottom-side
pin table (`PtV2BottomPin`) and the DDR3 list in the dynamic-mcu Stage 3 XDC.

Constraints: [hardware/blackrock_ptv2.xdc](../hardware/blackrock_ptv2.xdc).
All user I/O is LVCMOS33 on the Pt V2.

Direction key: In / Out are FPGA inputs / outputs; I/O is bidirectional;
OD = open drain.

## 1. System / Onboard

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| onboard | `clk` 100 MHz | In | `W19` | `N14` | Onboard oscillator |
| onboard | `rst_n` | In | `N15` | `P6` | Active low |
| onboard | FTDI console TX (FPGA to host) | Out | `AA21` | `P16` | USB serial console |
| onboard | FTDI console RX (host to FPGA) | In | `AA20` | `P15` | USB serial console |
| onboard | `led[0]` | Out | `P19` | `K13` | LED ID 4: 4 quick blinks (80 ms on / 80 ms off), then 0.5 s off |
| onboard | `led[1]` | Out | `P20` | `K12` | Lit while board reset is released |
| onboard | `led[2]` | Out | `T21` | `L14` | Spare |
| onboard | `led[3]` | Out | `R19` | `L13` | Spare |
| onboard | `led[4]` | Out | `V22` | `M15` | Stage ID bit 0 (LSB) |
| onboard | `led[5]` | Out | `U21` | `M14` | Stage ID bit 1 |
| onboard | `led[6]` | Out | `T20` | `M12` | Stage ID bit 2 |
| onboard | `led[7]` | Out | `W20` | `P14` | Stage ID bit 3 |
| onboard | DDR3 256 MiB, 16-bit | I/O | bank 15 | bank 15 | MT41K128M16; ball list below |

The LEDs are driven by the top-level wrapper, not by the MCU. The LiteX
`leds_out` CSR at `0xF0003000` exists inside dynamic_mcu but is not wired to
the pins in the Stage 1 top level.

## 2. JTAG

Established dynamic-mcu roles, confirmed by Gregory on 2026-12-26:
TCK=`AB1`, TMS=`AA3`, TDI=`AA1`, TDO=`Y3`.

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| A3 | TCK | In | `AB1` | `N6` | |
| A4 | TMS | In | `AA3` | `P9` | Pull-up |
| A5 | TDI | In | `AA1` | `M6` | Pull-up |
| A6 | TDO | Out | `Y3` | `N9` | |

Card A labels these four balls in native order (TCK=`Y3`, TDI=`AA3`,
TDO=`AA1`, TMS=`AB1`). That labelling is superseded by the dynamic-mcu roles.

## 3. Debug / Extras (optional)

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| A9 | Probe UART TX (FPGA to CMSIS-DAP RX) | Out | `D16` | `J1` | Optional debug console |
| A11 | Probe UART RX (CMSIS-DAP TX to FPGA) | In | `E16` | `K1` | Pull-up |
| A12 | `jtag_ext_rstn` | In | `A15` | `L3` | Pull-up, reserved |

Gregory confirmed (2026-12-26) that the CMSIS-DAP probe UART stays on the
dynamic-mcu Stage 2/3 pins. It is mirrored with the FTDI console as in
dynamic-mcu Stage 3: MCU TX drives both TX pins, and the two RX pins are
AND-combined, so either console can type while the other idles high. On the
Au V2 bench the external JTAG/probe is not wired yet, so dynamic_mcu runs with
`ENABLE_JTAG=0`.

## 4. MEMS Microphone (I2S)

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| A48 | SCLK | Out | `E19` | `F4` | I2S bit clock from FPGA |
| A46 | LRCLK | Out | `D19` | `F3` | I2S word select from FPGA |
| A47 | DATA | In | `C18` | `F5` | Mic serial data |

Card A wrote `G18` for A47. Bank A pin 47 is `C18`; `G18` is DDR3 `DQ[9]`
(bank 15) and is not routed to any connector. Canonical mic DATA = `C18`.

## 5. CS42448 Codec

### 5.1 Codec I2C control

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| A66 | SCL | OD | `B20` | `B2` | Pull-up, `axi_iic_0` |
| A72 | SDA | OD | `C14` | `C7` | Pull-up, `axi_iic_0` |

7-bit I2C address `0x4A` with the default A0/A1 straps.

### 5.2 Codec TDM audio data

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| A70 | MCLK | Out | `C15` | `C6` | 12.288 MHz master clock (256 x 48 kHz) |
| A69 | SCLK | Out | `G22` | `C2` | TDM bit clock |
| A71 | LRCLK | Out | `G21` | `C3` | TDM frame sync, 48 kHz |
| A63 | DIN (ADC to FPGA) | In | `E18` | `D1` | 6 input channels |
| A65 | DOUT (FPGA to DAC) | Out | `F18` | `E2` | 8 output channels |

### 5.3 Codec control pins

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| A78 | A0 | Out | `E13` | `B7` | I2C address strap, `CODEC_CTRL.A0` |
| A76 | A1 | Out | `E14` | `A7` | I2C address strap, `CODEC_CTRL.A1` |
| A77 | RSTC | Out | `D14` | `B6` | Codec reset, active low, `CODEC_CTRL.RSTC` |

## 6. Touch (XPT2046)

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| B15 | CLK | Out | `AA6` | `R7` | Dedicated touch SPI |
| B16 | MISO (card "dout") | In | `AB5` | `T13` | |
| B17 | MOSI (card "din") | Out | `Y6` | `R6` | |
| B18 | CS | Out | `AA5` | `R13` | Active low |
| B47 | INTT (PENIRQ) | In | `R4` | `N11` | Active low, pull-up; debounced in `blackrock_sysctrl_0` / `blackrock_ui_dma_0` |

Card B `din`/`dout` are named from the peripheral side: `din` = MOSI
(FPGA to peripheral), `dout` = MISO (peripheral to FPGA).

## 7. SD Card (4-bit SDIO)

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| B27 | CLK | Out | `T6` | `R11` | |
| B29 | CMD (card "din") | I/O | `R6` | `R10` | Pull-up |
| B28 | DAT0 (card "dout") | I/O | `W7` | `R16` | Pull-up |
| B24 | DAT1 | I/O | `W9` | `T14` | Pull-up |
| B22 | DAT2 (card "dat4") | I/O | `Y9` | `T15` | Pull-up; breakout's fourth data label |
| B30 | DAT3 (card "CS") | I/O | `V7` | `R15` | Pull-up |

All six SDIO signals are one bus on `dynamic_sdio_0`. No card-detect pin is
listed, so `sd_cd` is tied to "present" inside the Stage 1 block design.

## 8. Display (ILI9341)

### 8.1 Display SPI

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| B33 | CLK | Out | `V5` | `K5` | Au V2: also Qwiic SDA |
| B34 | MISO (card "dout") | In | `V8` | `N16` | |
| B35 | MOSI (card "din") | Out | `U6` | `E6` | Au V2: also Qwiic SCL |
| B36 | CS | Out | `V9` | `M16` | Active low, pull-up |

### 8.2 Display control

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| B46 | DC | Out | `U5` | `D9` | 0 = command, 1 = data; `DISP_CTRL.DISP_DC` |
| B48 | RST D | Out | `T5` | `D10` | Active low; `DISP_CTRL.DISP_RST_N` |
| B45 | PWM (backlight) | Out | `T4` | `N12` | Hardware PWM, 25 kHz default (`DISP_PWM_PERIOD`/`DISP_PWM_DUTY`) |

**Au V2 warning:** B46 and B48 land on Au V2 `D9` and `D10`, which are in
bank 15 on the 1.35 V DDR3L rail (`D9` is the bank 15 VREF pin). On the Pt V2
they are 3.3 V. On the Au V2 they are constrained SSTL135, a 1.35 V high is
below the ILI9341 VIH (about 2.31 V), and a 3.3 V pull-up on the display would
overdrive the pin. Move DC and RST to spare 3.3 V pins (B21 = `R8`,
B23 = `P8`, A45 = `E5`) or add a level shifter before Au V2 display bring-up.

**Au V2 Qwiic:** leave the Au V2 Qwiic connector unplugged while display SPI
uses B33/B35.

## 9. External SPI Flash (firmware and asset store)

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| B39 | CLK | Out | `W4` | `P11` | |
| B40 | MISO (card "dout") | In | `AA4` | `P13` | |
| B41 | MOSI (card "din") | I/O | `V4` | `P10` | IOBUF in the top level |
| B42 | CS | Out | `Y4` | `N13` | Active low, pull-up |

This is BlackRock's own W25Q64/W25Q128 code store for standalone auto-load on
power-up. It is separate from the onboard FPGA configuration flash. See
[MEMORY-MAP.md](MEMORY-MAP.md), section "External SPI flash".

## DDR3 (256 MiB, MT41K128M16, 16-bit, Pt V2)

| Signal | Pt V2 pins |
| --- | --- |
| `a[13:0]` | `K14, M15, N18, K16, L14, K18, M13, L18, L13, M18, K13, L15, M16, L16` |
| `ba[2:0]` | `K19, N20, M20` |
| `ras_n` / `cas_n` / `we_n` | `L20` / `N22` / `L19` |
| `dm[1:0]` | `H22, G13` |
| `dq[15:0]` | `J22, M21, L21, J20, H20, G20, J21, H19, H13, G18, J15, H17, G15, G17, G16, H15` |
| `dqs_p[1:0]` / `dqs_n[1:0]` | `K21, J14` / `K22, H14` |
| `clk_p` / `clk_n` | `K17` / `J17` |
| `cke` / `odt` / `cs_n` / `reset_n` | `M22` / `M17` / `N19` / `J19` |

No carrier peripheral pin is a DDR3 pin once mic DATA is corrected to `C18`.

## Onboard FPGA configuration flash (bitstream only)

| Signal | Pt V2 pin |
| --- | --- |
| `cs_n` | `T19` |
| `mosi` | `P22` |
| `miso` | `R22` |
| `wp` | `P21` |
| `hold` | `R21` |
| `clk` | STARTUPE2 |

## FT601 USB 3.0 FIFO (Ft+ add-on)

Left out of the Stage 1 standalone build. Planned later on `M_AXI_DP` and
`S_AXI_DDR` for the DAW/host link.

## Verification summary

- 40 card pins checked. 39 match the Pt V2 bottom-side table; 1 mismatch
  (A47 mic DATA, card `G18`, actual `C18`).
- 102 XDC LOC constraints, all unique balls.
- JTAG roles: dynamic-mcu pinout.
- Older shared-SPI and overlapping-SDIO descriptions are superseded by the
  dedicated buses on the cards.
