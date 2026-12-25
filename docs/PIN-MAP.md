# BlackRock Pin Map (Alchitry Pt V2, xc7a100tfgg484-2)

Reconciled 2026-12-25 from `loom-fpga/PIN-MAP.md`, `~/Desktop/designs/ptv2/alchitry.xdc`,
the July vault notes, and the pins verified on hardware by `greg676/dynamic-mcu`.

Where sources disagree, the XDC plus the hardware-verified dynamic-mcu pins win, and the
disagreement is listed under [Discrepancies](#discrepancies-found-and-how-they-were-reconciled).
All user I/O is LVCMOS33.

## Clock, reset, console UART, LEDs

| Signal | FPGA pin | Notes |
| --- | --- | --- |
| `clk` 100 MHz | `W19` | Onboard oscillator |
| `rst_n` | `N15` | Active low |
| `usb_tx` (FPGA TX to host) | `AA21` | FTDI USB serial console |
| `usb_rx` (host to FPGA RX) | `AA20` | FTDI USB serial console |
| `led[0]` | `P19` | Onboard LED 0 |
| `led[1]` | `P20` | Onboard LED 1 |
| `led[2]` | `T21` | Onboard LED 2 |
| `led[3]` | `R19` | Onboard LED 3 |
| `led[4]` | `V22` | Onboard LED 4 |
| `led[5]` | `U21` | Onboard LED 5 |
| `led[6]` | `T20` | Onboard LED 6 |
| `led[7]` | `W20` | Onboard LED 7 |

The BlackRock console UART is this FTDI port, not the CMSIS-DAP probe UART.

| Signal | FPGA pin | Notes |
| --- | --- | --- |
| `t_rx` | `F19` | Touch UART RX, not the console |
| `t_tx` | `B15` | Touch UART TX, not the console |

## JTAG

The JTAG pins are `Y3`, `AA3`, `AA1`, `AB1`, plus `jtag_ext_rstn` on `A15`.
Signal roles differ between sources and between the native Bank C connector and the
Br Wide carrier (see discrepancies). Confirm roles on the wide carrier before wiring a
debug bridge.

| Source | TCK | TDI | TDO | TMS |
| --- | --- | --- | --- | --- |
| `alchitry.xdc` | `Y3` | `AA3` | `AA1` | `AB1` |
| `loom-fpga/PIN-MAP.md` | `Y3` | `AB1` | `AA1` | `AA3` |
| dynamic-mcu, Br Wide mirrored mapping (Bank C `J6`) | `AB1` | `AA1` | `Y3` | `AA3` |
| July vault notes, Segger J-Link | `AA3` | `AB1` | `AA1` | `Y3` |

dynamic-mcu Br Wide header mapping: A3=`AB1` TCK, A4=`AA3` TMS, A5=`AA1` TDI, A6=`Y3` TDO.
Probe UART on that header: A9=`D16` (FPGA TX to probe RX), A11=`E16` (probe TX to FPGA RX).
BlackRock console traffic does not use the probe UART.

## DDR3 (256 MiB, MT41K128M16, 16-bit)

| Signal | Pins |
| --- | --- |
| `a[13:0]` | `K14, M15, N18, K16, L14, K18, M13, L18, L13, M18, K13, L15, M16, L16` |
| `ba[2:0]` | `K19, N20, M20` |
| `ras_n` | `L20` |
| `cas_n` | `N22` |
| `we_n` | `L19` |
| `dm[1:0]` | `H22, G13` |
| `dq[15:0]` | `J22, M21, L21, J20, H20, G20, J21, H19, H13, G18, J15, H17, G15, G17, G16, H15` |
| `dqs_p[1:0]` | `K21, J14` |
| `dqs_n[1:0]` | `K22, H14` |
| `clk_p` / `clk_n` | `K17` / `J17` |
| `cke` | `M22` |
| `odt` | `M17` |
| `cs_n` | `N19` |
| `reset_n` | `J19` |

## CS42448 codec

| Signal | FPGA pin | Notes |
| --- | --- | --- |
| `mclk` | `C15` | 12.288 MHz master clock |
| `sclk` | `G22` | TDM bit clock |
| `lrclk` | `G21` | TDM word clock / frame sync |
| `din` | `E18` | ADC to FPGA |
| `dout` | `F18` | FPGA to DAC |
| `i2c_scl` | `B20` | Pull-up |
| `i2c_sda` | `C14` | Pull-up |
| `codec_rstcn` | `D14` | Codec reset, active low |
| `codec_a0` | `E13` | I2C address strap |
| `codec_a1` | `E14` | I2C address strap |

July vault notes record the codec I2C address as 0x4A (7-bit), with the address depending on the `a0`/`a1` straps.

## Shared SPI bus: display, touch, SD, flash

`alchitry.xdc`, the July vault `HARDWARE.md`, and the GUI notes all describe one SPI bus
with separate chip selects.

| Signal | FPGA pin | Notes |
| --- | --- | --- |
| `spi_clk` | `W4` | Shared clock |
| `spi_din` (MISO) | `V4` | Shared |
| `spi_dout` (MOSI) | `AA4` | Shared |
| `cs_flash` | `V5` | W25Q64 storage flash |
| `cs_sd` | `U6` | SD card (SPI chip select) |
| `cs_display` | `V9` | ILI9341 |
| `cs_touch` | `V8` | XPT2046 |
| `display_dc` | `U5` | Display data/command |
| `display_reset_n` | `T5` | Display reset, active low |
| `display_pwm` | `T4` | Backlight |
| `touch_penirq` | `R4` | Pen-down interrupt |

## SD card, 4-bit SDIO (loom-fpga PIN-MAP)

| Signal | FPGA pin |
| --- | --- |
| `sdcard_clk` | `W4` |
| `sdcard_cmd` | `AA4` |
| `sdcard_data[3]` | `V4` |
| `sdcard_data[2]` | `V9` |
| `sdcard_data[1]` | `V8` |
| `sdcard_data[0]` | `U6` |

The PIN-MAP notes that SD, SPI flash, and the display share pins, so only one is active at a time.

## Onboard configuration flash (bitstream only)

| Signal | FPGA pin |
| --- | --- |
| `cs_n` | `T19` |
| `mosi` | `P22` |
| `miso` | `R22` |
| `wp` | `P21` |
| `hold` | `R21` |
| `clk` | STARTUPE2 |

## FT601 USB 3.0 FIFO (Ft+ add-on)

Summary migrated from `loom-fpga/PIN-MAP.md` (44 pins total). The 32 data pins are only
given there as the range `AB13..M3`; expand them from the Ft+ XDC before writing constraints.

| Signal | FPGA pin |
| --- | --- |
| `ft601_data[31:0]` | `AB13..M3` (range only) |
| `ft601_be[3:0]` | `M2, M1, L1, F3` |
| `ft601_clk` | `H4` |
| `ft601_rxf` | `N2` |
| `ft601_txe` | `P2` |
| `ft601_oe` | `AB18` |
| `ft601_rd` | `AA18` |
| `ft601_wr` | `E3` |
| `ft601_reset` | `AB21` (active high) |
| `ft601_wakeup` | `AB22` |

## Discrepancies found and how they were reconciled

1. **Onboard LED bit order.** `loom-fpga/PIN-MAP.md` lists `user_led[7:0]` as
   `P20, T21, R19, V22, U21, T20, W20, P19`. `alchitry.xdc` and the hardware-verified
   dynamic-mcu design use `led[0..7]` = `P19, P20, T21, R19, V22, U21, T20, W20`.
   The pin set is the same; the order is rotated, which moves `P19` from LED 0 to the
   other end. **Canonical: XDC order, LED 0 = `P19`.**
2. **Console UART.** PIN-MAP `serial_tx`=`AA21`, `serial_rx`=`AA20` matches `usb_tx`/`usb_rx`
   in the XDC and the verified FTDI console. No conflict. `F19`/`B15` stay the touch UART.
3. **JTAG roles.** The four pins agree, but the signal names do not (table above).
   PIN-MAP swaps TDI and TMS relative to the XDC. The Br Wide carrier mirrors odd/even
   pairs on the bottom-side Bank C connector, and the July vault assigns a fourth pattern
   to a J-Link. **Canonical pin set: `Y3`/`AA3`/`AA1`/`AB1`. Roles on the wide carrier: unconfirmed.**
4. **Touch SPI.** PIN-MAP gives the XPT2046 a dedicated bus: clock `Y9`, MOSI `AB2`,
   MISO `W9`, CS `Y6`, and moves an external SPI flash onto the "old touch pins"
   (`V8`, `AA4`, `V4`, `W4`). The XDC, vault `HARDWARE.md`, and GUI notes put touch on the
   shared bus with CS `V8`, and the storage flash CS on `V5`. The loom-fpga README table
   also lists touch on the shared bus (`V8`). **Canonical for now: shared SPI, touch CS `V8`,
   PENIRQ `R4`. The dedicated-bus assignment is treated as an unverified reassignment.**
5. **DDR3 size.** The loom-fpga README SoC table says 128 MB DDR3. The PIN-MAP, vault
   notes, and dynamic-mcu Stage 1 (hardware memtest) say 256 MiB. **Canonical: 256 MiB.**
6. **Codec input count.** The July DSP architecture lists `TDM_IN[0-7]` as 8 channels.
   The CS42448 has 6 analog inputs and 8 analog outputs. **Canonical: 6 in / 8 out.**
