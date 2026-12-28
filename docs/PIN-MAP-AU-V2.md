# BlackRock Pin Map - Alchitry Au V2 bench board (xc7a35tftg256-2)

Organized by functional subsystem (revised 2026-12-27). The Au V2
(20,800 LUTs) is the dedicated bench board seated on the same BlackRock wide Br
carrier, with its USB plugged into gj-007. Columns match
[PIN-MAP.md](PIN-MAP.md). Register and address map: [MEMORY-MAP.md](MEMORY-MAP.md).

Constraints: [hardware/blackrock_au_v2.xdc](../hardware/blackrock_au_v2.xdc).
Stage 1 build: [hardware/stage1_blackrock_au_v2/](../hardware/stage1_blackrock_au_v2/).
The Pt V2 files are unchanged.

## Connector mating

The Au V2 has its Bank A / Bank B connectors on the top side only and sits
under the Br, mating with the Br bottom connectors. On the Br Wide v4 schematic
the bottom connectors carry the same net names A3..A78 / B3..B78 as the top
connectors; only the DF40 pin numbers are mirrored. So each Br pin named on
Gregory's cards reaches the Au V2 ball that AuV2Pin lists under the same name,
with no odd/even swap.

## 1. System / Onboard

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| onboard | `clk` 100 MHz | In | `W19` | `N14` | Bank 14 |
| onboard | `rst_n` | In | `N15` | `P6` | Active low |
| onboard | FTDI console TX (FPGA to host) | Out | `AA21` | `P16` | FT2232HQ USB serial |
| onboard | FTDI console RX (host to FPGA) | In | `AA20` | `P15` | FT2232HQ USB serial |
| onboard | `led[0]` | Out | `P19` | `K13` | LED ID 4: 4 quick blinks, then 0.5 s off |
| onboard | `led[1]` | Out | `P20` | `K12` | Lit while board reset is released |
| onboard | `led[2]` | Out | `T21` | `L14` | Spare |
| onboard | `led[3]` | Out | `R19` | `L13` | Spare |
| onboard | `led[4]` | Out | `V22` | `M15` | Stage ID bit 0 (LSB) |
| onboard | `led[5]` | Out | `U21` | `M14` | Stage ID bit 1 |
| onboard | `led[6]` | Out | `T20` | `M12` | Stage ID bit 2 |
| onboard | `led[7]` | Out | `W20` | `P14` | Stage ID bit 3 |
| onboard | DDR3 256 MiB, 16-bit | I/O | bank 15 | bank 15 | MT41K128M16JT-125 DDR3L; ball list below |

## 2. JTAG

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| A3 | TCK | In | `AB1` | `N6` | dynamic-mcu role, bank 14 |
| A4 | TMS | In | `AA3` | `P9` | Pull-up |
| A5 | TDI | In | `AA1` | `M6` | Pull-up |
| A6 | TDO | Out | `Y3` | `N9` | |

These are ordinary user I/O on the Au V2. The dynamic_mcu external JTAG is a
soft bridge clocked by the 100 MHz system clock. The Au V2 dedicated TAP is
reached through its own USB (FT2232), which is how gj-007 configures it.

## 3. Debug / Extras (optional)

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| A9 | Probe UART TX (FPGA to probe) | Out | `D16` | `J1` | Bank 35 |
| A11 | Probe UART RX (probe to FPGA) | In | `E16` | `K1` | Pull-up, mirrored with FTDI console |
| A12 | `jtag_ext_rstn` | In | `A15` | `L3` | Pull-up, reserved |

No CMSIS-DAP probe is wired to the Au V2 bench yet.

## 4. MEMS Microphone (I2S)

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| A48 | SCLK | Out | `E19` | `F4` | |
| A46 | LRCLK | Out | `D19` | `F3` | |
| A47 | DATA | In | `C18` | `F5` | Card A wrote `G18`; corrected to Pt V2 `C18` |

## 5. CS42448 Codec

### 5.1 Codec I2C control

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| A66 | SCL | OD | `B20` | `B2` | Pull-up |
| A72 | SDA | OD | `C14` | `C7` | Pull-up |

### 5.2 Codec TDM audio data

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| A70 | MCLK | Out | `C15` | `C6` | 12.288 MHz |
| A69 | SCLK | Out | `G22` | `C2` | TDM bit clock |
| A71 | LRCLK | Out | `G21` | `C3` | TDM frame sync |
| A63 | DIN (ADC to FPGA) | In | `E18` | `D1` | 6 inputs |
| A65 | DOUT (FPGA to DAC) | Out | `F18` | `E2` | 8 outputs |

### 5.3 Codec control pins

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| A78 | A0 | Out | `E13` | `B7` | Address strap |
| A76 | A1 | Out | `E14` | `A7` | Address strap |
| A77 | RSTC | Out | `D14` | `B6` | Active low |

## 6. Touch (XPT2046)

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| B15 | CLK | Out | `AA6` | `R7` | |
| B16 | MISO (card "dout") | In | `AB5` | `T13` | |
| B17 | MOSI (card "din") | Out | `Y6` | `R6` | |
| B18 | CS | Out | `AA5` | `R13` | |
| B47 | INTT (PENIRQ) | In | `R4` | `N11` | Active low, pull-up |

## 7. SD Card (4-bit SDIO)

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| B27 | CLK | Out | `T6` | `R11` | |
| B29 | CMD | I/O | `R6` | `R10` | Pull-up |
| B28 | DAT0 | I/O | `W7` | `R16` | Pull-up |
| B24 | DAT1 | I/O | `W9` | `T14` | Pull-up |
| B22 | DAT2 (card "dat4") | I/O | `Y9` | `T15` | Pull-up |
| B30 | DAT3 | I/O | `V7` | `R15` | Pull-up |

## 8. Display (ILI9341)

### 8.1 Display SPI

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| B33 | CLK | Out | `V5` | `K5` | Also Au V2 Qwiic SDA |
| B34 | MISO (card "dout") | In | `V8` | `N16` | |
| B35 | MOSI (card "din") | Out | `U6` | `E6` | Also Au V2 Qwiic SCL |
| B36 | CS | Out | `V9` | `M16` | Pull-up |

### 8.2 Display control

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| B46 | DC | Out | `U5` | `D9` | **Bank 15, 1.35 V** (`IO_L6N_T0_VREF_15`), SSTL135 |
| B48 | RST D | Out | `T5` | `D10` | **Bank 15, 1.35 V** (`IO_0_15`), SSTL135 |
| B45 | PWM (backlight) | Out | `T4` | `N12` | Hardware PWM, 25 kHz default |

## 9. External SPI Flash (firmware and asset store)

| Br pin | Signal | Dir | Pt V2 | Au V2 | Notes |
| --- | --- | --- | --- | --- | --- |
| B39 | CLK | Out | `W4` | `P11` | |
| B40 | MISO (card "dout") | In | `AA4` | `P13` | |
| B41 | MOSI (card "din") | I/O | `V4` | `P10` | |
| B42 | CS | Out | `Y4` | `N13` | Pull-up |

## Warnings

1. **Display DC (B46) and RST D (B48) are 1.35 V pins on the Au V2.** Bank 15
   VCCO is the 1.35 V DDR3L rail. LVCMOS33 is not legal there, a 1.35 V high is
   below the ILI9341 VIH of about 2.31 V, and a 3.3 V pull-up on the display
   module would overdrive the pin. Before Au V2 display bring-up, move DC and
   RST to spare 3.3 V Br pins (B21 = `R8`, B23 = `P8`, A45 = `E5`) or add a
   level shifter. Needs Gregory's decision and a carrier wiring change.
2. **Qwiic shares display SPI pins.** Leave the Au V2 Qwiic connector unplugged
   while display SPI uses B33/B35.
3. **dynamic_mcu on the 35T.** Migen Bot 1 closed a Vivado 2025.2 build of
   dynamic_mcu on xc7a35tftg256-2 (WNS +0.514 ns, 7,147 LUTs, 32.5 of 50 BRAM
   tiles, `ENABLE_JTAG=0`).

## DDR3 (256 MiB, MT41K128M16JT-125, DDR3L, 16-bit, bank 15, Au V2)

| Signal | Au V2 pins |
| --- | --- |
| a[13:0] | F12, G16, G15, E16, H11, G12, H16, H12, J16, H13, E12, H14, F13, J15 |
| ba[2:0] | E13, F15, E15 |
| ras_n / cas_n / we_n | D11 / D14 / E11 |
| dm[1:0] | A14, C9 |
| dq[15:0] | A13, B16, B14, C11, C13, C16, C12, C14, D8, B11, C8, B10, A12, A8, B12, A9 |
| dqs_p[1:0] / dqs_n[1:0] | B15, B9 / A15, A10 |
| clk_p / clk_n | G14 / F14 |
| cke / odt / cs_n / reset_n | D15 / G11 / D16 / D13 |

INTERNAL_VREF 0.675 on bank 15, SSTL135.

## Onboard FPGA configuration flash

SPI_SS L12, SPI_D0..D3 J13, J14, K15, K16, SPI_SCK E8. Bitstream configuration
only; separate from the external SPI flash on Br B39..B42.

## Verification summary (2026-12-27)

- 102 LOC constraints, 102 unique balls; all 42 carrier pins present, none NC.
- 52 LVCMOS33 user pins; disp_dc and disp_rst_n SSTL135 (bank 15).
