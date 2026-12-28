# blackrock_au_v2.xdc - BlackRock bench board: Alchitry Au V2 (xc7a35tftg256-2)
# seated on the BlackRock wide Br carrier. The Au V2 top-side connectors
# (DF40 DS) mate with the Br bottom-side connectors (DF40 DP).
#
# hardware/blackrock_ptv2.xdc (Pt V2) is kept unchanged alongside this file.
#
# Pin sources:
#   - Gregory's handwritten Bank A / Bank B cards (Br header pin names), with the
#     BBB-1 correction MEMS mic DATA A47: card G18 -> Pt V2 bottom C18.
#   - Alchitry Labs V2 AuV2Pin.kt (boardSide TOP) and the Au V2 schematic
#     (Au-V2/AuSchematic.pdf sheet 2) for the Au V2 balls.
#   - Br Wide v4 schematic (Br-V2/BrWideSchematic.pdf): the bottom connectors
#     J5/J6 carry the same net names A3..B78 as the top connectors J3/J4 and the
#     0.1 inch headers; only the DF40 pin numbers are mirrored (connector pin 4 =
#     A3, pin 3 = A4). So Br pin Axx/Bxx reaches the Au V2 ball named Axx/Bxx in
#     AuV2Pin. No odd/even swap in the Alchitry pin names.
#   - Onboard pins and DDR3 from AuV2Pin.kt, cross-checked with litex-boards
#     alchitry_au_v2.py (INTERNAL_VREF 0.675 on bank 15).
#
# WARNING - 1.35 V pins: Br B46 (display DC) = Au D9 and Br B48 (display RST) =
# Au D10 are in FPGA bank 15, whose VCCO is the 1.35 V DDR3L rail (Au schematic:
# D9_1V35, IO_L6N_T0_VREF_15; D10_1V35, IO_0_15). LVCMOS33 is illegal there.
# They are constrained SSTL135 (1.35 V swing). A 1.35 V high does not meet the
# ILI9341 VIH (0.7 x 3.3 V = 2.31 V), and a 3.3 V pull-up on the module would
# overdrive a 1.35 V pin. Do not rely on display DC/RST on the Au V2 until they
# are moved (rewire or level-shift) - see docs/PIN-MAP-AU-V2.md.
#
# Note: Au V2 B33 (K5) and B35 (E6) are also wired to the Au V2 Qwiic I2C
# connector (SDA/SCL). Leave Qwiic unused while the display SPI is on them.
#
# JTAG: the established dynamic-mcu roles are kept by Br pin: A3 = TCK,
# A4 = TMS, A5 = TDI, A6 = TDO. On the Au V2 these are user I/O (N6, P9, M6,
# N9); the dynamic_mcu JTAG bridge is a soft TAP sampled by sys_clk, so it works
# on user I/O. The dedicated TAP is on the Au V2 USB (FT2232).
#
# Port names match hardware/stage1_blackrock_au_v2/blackrock_au_v2_stage1_top.v.

################################################################################
# Clock, reset, FTDI console UART, CMSIS-DAP probe UART
################################################################################

# Au V2 onboard CLOCK = N14, bank 14
set_property LOC N14 [get_ports {clk100}]
set_property IOSTANDARD LVCMOS33 [get_ports {clk100}]

# Au V2 onboard RESET = P6, bank 14
set_property LOC P6 [get_ports {cpu_reset_n}]
set_property IOSTANDARD LVCMOS33 [get_ports {cpu_reset_n}]

# Au V2 onboard USB_TX = P16, bank 14
set_property LOC P16 [get_ports {ftdi_uart_tx}]
set_property IOSTANDARD LVCMOS33 [get_ports {ftdi_uart_tx}]

# Au V2 onboard USB_RX = P15, bank 14
set_property LOC P15 [get_ports {ftdi_uart_rx}]
set_property IOSTANDARD LVCMOS33 [get_ports {ftdi_uart_rx}]
set_property PULLUP TRUE [get_ports {ftdi_uart_rx}]

# CMSIS-DAP probe UART, mirrored with the FTDI console as in dynamic-mcu Stage 3.
# Br Bank A pin 9 = Au V2 J1 (FPGA TX -> probe RX), pin 11 = Au V2 K1 (probe TX -> FPGA RX).
# probe uart.tx
# Br A9 (Pt V2 bottom ball D16) -> Au V2 A9 = J1, bank 35
set_property LOC J1 [get_ports {probe_uart_tx}]
set_property IOSTANDARD LVCMOS33 [get_ports {probe_uart_tx}]

# probe uart.rx
# Br A11 (Pt V2 bottom ball E16) -> Au V2 A11 = K1, bank 35
set_property LOC K1 [get_ports {probe_uart_rx}]
set_property IOSTANDARD LVCMOS33 [get_ports {probe_uart_rx}]
set_property PULLUP TRUE [get_ports {probe_uart_rx}]


################################################################################
# Onboard LEDs  led[0]=K13 carries the LED ID 4 pattern
################################################################################

# Au V2 onboard LED0 = K13, bank 14
set_property LOC K13 [get_ports {leds[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[0]}]

# Au V2 onboard LED1 = K12, bank 14
set_property LOC K12 [get_ports {leds[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[1]}]

# Au V2 onboard LED2 = L14, bank 14
set_property LOC L14 [get_ports {leds[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[2]}]

# Au V2 onboard LED3 = L13, bank 14
set_property LOC L13 [get_ports {leds[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[3]}]

# Au V2 onboard LED4 = M15, bank 14
set_property LOC M15 [get_ports {leds[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[4]}]

# Au V2 onboard LED5 = M14, bank 14
set_property LOC M14 [get_ports {leds[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[5]}]

# Au V2 onboard LED6 = M12, bank 14
set_property LOC M12 [get_ports {leds[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[6]}]

# Au V2 onboard LED7 = P14, bank 14
set_property LOC P14 [get_ports {leds[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[7]}]


################################################################################
# JTAG (Br Bank A pins 3..6) + external reset (Bank A pin 12)
# Roles confirmed by Gregory (2026-12-26): the established dynamic-mcu pinout,
# TCK=AB1 (A3), TMS=AA3 (A4), TDI=AA1 (A5), TDO=Y3 (A6). This matches the
# dynamic-mcu Stage 3 XDC and supersedes the role labels on Card A.
################################################################################

# Br A3 (Pt V2 bottom ball AB1) -> Au V2 A3 = N6, bank 14
set_property LOC N6 [get_ports {jtag_tck}]
set_property IOSTANDARD LVCMOS33 [get_ports {jtag_tck}]

# Br A4 (Pt V2 bottom ball AA3) -> Au V2 A4 = P9, bank 14
set_property LOC P9 [get_ports {jtag_tms}]
set_property IOSTANDARD LVCMOS33 [get_ports {jtag_tms}]
set_property PULLUP TRUE [get_ports {jtag_tms}]

# Br A5 (Pt V2 bottom ball AA1) -> Au V2 A5 = M6, bank 14
set_property LOC M6 [get_ports {jtag_tdi}]
set_property IOSTANDARD LVCMOS33 [get_ports {jtag_tdi}]
set_property PULLUP TRUE [get_ports {jtag_tdi}]

# Br A6 (Pt V2 bottom ball Y3) -> Au V2 A6 = N9, bank 14
set_property LOC N9 [get_ports {jtag_tdo}]
set_property IOSTANDARD LVCMOS33 [get_ports {jtag_tdo}]

# Br A12 (Pt V2 bottom ball A15) -> Au V2 A12 = L3, bank 35
set_property LOC L3 [get_ports {jtag_ext_rstn}]
set_property IOSTANDARD LVCMOS33 [get_ports {jtag_ext_rstn}]
set_property PULLUP TRUE [get_ports {jtag_ext_rstn}]


################################################################################
# DDR3 (256 MiB MT41K128M16JT-125, DDR3L) - Au V2 balls, same port names and
# properties (SSTL135, SLEW FAST, IN_TERM on DQ/DQS) as the Pt V2 XDC
################################################################################

# ddram:0.a
# Au V2 onboard DDR_A0 = F12, bank 15
set_property LOC F12 [get_ports {ddram_a[0]}]
set_property SLEW FAST [get_ports {ddram_a[0]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[0]}]

# ddram:0.a
# Au V2 onboard DDR_A1 = G16, bank 15
set_property LOC G16 [get_ports {ddram_a[1]}]
set_property SLEW FAST [get_ports {ddram_a[1]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[1]}]

# ddram:0.a
# Au V2 onboard DDR_A2 = G15, bank 15
set_property LOC G15 [get_ports {ddram_a[2]}]
set_property SLEW FAST [get_ports {ddram_a[2]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[2]}]

# ddram:0.a
# Au V2 onboard DDR_A3 = E16, bank 15
set_property LOC E16 [get_ports {ddram_a[3]}]
set_property SLEW FAST [get_ports {ddram_a[3]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[3]}]

# ddram:0.a
# Au V2 onboard DDR_A4 = H11, bank 15
set_property LOC H11 [get_ports {ddram_a[4]}]
set_property SLEW FAST [get_ports {ddram_a[4]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[4]}]

# ddram:0.a
# Au V2 onboard DDR_A5 = G12, bank 15
set_property LOC G12 [get_ports {ddram_a[5]}]
set_property SLEW FAST [get_ports {ddram_a[5]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[5]}]

# ddram:0.a
# Au V2 onboard DDR_A6 = H16, bank 15
set_property LOC H16 [get_ports {ddram_a[6]}]
set_property SLEW FAST [get_ports {ddram_a[6]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[6]}]

# ddram:0.a
# Au V2 onboard DDR_A7 = H12, bank 15
set_property LOC H12 [get_ports {ddram_a[7]}]
set_property SLEW FAST [get_ports {ddram_a[7]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[7]}]

# ddram:0.a
# Au V2 onboard DDR_A8 = J16, bank 15
set_property LOC J16 [get_ports {ddram_a[8]}]
set_property SLEW FAST [get_ports {ddram_a[8]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[8]}]

# ddram:0.a
# Au V2 onboard DDR_A9 = H13, bank 15
set_property LOC H13 [get_ports {ddram_a[9]}]
set_property SLEW FAST [get_ports {ddram_a[9]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[9]}]

# ddram:0.a
# Au V2 onboard DDR_A10 = E12, bank 15
set_property LOC E12 [get_ports {ddram_a[10]}]
set_property SLEW FAST [get_ports {ddram_a[10]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[10]}]

# ddram:0.a
# Au V2 onboard DDR_A11 = H14, bank 15
set_property LOC H14 [get_ports {ddram_a[11]}]
set_property SLEW FAST [get_ports {ddram_a[11]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[11]}]

# ddram:0.a
# Au V2 onboard DDR_A12 = F13, bank 15
set_property LOC F13 [get_ports {ddram_a[12]}]
set_property SLEW FAST [get_ports {ddram_a[12]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[12]}]

# ddram:0.a
# Au V2 onboard DDR_A13 = J15, bank 15
set_property LOC J15 [get_ports {ddram_a[13]}]
set_property SLEW FAST [get_ports {ddram_a[13]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_a[13]}]

# ddram:0.ba
# Au V2 onboard DDR_BA0 = E13, bank 15
set_property LOC E13 [get_ports {ddram_ba[0]}]
set_property SLEW FAST [get_ports {ddram_ba[0]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_ba[0]}]

# ddram:0.ba
# Au V2 onboard DDR_BA1 = F15, bank 15
set_property LOC F15 [get_ports {ddram_ba[1]}]
set_property SLEW FAST [get_ports {ddram_ba[1]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_ba[1]}]

# ddram:0.ba
# Au V2 onboard DDR_BA2 = E15, bank 15
set_property LOC E15 [get_ports {ddram_ba[2]}]
set_property SLEW FAST [get_ports {ddram_ba[2]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_ba[2]}]

# ddram:0.ras_n
# Au V2 onboard DDR_RAS = D11, bank 15
set_property LOC D11 [get_ports {ddram_ras_n}]
set_property SLEW FAST [get_ports {ddram_ras_n}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_ras_n}]

# ddram:0.cas_n
# Au V2 onboard DDR_CAS = D14, bank 15
set_property LOC D14 [get_ports {ddram_cas_n}]
set_property SLEW FAST [get_ports {ddram_cas_n}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_cas_n}]

# ddram:0.we_n
# Au V2 onboard DDR_WE = E11, bank 15
set_property LOC E11 [get_ports {ddram_we_n}]
set_property SLEW FAST [get_ports {ddram_we_n}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_we_n}]

# ddram:0.dm
# Au V2 onboard DDR_DM0 = A14, bank 15
set_property LOC A14 [get_ports {ddram_dm[0]}]
set_property SLEW FAST [get_ports {ddram_dm[0]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dm[0]}]

# ddram:0.dm
# Au V2 onboard DDR_DM1 = C9, bank 15
set_property LOC C9 [get_ports {ddram_dm[1]}]
set_property SLEW FAST [get_ports {ddram_dm[1]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dm[1]}]

# ddram:0.dq
# Au V2 onboard DDR_DQ0 = A13, bank 15
set_property LOC A13 [get_ports {ddram_dq[0]}]
set_property SLEW FAST [get_ports {ddram_dq[0]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[0]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[0]}]

# ddram:0.dq
# Au V2 onboard DDR_DQ1 = B16, bank 15
set_property LOC B16 [get_ports {ddram_dq[1]}]
set_property SLEW FAST [get_ports {ddram_dq[1]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[1]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[1]}]

# ddram:0.dq
# Au V2 onboard DDR_DQ2 = B14, bank 15
set_property LOC B14 [get_ports {ddram_dq[2]}]
set_property SLEW FAST [get_ports {ddram_dq[2]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[2]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[2]}]

# ddram:0.dq
# Au V2 onboard DDR_DQ3 = C11, bank 15
set_property LOC C11 [get_ports {ddram_dq[3]}]
set_property SLEW FAST [get_ports {ddram_dq[3]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[3]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[3]}]

# ddram:0.dq
# Au V2 onboard DDR_DQ4 = C13, bank 15
set_property LOC C13 [get_ports {ddram_dq[4]}]
set_property SLEW FAST [get_ports {ddram_dq[4]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[4]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[4]}]

# ddram:0.dq
# Au V2 onboard DDR_DQ5 = C16, bank 15
set_property LOC C16 [get_ports {ddram_dq[5]}]
set_property SLEW FAST [get_ports {ddram_dq[5]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[5]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[5]}]

# ddram:0.dq
# Au V2 onboard DDR_DQ6 = C12, bank 15
set_property LOC C12 [get_ports {ddram_dq[6]}]
set_property SLEW FAST [get_ports {ddram_dq[6]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[6]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[6]}]

# ddram:0.dq
# Au V2 onboard DDR_DQ7 = C14, bank 15
set_property LOC C14 [get_ports {ddram_dq[7]}]
set_property SLEW FAST [get_ports {ddram_dq[7]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[7]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[7]}]

# ddram:0.dq
# Au V2 onboard DDR_DQ8 = D8, bank 15
set_property LOC D8 [get_ports {ddram_dq[8]}]
set_property SLEW FAST [get_ports {ddram_dq[8]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[8]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[8]}]

# ddram:0.dq
# Au V2 onboard DDR_DQ9 = B11, bank 15
set_property LOC B11 [get_ports {ddram_dq[9]}]
set_property SLEW FAST [get_ports {ddram_dq[9]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[9]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[9]}]

# ddram:0.dq
# Au V2 onboard DDR_DQ10 = C8, bank 15
set_property LOC C8 [get_ports {ddram_dq[10]}]
set_property SLEW FAST [get_ports {ddram_dq[10]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[10]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[10]}]

# ddram:0.dq
# Au V2 onboard DDR_DQ11 = B10, bank 15
set_property LOC B10 [get_ports {ddram_dq[11]}]
set_property SLEW FAST [get_ports {ddram_dq[11]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[11]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[11]}]

# ddram:0.dq
# Au V2 onboard DDR_DQ12 = A12, bank 15
set_property LOC A12 [get_ports {ddram_dq[12]}]
set_property SLEW FAST [get_ports {ddram_dq[12]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[12]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[12]}]

# ddram:0.dq
# Au V2 onboard DDR_DQ13 = A8, bank 15
set_property LOC A8 [get_ports {ddram_dq[13]}]
set_property SLEW FAST [get_ports {ddram_dq[13]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[13]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[13]}]

# ddram:0.dq
# Au V2 onboard DDR_DQ14 = B12, bank 15
set_property LOC B12 [get_ports {ddram_dq[14]}]
set_property SLEW FAST [get_ports {ddram_dq[14]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[14]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[14]}]

# ddram:0.dq
# Au V2 onboard DDR_DQ15 = A9, bank 15
set_property LOC A9 [get_ports {ddram_dq[15]}]
set_property SLEW FAST [get_ports {ddram_dq[15]}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_dq[15]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dq[15]}]

# ddram:0.dqs_p
# Au V2 onboard DDR_DQS0_P = B15, bank 15
set_property LOC B15 [get_ports {ddram_dqs_p[0]}]
set_property SLEW FAST [get_ports {ddram_dqs_p[0]}]
set_property IOSTANDARD DIFF_SSTL135 [get_ports {ddram_dqs_p[0]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dqs_p[0]}]

# ddram:0.dqs_p
# Au V2 onboard DDR_DQS1_P = B9, bank 15
set_property LOC B9 [get_ports {ddram_dqs_p[1]}]
set_property SLEW FAST [get_ports {ddram_dqs_p[1]}]
set_property IOSTANDARD DIFF_SSTL135 [get_ports {ddram_dqs_p[1]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dqs_p[1]}]

# ddram:0.dqs_n
# Au V2 onboard DDR_DQS0_N = A15, bank 15
set_property LOC A15 [get_ports {ddram_dqs_n[0]}]
set_property SLEW FAST [get_ports {ddram_dqs_n[0]}]
set_property IOSTANDARD DIFF_SSTL135 [get_ports {ddram_dqs_n[0]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dqs_n[0]}]

# ddram:0.dqs_n
# Au V2 onboard DDR_DQS1_N = A10, bank 15
set_property LOC A10 [get_ports {ddram_dqs_n[1]}]
set_property SLEW FAST [get_ports {ddram_dqs_n[1]}]
set_property IOSTANDARD DIFF_SSTL135 [get_ports {ddram_dqs_n[1]}]
set_property IN_TERM UNTUNED_SPLIT_50 [get_ports {ddram_dqs_n[1]}]

# ddram:0.clk_p
# Au V2 onboard DDR_CK_P = G14, bank 15
set_property LOC G14 [get_ports {ddram_clk_p}]
set_property SLEW FAST [get_ports {ddram_clk_p}]
set_property IOSTANDARD DIFF_SSTL135 [get_ports {ddram_clk_p}]

# ddram:0.clk_n
# Au V2 onboard DDR_CK_N = F14, bank 15
set_property LOC F14 [get_ports {ddram_clk_n}]
set_property SLEW FAST [get_ports {ddram_clk_n}]
set_property IOSTANDARD DIFF_SSTL135 [get_ports {ddram_clk_n}]

# ddram:0.cke
# Au V2 onboard DDR_CKE = D15, bank 15
set_property LOC D15 [get_ports {ddram_cke}]
set_property SLEW FAST [get_ports {ddram_cke}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_cke}]

# ddram:0.odt
# Au V2 onboard DDR_ODT = G11, bank 15
set_property LOC G11 [get_ports {ddram_odt}]
set_property SLEW FAST [get_ports {ddram_odt}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_odt}]

# ddram:0.cs_n
# Au V2 onboard DDR_CS = D16, bank 15
set_property LOC D16 [get_ports {ddram_cs_n}]
set_property SLEW FAST [get_ports {ddram_cs_n}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_cs_n}]

# ddram:0.reset_n
# Au V2 onboard DDR_RESET = D13, bank 15
set_property LOC D13 [get_ports {ddram_reset_n}]
set_property SLEW FAST [get_ports {ddram_reset_n}]
set_property IOSTANDARD SSTL135 [get_ports {ddram_reset_n}]


################################################################################
# MEMS microphone I2S (Br Bank A pins 46..48) - reserved, not yet in the BD
################################################################################

# Br A48 (Pt V2 bottom ball E19) -> Au V2 A48 = F4, bank 35
set_property LOC F4 [get_ports {mic_sclk}]
set_property IOSTANDARD LVCMOS33 [get_ports {mic_sclk}]

# Br A46 (Pt V2 bottom ball D19) -> Au V2 A46 = F3, bank 35
set_property LOC F3 [get_ports {mic_lrclk}]
set_property IOSTANDARD LVCMOS33 [get_ports {mic_lrclk}]

# Br A47 (Pt V2 bottom ball C18) -> Au V2 A47 = F5, bank 35
set_property LOC F5 [get_ports {mic_data}]
set_property IOSTANDARD LVCMOS33 [get_ports {mic_data}]


################################################################################
# CS42448 codec (Br Bank A pins 63..78)
# TDM audio pins are reserved (held idle by the Stage 1 top) until the TDM
# codec stream is added. I2C control goes through axi_iic @ 0x80030000.
################################################################################

# Br A66 (Pt V2 bottom ball B20) -> Au V2 A66 = B2, bank 35
set_property LOC B2 [get_ports {codec_scl}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_scl}]
set_property PULLUP TRUE [get_ports {codec_scl}]

# Br A72 (Pt V2 bottom ball C14) -> Au V2 A72 = C7, bank 35
set_property LOC C7 [get_ports {codec_sda}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_sda}]
set_property PULLUP TRUE [get_ports {codec_sda}]

# Br A70 (Pt V2 bottom ball C15) -> Au V2 A70 = C6, bank 35
set_property LOC C6 [get_ports {codec_mclk}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_mclk}]

# Br A71 (Pt V2 bottom ball G21) -> Au V2 A71 = C3, bank 35
set_property LOC C3 [get_ports {codec_lrclk}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_lrclk}]

# Br A69 (Pt V2 bottom ball G22) -> Au V2 A69 = C2, bank 35
set_property LOC C2 [get_ports {codec_sclk}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_sclk}]

# Br A65 (Pt V2 bottom ball F18) -> Au V2 A65 = E2, bank 35
set_property LOC E2 [get_ports {codec_dout}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_dout}]

# Br A63 (Pt V2 bottom ball E18) -> Au V2 A63 = D1, bank 35
set_property LOC D1 [get_ports {codec_din}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_din}]

# Br A78 (Pt V2 bottom ball E13) -> Au V2 A78 = B7, bank 35
set_property LOC B7 [get_ports {codec_a0}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_a0}]

# Br A76 (Pt V2 bottom ball E14) -> Au V2 A76 = A7, bank 35
set_property LOC A7 [get_ports {codec_a1}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_a1}]

# Br A77 (Pt V2 bottom ball D14) -> Au V2 A77 = B6, bank 35
set_property LOC B6 [get_ports {codec_rst_n}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_rst_n}]


################################################################################
# XPT2046 touch, dedicated SPI (Br Bank B pins 15..18) + PENIRQ (pin 47)
# din/dout are named from the peripheral side: din = MOSI, dout = MISO.
################################################################################

# Br B18 (Pt V2 bottom ball AA5) -> Au V2 B18 = R13, bank 14
set_property LOC R13 [get_ports {touch_cs_n}]
set_property IOSTANDARD LVCMOS33 [get_ports {touch_cs_n}]
set_property PULLUP TRUE [get_ports {touch_cs_n}]

# Br B16 (Pt V2 bottom ball AB5) -> Au V2 B16 = T13, bank 14
set_property LOC T13 [get_ports {touch_miso}]
set_property IOSTANDARD LVCMOS33 [get_ports {touch_miso}]

# Br B17 (Pt V2 bottom ball Y6) -> Au V2 B17 = R6, bank 14
set_property LOC R6 [get_ports {touch_mosi}]
set_property IOSTANDARD LVCMOS33 [get_ports {touch_mosi}]

# Br B15 (Pt V2 bottom ball AA6) -> Au V2 B15 = R7, bank 14
set_property LOC R7 [get_ports {touch_sclk}]
set_property IOSTANDARD LVCMOS33 [get_ports {touch_sclk}]

# Br B47 (Pt V2 bottom ball R4) -> Au V2 B47 = N11, bank 14
set_property LOC N11 [get_ports {touch_penirq_n}]
set_property IOSTANDARD LVCMOS33 [get_ports {touch_penirq_n}]
set_property PULLUP TRUE [get_ports {touch_penirq_n}]


################################################################################
# SD card, 4-bit SDIO (Br Bank B pins 22..30), dynamic_sdio @ 0x80020000
# Card B "dat4" label is the DAT2 line (Br B22 = Au V2 T15).
################################################################################

# Br B27 (Pt V2 bottom ball T6) -> Au V2 B27 = R11, bank 14
set_property LOC R11 [get_ports {sd_clk}]
set_property IOSTANDARD LVCMOS33 [get_ports {sd_clk}]

# Br B29 (Pt V2 bottom ball R6) -> Au V2 B29 = R10, bank 14
set_property LOC R10 [get_ports {sd_cmd}]
set_property IOSTANDARD LVCMOS33 [get_ports {sd_cmd}]
set_property PULLUP TRUE [get_ports {sd_cmd}]

# Br B28 (Pt V2 bottom ball W7) -> Au V2 B28 = R16, bank 14
set_property LOC R16 [get_ports {sd_dat[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sd_dat[0]}]
set_property PULLUP TRUE [get_ports {sd_dat[0]}]

# Br B24 (Pt V2 bottom ball W9) -> Au V2 B24 = T14, bank 14
set_property LOC T14 [get_ports {sd_dat[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sd_dat[1]}]
set_property PULLUP TRUE [get_ports {sd_dat[1]}]

# Br B22 (Pt V2 bottom ball Y9) -> Au V2 B22 = T15, bank 14
set_property LOC T15 [get_ports {sd_dat[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sd_dat[2]}]
set_property PULLUP TRUE [get_ports {sd_dat[2]}]

# Br B30 (Pt V2 bottom ball V7) -> Au V2 B30 = R15, bank 14
set_property LOC R15 [get_ports {sd_dat[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sd_dat[3]}]
set_property PULLUP TRUE [get_ports {sd_dat[3]}]


################################################################################
# ILI9341 display, dedicated SPI (Br Bank B pins 33..36) + control (45..48)
################################################################################

# Br B36 (Pt V2 bottom ball V9) -> Au V2 B36 = M16, bank 14
set_property LOC M16 [get_ports {disp_cs_n}]
set_property IOSTANDARD LVCMOS33 [get_ports {disp_cs_n}]
set_property PULLUP TRUE [get_ports {disp_cs_n}]

# Br B34 (Pt V2 bottom ball V8) -> Au V2 B34 = N16, bank 14
set_property LOC N16 [get_ports {disp_miso}]
set_property IOSTANDARD LVCMOS33 [get_ports {disp_miso}]

# Br B35 (Pt V2 bottom ball U6) -> Au V2 B35 = E6, bank 35
set_property LOC E6 [get_ports {disp_mosi}]
set_property IOSTANDARD LVCMOS33 [get_ports {disp_mosi}]

# Br B33 (Pt V2 bottom ball V5) -> Au V2 B33 = K5, bank 35
set_property LOC K5 [get_ports {disp_sclk}]
set_property IOSTANDARD LVCMOS33 [get_ports {disp_sclk}]

# Br B48 (Pt V2 bottom ball T5) -> Au V2 B48 = D10, bank 15
set_property LOC D10 [get_ports {disp_rst_n}]
set_property IOSTANDARD SSTL135 [get_ports {disp_rst_n}]

# Br B46 (Pt V2 bottom ball U5) -> Au V2 B46 = D9, bank 15
set_property LOC D9 [get_ports {disp_dc}]
set_property IOSTANDARD SSTL135 [get_ports {disp_dc}]

# Br B45 (Pt V2 bottom ball T4) -> Au V2 B45 = N12, bank 14
set_property LOC N12 [get_ports {disp_pwm}]
set_property IOSTANDARD LVCMOS33 [get_ports {disp_pwm}]


################################################################################
# External SPI flash, dedicated SPI (Br Bank B pins 39..42)
# Not the onboard configuration flash (T19/P22/R22/P21/R21).
################################################################################

# Br B42 (Pt V2 bottom ball Y4) -> Au V2 B42 = N13, bank 14
set_property LOC N13 [get_ports {flash_cs_n}]
set_property IOSTANDARD LVCMOS33 [get_ports {flash_cs_n}]
set_property PULLUP TRUE [get_ports {flash_cs_n}]

# Br B40 (Pt V2 bottom ball AA4) -> Au V2 B40 = P13, bank 14
set_property LOC P13 [get_ports {flash_miso}]
set_property IOSTANDARD LVCMOS33 [get_ports {flash_miso}]

# Br B41 (Pt V2 bottom ball V4) -> Au V2 B41 = P10, bank 14
set_property LOC P10 [get_ports {flash_mosi}]
set_property IOSTANDARD LVCMOS33 [get_ports {flash_mosi}]

# Br B39 (Pt V2 bottom ball W4) -> Au V2 B39 = P11, bank 14
set_property LOC P11 [get_ports {flash_sclk}]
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
set_property BITSTREAM.CONFIG.CONFIGRATE 66 [current_design]
set_property BITSTREAM.CONFIG.SPI_BUSWIDTH 4 [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]
