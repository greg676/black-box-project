# blackrock_ptv2.xdc - BlackRock: Alchitry Pt V2 (xc7a100tfgg484-2) on the
# BlackRock wide carrier board, bottom-side connectors (Pt V2 bottom Bank A / Bank B).
#
# Pin source: Gregory's handwritten Bank A / Bank B pinout cards (2026-12-26),
# verified against the Alchitry Labs V2 Pt V2 bottom-side pin table
# (PtV2BottomPin) and the DDR3 pin list of dynamic-mcu Stage 3.
#
# CORRECTION: Card A lists MEMS mic DATA (Bank A pin 47) as G18. G18 is
# DDR3 DQ[9] and is not brought out to any connector. Bottom Bank A pin 47 is
# C18, so mic DATA = C18. Every other card pin matches the bottom-side table.
#
# DDR3 constraints are copied verbatim from the hardware-verified
# dynamic-mcu Stage 3 XDC (ptv2_stage3.xdc). FT601 USB 3.0 is excluded from
# the Stage 1 standalone build.
#
# Port names match hardware/stage1_blackrock/blackrock_stage1_top.v.

################################################################################
# Clock, reset, FTDI console UART, CMSIS-DAP probe UART
################################################################################

set_property LOC W19 [get_ports {clk100}]
set_property IOSTANDARD LVCMOS33 [get_ports {clk100}]

set_property LOC N15 [get_ports {cpu_reset_n}]
set_property IOSTANDARD LVCMOS33 [get_ports {cpu_reset_n}]

set_property LOC AA21 [get_ports {ftdi_uart_tx}]
set_property IOSTANDARD LVCMOS33 [get_ports {ftdi_uart_tx}]

set_property LOC AA20 [get_ports {ftdi_uart_rx}]
set_property IOSTANDARD LVCMOS33 [get_ports {ftdi_uart_rx}]

# CMSIS-DAP probe UART, mirrored with the FTDI console as in dynamic-mcu Stage 3.
# Bottom Bank A pin 9 = D16 (FPGA TX -> probe RX), pin 11 = E16 (probe TX -> FPGA RX).
# probe uart.tx
set_property LOC D16 [get_ports {probe_uart_tx}]
set_property IOSTANDARD LVCMOS33 [get_ports {probe_uart_tx}]

# probe uart.rx
set_property LOC E16 [get_ports {probe_uart_rx}]
set_property IOSTANDARD LVCMOS33 [get_ports {probe_uart_rx}]
set_property PULLUP TRUE [get_ports {probe_uart_rx}]


################################################################################
# Onboard LEDs  led[0]=P19 carries the LED ID 4 pattern
################################################################################

set_property LOC P19 [get_ports {leds[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[0]}]

set_property LOC P20 [get_ports {leds[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[1]}]

set_property LOC T21 [get_ports {leds[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[2]}]

set_property LOC R19 [get_ports {leds[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[3]}]

set_property LOC V22 [get_ports {leds[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[4]}]

set_property LOC U21 [get_ports {leds[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[5]}]

set_property LOC T20 [get_ports {leds[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[6]}]

set_property LOC W20 [get_ports {leds[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[7]}]


################################################################################
# JTAG (bottom Bank A pins 3..6) + external reset (Bank A pin 12)
# Roles confirmed by Gregory (2026-12-26): the established dynamic-mcu pinout,
# TCK=AB1 (A3), TMS=AA3 (A4), TDI=AA1 (A5), TDO=Y3 (A6). This matches the
# dynamic-mcu Stage 3 XDC and supersedes the role labels on Card A.
################################################################################

set_property LOC AB1 [get_ports {jtag_tck}]
set_property IOSTANDARD LVCMOS33 [get_ports {jtag_tck}]

set_property LOC AA3 [get_ports {jtag_tms}]
set_property IOSTANDARD LVCMOS33 [get_ports {jtag_tms}]
set_property PULLUP TRUE [get_ports {jtag_tms}]

set_property LOC AA1 [get_ports {jtag_tdi}]
set_property IOSTANDARD LVCMOS33 [get_ports {jtag_tdi}]
set_property PULLUP TRUE [get_ports {jtag_tdi}]

set_property LOC Y3 [get_ports {jtag_tdo}]
set_property IOSTANDARD LVCMOS33 [get_ports {jtag_tdo}]

set_property LOC A15 [get_ports {jtag_ext_rstn}]
set_property IOSTANDARD LVCMOS33 [get_ports {jtag_ext_rstn}]
set_property PULLUP TRUE [get_ports {jtag_ext_rstn}]


################################################################################
# DDR3 (256 MiB MT41K128M16) - verbatim from dynamic-mcu Stage 3
################################################################################

# ddram:0.a
set_property LOC K14 [get_ports {ddram_a[0]}]
set_property SLEW FAST [get_ports {ddram_a[0]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[0]}]

# ddram:0.a
set_property LOC M15 [get_ports {ddram_a[1]}]
set_property SLEW FAST [get_ports {ddram_a[1]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[1]}]

# ddram:0.a
set_property LOC N18 [get_ports {ddram_a[2]}]
set_property SLEW FAST [get_ports {ddram_a[2]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[2]}]

# ddram:0.a
set_property LOC K16 [get_ports {ddram_a[3]}]
set_property SLEW FAST [get_ports {ddram_a[3]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[3]}]

# ddram:0.a
set_property LOC L14 [get_ports {ddram_a[4]}]
set_property SLEW FAST [get_ports {ddram_a[4]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[4]}]

# ddram:0.a
set_property LOC K18 [get_ports {ddram_a[5]}]
set_property SLEW FAST [get_ports {ddram_a[5]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[5]}]

# ddram:0.a
set_property LOC M13 [get_ports {ddram_a[6]}]
set_property SLEW FAST [get_ports {ddram_a[6]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[6]}]

# ddram:0.a
set_property LOC L18 [get_ports {ddram_a[7]}]
set_property SLEW FAST [get_ports {ddram_a[7]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[7]}]

# ddram:0.a
set_property LOC L13 [get_ports {ddram_a[8]}]
set_property SLEW FAST [get_ports {ddram_a[8]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[8]}]

# ddram:0.a
set_property LOC M18 [get_ports {ddram_a[9]}]
set_property SLEW FAST [get_ports {ddram_a[9]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[9]}]

# ddram:0.a
set_property LOC K13 [get_ports {ddram_a[10]}]
set_property SLEW FAST [get_ports {ddram_a[10]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[10]}]

# ddram:0.a
set_property LOC L15 [get_ports {ddram_a[11]}]
set_property SLEW FAST [get_ports {ddram_a[11]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[11]}]

# ddram:0.a
set_property LOC M16 [get_ports {ddram_a[12]}]
set_property SLEW FAST [get_ports {ddram_a[12]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[12]}]

# ddram:0.a
set_property LOC L16 [get_ports {ddram_a[13]}]
set_property SLEW FAST [get_ports {ddram_a[13]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[13]}]

# ddram:0.ba
set_property LOC K19 [get_ports {ddram_ba[0]}]
set_property SLEW FAST [get_ports {ddram_ba[0]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_ba[0]}]

# ddram:0.ba
set_property LOC N20 [get_ports {ddram_ba[1]}]
set_property SLEW FAST [get_ports {ddram_ba[1]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_ba[1]}]

# ddram:0.ba
set_property LOC M20 [get_ports {ddram_ba[2]}]
set_property SLEW FAST [get_ports {ddram_ba[2]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_ba[2]}]

# ddram:0.ras_n
set_property LOC L20 [get_ports {ddram_ras_n}]
set_property SLEW FAST [get_ports {ddram_ras_n}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_ras_n}]

# ddram:0.cas_n
set_property LOC N22 [get_ports {ddram_cas_n}]
set_property SLEW FAST [get_ports {ddram_cas_n}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_cas_n}]

# ddram:0.we_n
set_property LOC L19 [get_ports {ddram_we_n}]
set_property SLEW FAST [get_ports {ddram_we_n}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_we_n}]

# ddram:0.dm
set_property LOC H22 [get_ports {ddram_dm[0]}]
set_property SLEW FAST [get_ports {ddram_dm[0]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dm[0]}]

# ddram:0.dm
set_property LOC G13 [get_ports {ddram_dm[1]}]
set_property SLEW FAST [get_ports {ddram_dm[1]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dm[1]}]

# ddram:0.dq
set_property LOC J22 [get_ports {ddram_dq[0]}]
set_property SLEW FAST [get_ports {ddram_dq[0]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[0]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[0]}]

# ddram:0.dq
set_property LOC M21 [get_ports {ddram_dq[1]}]
set_property SLEW FAST [get_ports {ddram_dq[1]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[1]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[1]}]

# ddram:0.dq
set_property LOC L21 [get_ports {ddram_dq[2]}]
set_property SLEW FAST [get_ports {ddram_dq[2]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[2]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[2]}]

# ddram:0.dq
set_property LOC J20 [get_ports {ddram_dq[3]}]
set_property SLEW FAST [get_ports {ddram_dq[3]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[3]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[3]}]

# ddram:0.dq
set_property LOC H20 [get_ports {ddram_dq[4]}]
set_property SLEW FAST [get_ports {ddram_dq[4]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[4]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[4]}]

# ddram:0.dq
set_property LOC G20 [get_ports {ddram_dq[5]}]
set_property SLEW FAST [get_ports {ddram_dq[5]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[5]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[5]}]

# ddram:0.dq
set_property LOC J21 [get_ports {ddram_dq[6]}]
set_property SLEW FAST [get_ports {ddram_dq[6]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[6]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[6]}]

# ddram:0.dq
set_property LOC H19 [get_ports {ddram_dq[7]}]
set_property SLEW FAST [get_ports {ddram_dq[7]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[7]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[7]}]

# ddram:0.dq
set_property LOC H13 [get_ports {ddram_dq[8]}]
set_property SLEW FAST [get_ports {ddram_dq[8]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[8]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[8]}]

# ddram:0.dq
set_property LOC G18 [get_ports {ddram_dq[9]}]
set_property SLEW FAST [get_ports {ddram_dq[9]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[9]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[9]}]

# ddram:0.dq
set_property LOC J15 [get_ports {ddram_dq[10]}]
set_property SLEW FAST [get_ports {ddram_dq[10]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[10]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[10]}]

# ddram:0.dq
set_property LOC H17 [get_ports {ddram_dq[11]}]
set_property SLEW FAST [get_ports {ddram_dq[11]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[11]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[11]}]

# ddram:0.dq
set_property LOC G15 [get_ports {ddram_dq[12]}]
set_property SLEW FAST [get_ports {ddram_dq[12]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[12]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[12]}]

# ddram:0.dq
set_property LOC G17 [get_ports {ddram_dq[13]}]
set_property SLEW FAST [get_ports {ddram_dq[13]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[13]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[13]}]

# ddram:0.dq
set_property LOC G16 [get_ports {ddram_dq[14]}]
set_property SLEW FAST [get_ports {ddram_dq[14]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[14]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[14]}]

# ddram:0.dq
set_property LOC H15 [get_ports {ddram_dq[15]}]
set_property SLEW FAST [get_ports {ddram_dq[15]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[15]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[15]}]

# ddram:0.dqs_p
set_property LOC K21 [get_ports {ddram_dqs_p[0]}]
set_property SLEW FAST [get_ports {ddram_dqs_p[0]}]
set_property IOSTANDARD DIFF_SSTL135 [get_ports {ddram_dqs_p[0]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dqs_p[0]}]

# ddram:0.dqs_p
set_property LOC J14 [get_ports {ddram_dqs_p[1]}]
set_property SLEW FAST [get_ports {ddram_dqs_p[1]}]
set_property IOSTANDARD DIFF_SSTL135 [get_ports {ddram_dqs_p[1]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dqs_p[1]}]

# ddram:0.dqs_n
set_property LOC K22 [get_ports {ddram_dqs_n[0]}]
set_property SLEW FAST [get_ports {ddram_dqs_n[0]}]
set_property IOSTANDARD DIFF_SSTL135 [get_ports {ddram_dqs_n[0]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dqs_n[0]}]

# ddram:0.dqs_n
set_property LOC H14 [get_ports {ddram_dqs_n[1]}]
set_property SLEW FAST [get_ports {ddram_dqs_n[1]}]
set_property IOSTANDARD DIFF_SSTL135 [get_ports {ddram_dqs_n[1]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dqs_n[1]}]

# ddram:0.clk_p
set_property LOC K17 [get_ports {ddram_clk_p}]
set_property SLEW FAST [get_ports {ddram_clk_p}]
set_property IOSTANDARD DIFF_SSTL135 [get_ports {ddram_clk_p}]

# ddram:0.clk_n
set_property LOC J17 [get_ports {ddram_clk_n}]
set_property SLEW FAST [get_ports {ddram_clk_n}]
set_property IOSTANDARD DIFF_SSTL135 [get_ports {ddram_clk_n}]

# ddram:0.cke
set_property LOC M22 [get_ports {ddram_cke}]
set_property SLEW FAST [get_ports {ddram_cke}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_cke}]

# ddram:0.odt
set_property LOC M17 [get_ports {ddram_odt}]
set_property SLEW FAST [get_ports {ddram_odt}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_odt}]

# ddram:0.cs_n
set_property LOC N19 [get_ports {ddram_cs_n}]
set_property SLEW FAST [get_ports {ddram_cs_n}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_cs_n}]

# ddram:0.reset_n
set_property LOC J19 [get_ports {ddram_reset_n}]
set_property SLEW FAST [get_ports {ddram_reset_n}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_reset_n}]


################################################################################
# MEMS microphone I2S (bottom Bank A pins 46..48) - reserved, not yet in the BD
################################################################################

set_property LOC E19 [get_ports {mic_sclk}]
set_property IOSTANDARD LVCMOS33 [get_ports {mic_sclk}]

set_property LOC D19 [get_ports {mic_lrclk}]
set_property IOSTANDARD LVCMOS33 [get_ports {mic_lrclk}]

set_property LOC C18 [get_ports {mic_data}]
set_property IOSTANDARD LVCMOS33 [get_ports {mic_data}]


################################################################################
# CS42448 codec (bottom Bank A pins 63..78)
# TDM audio pins are reserved (held idle by the Stage 1 top) until the TDM
# codec stream is added. I2C control goes through axi_iic @ 0x80030000.
################################################################################

set_property LOC B20 [get_ports {codec_scl}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_scl}]
set_property PULLUP TRUE [get_ports {codec_scl}]

set_property LOC C14 [get_ports {codec_sda}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_sda}]
set_property PULLUP TRUE [get_ports {codec_sda}]

set_property LOC C15 [get_ports {codec_mclk}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_mclk}]

set_property LOC G21 [get_ports {codec_lrclk}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_lrclk}]

set_property LOC G22 [get_ports {codec_sclk}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_sclk}]

set_property LOC F18 [get_ports {codec_dout}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_dout}]

set_property LOC E18 [get_ports {codec_din}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_din}]

set_property LOC E13 [get_ports {codec_a0}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_a0}]

set_property LOC E14 [get_ports {codec_a1}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_a1}]

set_property LOC D14 [get_ports {codec_rst_n}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_rst_n}]


################################################################################
# XPT2046 touch, dedicated SPI (bottom Bank B pins 15..18) + PENIRQ (pin 47)
# din/dout are named from the peripheral side: din = MOSI, dout = MISO.
################################################################################

set_property LOC AA5 [get_ports {touch_cs_n}]
set_property IOSTANDARD LVCMOS33 [get_ports {touch_cs_n}]
set_property PULLUP TRUE [get_ports {touch_cs_n}]

set_property LOC AB5 [get_ports {touch_miso}]
set_property IOSTANDARD LVCMOS33 [get_ports {touch_miso}]

set_property LOC Y6 [get_ports {touch_mosi}]
set_property IOSTANDARD LVCMOS33 [get_ports {touch_mosi}]

set_property LOC AA6 [get_ports {touch_sclk}]
set_property IOSTANDARD LVCMOS33 [get_ports {touch_sclk}]

set_property LOC R4 [get_ports {touch_penirq_n}]
set_property IOSTANDARD LVCMOS33 [get_ports {touch_penirq_n}]
set_property PULLUP TRUE [get_ports {touch_penirq_n}]


################################################################################
# SD card, 4-bit SDIO (bottom Bank B pins 22..30), dynamic_sdio @ 0x80020000
# Card B "dat4" label is the DAT2 line (Y9).
################################################################################

set_property LOC T6 [get_ports {sd_clk}]
set_property IOSTANDARD LVCMOS33 [get_ports {sd_clk}]

set_property LOC R6 [get_ports {sd_cmd}]
set_property IOSTANDARD LVCMOS33 [get_ports {sd_cmd}]
set_property PULLUP TRUE [get_ports {sd_cmd}]

set_property LOC W7 [get_ports {sd_dat[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sd_dat[0]}]
set_property PULLUP TRUE [get_ports {sd_dat[0]}]

set_property LOC W9 [get_ports {sd_dat[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sd_dat[1]}]
set_property PULLUP TRUE [get_ports {sd_dat[1]}]

set_property LOC Y9 [get_ports {sd_dat[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sd_dat[2]}]
set_property PULLUP TRUE [get_ports {sd_dat[2]}]

set_property LOC V7 [get_ports {sd_dat[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sd_dat[3]}]
set_property PULLUP TRUE [get_ports {sd_dat[3]}]


################################################################################
# ILI9341 display, dedicated SPI (bottom Bank B pins 33..36) + control (45..48)
################################################################################

set_property LOC V9 [get_ports {disp_cs_n}]
set_property IOSTANDARD LVCMOS33 [get_ports {disp_cs_n}]
set_property PULLUP TRUE [get_ports {disp_cs_n}]

set_property LOC V8 [get_ports {disp_miso}]
set_property IOSTANDARD LVCMOS33 [get_ports {disp_miso}]

set_property LOC U6 [get_ports {disp_mosi}]
set_property IOSTANDARD LVCMOS33 [get_ports {disp_mosi}]

set_property LOC V5 [get_ports {disp_sclk}]
set_property IOSTANDARD LVCMOS33 [get_ports {disp_sclk}]

set_property LOC T5 [get_ports {disp_rst_n}]
set_property IOSTANDARD LVCMOS33 [get_ports {disp_rst_n}]

set_property LOC U5 [get_ports {disp_dc}]
set_property IOSTANDARD LVCMOS33 [get_ports {disp_dc}]

set_property LOC T4 [get_ports {disp_pwm}]
set_property IOSTANDARD LVCMOS33 [get_ports {disp_pwm}]


################################################################################
# External SPI flash, dedicated SPI (bottom Bank B pins 39..42)
# Not the onboard configuration flash (T19/P22/R22/P21/R21).
################################################################################

set_property LOC Y4 [get_ports {flash_cs_n}]
set_property IOSTANDARD LVCMOS33 [get_ports {flash_cs_n}]
set_property PULLUP TRUE [get_ports {flash_cs_n}]

set_property LOC AA4 [get_ports {flash_miso}]
set_property IOSTANDARD LVCMOS33 [get_ports {flash_miso}]

set_property LOC V4 [get_ports {flash_mosi}]
set_property IOSTANDARD LVCMOS33 [get_ports {flash_mosi}]

set_property LOC W4 [get_ports {flash_sclk}]
set_property IOSTANDARD LVCMOS33 [get_ports {flash_sclk}]


# FT601 USB 3.0: intentionally not constrained in Stage 1 standalone.

################################################################################
# Design constraints
################################################################################

set_property INTERNAL_VREF 0.675 [get_iobanks 15]

################################################################################
# Clock constraints
################################################################################

create_clock -name clk100 -period 10.0 [get_ports clk100]

# Asynchronous board inputs (2-FF synchronised in the top / IP).
set_false_path -from [get_ports {cpu_reset_n jtag_ext_rstn touch_penirq_n mic_data codec_din}]

################################################################################
# False path constraints (from dynamic-mcu Stage 3)
################################################################################

set_false_path -quiet -to [get_cells -hierarchical -filter {mr_ff == TRUE}]

set_false_path -quiet -to [get_pins -filter {REF_PIN_NAME == PRE} -of_objects [get_cells -hierarchical -filter {ars_ff1 == TRUE || ars_ff2 == TRUE}]]

set_max_delay 2 -quiet -from [get_pins -filter {REF_PIN_NAME == C} -of_objects [get_cells -hierarchical -filter {ars_ff1 == TRUE}]] -to [get_pins -filter {REF_PIN_NAME == D} -of_objects [get_cells -hierarchical -filter {ars_ff2 == TRUE}]]

################################################################################
# Bitstream settings
################################################################################

set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]
