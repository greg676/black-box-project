# build_stage1_blackrock_au_v2.tcl - Vivado 2025.2 batch build of the BlackRock
# Stage 1 block design for the Alchitry Au V2 bench board (xc7a35tftg256-2,
# 20,800 LUTs) on the BlackRock wide Br carrier.
#
# Zero Vitis. Never programs the FPGA.
#
#   dynamic_mcu_0    greg676:user:dynamic_mcu:1.0   ENABLE_EXT_IRQ=1, STAGE_ID=1
#   axi_gpio_0       0x80010000  codec RST/A0/A1, display RST/DC/PWM, touch PENIRQ
#   axi_iic_codec    0x80030000  CS42448 control
#   axi_dma_0        0x80000000  DDR3 <-> stream loopback          (ENABLE_DMA)
#   dynamic_sdio_0   0x80020000  greg676:user:dynamic_sdio:1.0     (ENABLE_SDIO)
#   axi_spi_disp     0x80040000  ILI9341                           (ENABLE_SPI)
#   axi_spi_touch    0x80050000  XPT2046                           (ENABLE_SPI)
#   axi_spi_flash    0x80060000  external SPI flash                (ENABLE_SPI)
#
# M_AXI_DP control path: AXI SmartConnect with NUM_MI >= 2 (Stage 1A: NUM_MI=2,
# axi_gpio_0 + axi_iic_codec). A 1x1 SmartConnect must never be used here: it
# narrows S00_AXI_awaddr to the slave aperture and drops address bit 16 (see
# dynamic-mcu stage3_au_v2_ip). The S_AXI_DDR memory path uses AXI Interconnect.
#
# The BD always exports the same external ports. When a block is disabled its
# outputs are tied off with xlconstant and its inputs are left unconnected, so
# blackrock_au_v2_stage1_top.v is the same for every stage.
#
# Usage (PATH must start with /usr/bin:/bin):
#   vivado -mode batch -source build_stage1_blackrock_au_v2.tcl
# Environment:
#   BLACKROCK_STAGE=validate | synth | impl   (default impl)
#   BLACKROCK_JOBS                           (default 8)
#   BLACKROCK_AU_CFG=1A | 1B | 1C | full      (default full)
#       1A   MCU + DDR3 + UART + GPIO + IIC          (DMA=0 SDIO=0 SPI=0)
#       1B   1A + axi_dma                            (DMA=1 SDIO=0 SPI=0)
#       1C   1B + 3x axi_quad_spi                    (DMA=1 SDIO=0 SPI=1)
#       full 1C + dynamic_sdio                       (DMA=1 SDIO=1 SPI=1)
#   ENABLE_DMA, ENABLE_SDIO, ENABLE_SPI = 0|1  override the preset
#   BLACKROCK_BUILD_TAG                      suffix for the build directory
#   DYNAMIC_MCU_REPO, DYNAMIC_SDIO_REPO       (default sibling repos of this repo)
#
# After synth/impl the script writes a hierarchical utilization report so the
# LUT cost of each block can be read against the 20,800 LUT budget.

set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file normalize [file join $script_dir .. ..]]
set projects   [file dirname $repo_root]
set mcu_repo   [file join $projects dynamic-mcu]
set sdio_repo  [file join $projects dynamic-sdio]
if {[info exists ::env(DYNAMIC_MCU_REPO)]}  { set mcu_repo  $::env(DYNAMIC_MCU_REPO) }
if {[info exists ::env(DYNAMIC_SDIO_REPO)]} { set sdio_repo $::env(DYNAMIC_SDIO_REPO) }
set mcu_ip_repo  [file join $mcu_repo ip_repo]
set sdio_ip_repo [file join $sdio_repo ip_repo]
set ip_hdl       [file join $mcu_ip_repo dynamic_mcu_1.0 hdl]
set xdc          [file join $repo_root hardware blackrock_au_v2.xdc]

proc env_or {name default} {
    if {[info exists ::env($name)] && $::env($name) ne ""} { return $::env($name) }
    return $default
}

set stage [env_or BLACKROCK_STAGE impl]
set jobs  [env_or BLACKROCK_JOBS 8]
set cfg   [env_or BLACKROCK_AU_CFG full]
switch -- $cfg {
    1A      { set d_dma 0; set d_sdio 0; set d_spi 0 }
    1B      { set d_dma 1; set d_sdio 0; set d_spi 0 }
    1C      { set d_dma 1; set d_sdio 0; set d_spi 1 }
    full    { set d_dma 1; set d_sdio 1; set d_spi 1 }
    default { error "BLACKROCK_AU_CFG must be 1A, 1B, 1C or full (got $cfg)" }
}
set en_dma  [env_or ENABLE_DMA  $d_dma]
set en_sdio [env_or ENABLE_SDIO $d_sdio]
set en_spi  [env_or ENABLE_SPI  $d_spi]
foreach v [list $en_dma $en_sdio $en_spi] {
    if {$v ni {0 1}} { error "ENABLE_DMA/ENABLE_SDIO/ENABLE_SPI must be 0 or 1" }
}
set tag [env_or BLACKROCK_BUILD_TAG "${cfg}_dma${en_dma}_sdio${en_sdio}_spi${en_spi}"]
set build_dir [file join $repo_root build stage1_blackrock_au_v2 $tag]
set proj_dir  [file join $build_dir project]
set proj_name blackrock_au_v2_stage1
set part      xc7a35tftg256-2
set bd_name   blackrock_au_v2_bd

puts "BLACKROCK-AU: part=$part cfg=$cfg ENABLE_DMA=$en_dma ENABLE_SDIO=$en_sdio ENABLE_SPI=$en_spi stage=$stage"
puts "BLACKROCK-AU: build_dir=$build_dir"

if {![file isdirectory $mcu_ip_repo]} { error "IP repo not found: $mcu_ip_repo" }
if {$en_sdio && ![file isdirectory $sdio_ip_repo]} { error "IP repo not found: $sdio_ip_repo" }

file mkdir $build_dir
create_project -force $proj_name $proj_dir -part $part
set_property target_language Verilog [current_project]
set repos [list $mcu_ip_repo]
if {[file isdirectory $sdio_ip_repo]} { lappend repos $sdio_ip_repo }
set_property ip_repo_paths $repos [current_project]
update_ip_catalog -rebuild

add_files -norecurse [file join $script_dir blackrock_au_v2_stage1_top.v]
# Stage 1A safety: disp_dc (Br B46 = D9) and disp_rst_n (Br B48 = D10) sit in
# bank 15 (1.35 V DDR3L rail). They are left out of the Stage 1A top and XDC so
# those bank 15 pins stay unused.
if {$cfg eq "1A"} {
    set xdc_1a [file join $build_dir blackrock_au_v2_stage1a.xdc]
    set fi [open $xdc r]
    set fo [open $xdc_1a w]
    set skip 0
    foreach line [split [read $fi] "
"] {
        if {[regexp {get_ports \{(disp_dc|disp_rst_n)\}} $line]} { set skip 1 }
        if {$skip} {
            puts $fo "# Stage 1A omitted (bank 15, 1.35 V): $line"
            if {[string trim $line] eq ""} { set skip 0 }
            continue
        }
        puts $fo $line
    }
    close $fi
    close $fo
    set xdc $xdc_1a
    set_property verilog_define {BLACKROCK_AU_STAGE1A} [get_filesets sources_1]
    puts "BLACKROCK-AU: Stage 1A XDC (disp_dc/disp_rst_n omitted) = $xdc"
}
add_files -fileset constrs_1 -norecurse $xdc

# BIOS ROM / SRAM / identifier init files read by $readmemh inside dynamic_mcu.
foreach f {dynamic_mcu_core_rom.init dynamic_mcu_core_sram.init dynamic_mcu_core_mem.init} {
    add_files -norecurse [file join $ip_hdl $f]
    set_property file_type {Memory Initialization Files} [get_files [file join $ip_hdl $f]]
}
set_property include_dirs [list $ip_hdl] [get_filesets sources_1]

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
proc const_cell {name width value} {
    set c [create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 $name]
    set_property -dict [list CONFIG.CONST_WIDTH $width CONFIG.CONST_VAL $value] $c
    return $c
}

proc ext_pin {pin name} {
    make_bd_pins_external $pin
    set ep [get_bd_ports -of_objects [get_bd_nets -of_objects $pin]]
    set_property name $name $ep
}

proc tied_out {name width value} {
    if {$width > 1} {
        create_bd_port -dir O -from [expr {$width - 1}] -to 0 $name
    } else {
        create_bd_port -dir O $name
    }
    set c [const_cell xlconst_tie_$name $width $value]
    connect_bd_net [get_bd_pins $c/dout] [get_bd_ports $name]
}

proc open_in {name width} {
    if {$width > 1} {
        create_bd_port -dir I -from [expr {$width - 1}] -to 0 $name
    } else {
        create_bd_port -dir I $name
    }
}

proc ext_intf {pin name} {
    make_bd_intf_pins_external $pin
    set p [get_bd_intf_ports -of_objects [get_bd_intf_nets -of_objects $pin]]
    set_property name $name $p
}

# Disabled AXI SPI: same split ports make_bd_intf_pins_external creates for SPI_0.
proc tied_spi {prefix} {
    open_in  ${prefix}_spi_io0_i 1
    tied_out ${prefix}_spi_io0_o 1 1
    tied_out ${prefix}_spi_io0_t 1 1
    open_in  ${prefix}_spi_io1_i 1
    tied_out ${prefix}_spi_io1_o 1 1
    tied_out ${prefix}_spi_io1_t 1 1
    open_in  ${prefix}_spi_sck_i 1
    tied_out ${prefix}_spi_sck_o 1 0
    tied_out ${prefix}_spi_sck_t 1 0
    open_in  ${prefix}_spi_ss_i 1
    tied_out ${prefix}_spi_ss_o 1 1
    tied_out ${prefix}_spi_ss_t 1 0
}

# ---------------------------------------------------------------------------
# Block design
# ---------------------------------------------------------------------------
create_bd_design $bd_name

create_bd_port -dir I -type clk -freq_hz 100000000 clk100
set_property CONFIG.ASSOCIATED_RESET {cpu_reset_n} [get_bd_ports clk100]
create_bd_port -dir I -type rst cpu_reset_n
set_property CONFIG.POLARITY ACTIVE_LOW [get_bd_ports cpu_reset_n]
# Console UART. The board top mirrors it to the FTDI (P16/P15) and the
# CMSIS-DAP probe UART (Br A9 = J1 TX / Br A11 = K1 RX).
create_bd_port -dir O uart_tx
create_bd_port -dir I uart_rx

create_bd_port -dir O -from 13 -to 0 ddram_a
create_bd_port -dir O -from 2 -to 0 ddram_ba
create_bd_port -dir O ddram_cas_n
create_bd_port -dir O ddram_cke
create_bd_port -dir O -type clk ddram_clk_n
create_bd_port -dir O -type clk ddram_clk_p
create_bd_port -dir O ddram_cs_n
create_bd_port -dir O -from 1 -to 0 ddram_dm
create_bd_port -dir IO -from 15 -to 0 ddram_dq
create_bd_port -dir IO -from 1 -to 0 ddram_dqs_n
create_bd_port -dir IO -from 1 -to 0 ddram_dqs_p
create_bd_port -dir O ddram_odt
create_bd_port -dir O ddram_ras_n
create_bd_port -dir O ddram_reset_n
create_bd_port -dir O ddram_we_n

# dynamic_mcu. The MCU LEDs are left internal: the board wrapper drives the
# LED ID 4 pattern and the Stage ID itself.
set mcu [create_bd_cell -type ip -vlnv greg676:user:dynamic_mcu:1.0 dynamic_mcu_0]
set_property -dict [list \
    CONFIG.ENABLE_JTAG {0}     CONFIG.ENABLE_EXT_IRQ {1} \
    CONFIG.ENABLE_M_AXI_DP {1} \
    CONFIG.ENABLE_S_AXI_DDR {1} \
    CONFIG.STAGE_ID {1} \
] $mcu

set rst [create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset:5.0 rst_clk100_0]

# MCU stream loopback.
set ififo [create_bd_cell -type ip -vlnv xilinx.com:ip:axis_data_fifo:2.0 axis_data_fifo_1]
set_property -dict [list CONFIG.FIFO_DEPTH {16}] $ififo

if {$en_dma} {
    # AXI DMA, simple mode, 64-bit memory ports to match S_AXI_DDR (as Stage 3).
    set dma [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_dma:7.1 axi_dma_0]
    set_property -dict [list \
        CONFIG.c_include_sg {0} \
        CONFIG.c_sg_length_width {26} \
        CONFIG.c_include_mm2s {1} \
        CONFIG.c_include_s2mm {1} \
        CONFIG.c_m_axi_mm2s_data_width {64} \
        CONFIG.c_m_axi_s2mm_data_width {64} \
        CONFIG.c_m_axis_mm2s_tdata_width {64} \
        CONFIG.c_s_axis_s2mm_tdata_width {64} \
        CONFIG.c_mm2s_burst_size {64} \
        CONFIG.c_s2mm_burst_size {64} \
        CONFIG.c_include_mm2s_dre {0} \
        CONFIG.c_include_s2mm_dre {0} \
    ] $dma
    # DDR3 -> MM2S -> stream FIFO -> S2MM -> DDR3 loopback (audio path placeholder).
    set dfifo [create_bd_cell -type ip -vlnv xilinx.com:ip:axis_data_fifo:2.0 axis_data_fifo_0]
    set_property -dict [list CONFIG.FIFO_DEPTH {512}] $dfifo
}

if {$en_sdio} {
    set sdio [create_bd_cell -type ip -vlnv greg676:user:dynamic_sdio:1.0 dynamic_sdio_0]
}

# Memory masters -> S_AXI_DDR: axi_dma MM2S, axi_dma S2MM, dynamic_sdio DMA.
set mem_masters {}
if {$en_dma}  { lappend mem_masters axi_dma_0/M_AXI_MM2S axi_dma_0/M_AXI_S2MM }
if {$en_sdio} { lappend mem_masters dynamic_sdio_0/M_AXI_DMA }
set n_mem [llength $mem_masters]
if {$n_mem > 1} {
    set ic_mem [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 axi_ic_ddr]
    set_property -dict [list CONFIG.NUM_SI $n_mem CONFIG.NUM_MI {1}] $ic_mem
}

# Control GPIO: ch1 outputs (8), ch2 inputs (2), interrupt on.
set gpio [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio:2.0 axi_gpio_0]
set_property -dict [list \
    CONFIG.C_GPIO_WIDTH {8} \
    CONFIG.C_ALL_OUTPUTS {1} \
    CONFIG.C_DOUT_DEFAULT {0x00000000} \
    CONFIG.C_IS_DUAL {1} \
    CONFIG.C_GPIO2_WIDTH {2} \
    CONFIG.C_ALL_INPUTS_2 {1} \
    CONFIG.C_INTERRUPT_PRESENT {1} \
] $gpio

# CS42448 I2C
set iic [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_iic:2.1 axi_iic_codec]

# SPI masters, standard SPI, one slave each.
if {$en_spi} {
    foreach {cell ratio} {axi_spi_disp 4 axi_spi_touch 32 axi_spi_flash 2} {
        set c [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_quad_spi:3.2 $cell]
        set_property -dict [list \
            CONFIG.C_SPI_MODE {0} \
            CONFIG.C_NUM_SS_BITS {1} \
            CONFIG.C_SCK_RATIO $ratio \
            CONFIG.C_FIFO_DEPTH {16} \
            CONFIG.C_USE_STARTUP {0} \
            CONFIG.C_USE_STARTUP_INT {0} \
        ] $c
    }
}

# M_AXI_DP -> AXI4-Lite peripherals (only those enabled).
set periph {}
if {$en_dma}  { lappend periph axi_dma_0/S_AXI_LITE }
lappend periph axi_gpio_0/S_AXI
if {$en_sdio} { lappend periph dynamic_sdio_0/S_AXI }
lappend periph axi_iic_codec/S_AXI
if {$en_spi}  { lappend periph axi_spi_disp/AXI_LITE axi_spi_touch/AXI_LITE axi_spi_flash/AXI_LITE }
set n_dp [llength $periph]
if {$n_dp < 2} { error "M_AXI_DP needs at least 2 peripherals (no 1x1 SmartConnect)" }
set ic_dp [create_bd_cell -type ip -vlnv xilinx.com:ip:smartconnect:1.0 axi_smc_dp]
set_property -dict [list CONFIG.NUM_SI {1} CONFIG.NUM_MI $n_dp] $ic_dp

# ---------------------------------------------------------------------------
# Clocks and resets. Everything runs on the raw 100 MHz clk100 (as Stage 3).
# ---------------------------------------------------------------------------
set clk_pins {dynamic_mcu_0/sys_clk rst_clk100_0/slowest_sync_clk
    axis_data_fifo_1/s_axis_aclk
    axi_smc_dp/aclk
    axi_gpio_0/s_axi_aclk axi_iic_codec/s_axi_aclk}
if {$en_dma} {
    lappend clk_pins axi_dma_0/s_axi_lite_aclk axi_dma_0/m_axi_mm2s_aclk axi_dma_0/m_axi_s2mm_aclk \
        axis_data_fifo_0/s_axis_aclk
}
if {$en_spi} {
    lappend clk_pins axi_spi_disp/s_axi_aclk axi_spi_disp/ext_spi_clk \
        axi_spi_touch/s_axi_aclk axi_spi_touch/ext_spi_clk \
        axi_spi_flash/s_axi_aclk axi_spi_flash/ext_spi_clk
}
if {$en_sdio} { lappend clk_pins dynamic_sdio_0/sys_clk }
if {$n_mem > 1} {
    lappend clk_pins axi_ic_ddr/ACLK axi_ic_ddr/M00_ACLK
    for {set i 0} {$i < $n_mem} {incr i} { lappend clk_pins [format "axi_ic_ddr/S%02d_ACLK" $i] }
}
foreach p $clk_pins { connect_bd_net [get_bd_ports clk100] [get_bd_pins $p] }

set rst_in [list [get_bd_pins dynamic_mcu_0/sys_rst_n] [get_bd_pins rst_clk100_0/ext_reset_in]]
if {$en_sdio} { lappend rst_in [get_bd_pins dynamic_sdio_0/sys_rst_n] }
connect_bd_net [get_bd_ports cpu_reset_n] {*}$rst_in

set rst_pins {axis_data_fifo_1/s_axis_aresetn axi_smc_dp/aresetn
    axi_gpio_0/s_axi_aresetn axi_iic_codec/s_axi_aresetn}
if {$en_dma} {
    lappend rst_pins axi_dma_0/axi_resetn axis_data_fifo_0/s_axis_aresetn
}
if {$en_spi} {
    lappend rst_pins axi_spi_disp/s_axi_aresetn axi_spi_touch/s_axi_aresetn axi_spi_flash/s_axi_aresetn
}
if {$n_mem > 1} {
    lappend rst_pins axi_ic_ddr/ARESETN axi_ic_ddr/M00_ARESETN
    for {set i 0} {$i < $n_mem} {incr i} { lappend rst_pins [format "axi_ic_ddr/S%02d_ARESETN" $i] }
}
foreach p $rst_pins { connect_bd_net [get_bd_pins rst_clk100_0/peripheral_aresetn] [get_bd_pins $p] }

# MCU board I/O (leds intentionally not exported)
foreach p {uart_tx uart_rx
           ddram_a ddram_ba ddram_cas_n ddram_cke ddram_clk_n ddram_clk_p ddram_cs_n
           ddram_dm ddram_dq ddram_dqs_n ddram_dqs_p ddram_odt ddram_ras_n ddram_reset_n ddram_we_n} {
    connect_bd_net [get_bd_ports $p] [get_bd_pins dynamic_mcu_0/$p]
}

# Streams
connect_bd_intf_net [get_bd_intf_pins dynamic_mcu_0/M_AXIS] [get_bd_intf_pins axis_data_fifo_1/S_AXIS]
connect_bd_intf_net [get_bd_intf_pins axis_data_fifo_1/M_AXIS] [get_bd_intf_pins dynamic_mcu_0/S_AXIS]
if {$en_dma} {
    connect_bd_intf_net [get_bd_intf_pins axi_dma_0/M_AXIS_MM2S] [get_bd_intf_pins axis_data_fifo_0/S_AXIS]
    connect_bd_intf_net [get_bd_intf_pins axis_data_fifo_0/M_AXIS] [get_bd_intf_pins axi_dma_0/S_AXIS_S2MM]
}

# Memory masters -> S_AXI_DDR
if {$n_mem == 0} {
    puts "BLACKROCK-AU: no memory master; dynamic_mcu S_AXI_DDR left unconnected"
} elseif {$n_mem == 1} {
    connect_bd_intf_net [get_bd_intf_pins [lindex $mem_masters 0]] [get_bd_intf_pins dynamic_mcu_0/S_AXI_DDR]
} else {
    set i 0
    foreach m $mem_masters {
        connect_bd_intf_net [get_bd_intf_pins $m] [get_bd_intf_pins [format "axi_ic_ddr/S%02d_AXI" $i]]
        incr i
    }
    connect_bd_intf_net [get_bd_intf_pins axi_ic_ddr/M00_AXI] [get_bd_intf_pins dynamic_mcu_0/S_AXI_DDR]
}

# Peripheral master -> peripherals
connect_bd_intf_net [get_bd_intf_pins dynamic_mcu_0/M_AXI_DP] [get_bd_intf_pins axi_smc_dp/S00_AXI]
set i 0
foreach s $periph {
    connect_bd_intf_net [get_bd_intf_pins [format "axi_smc_dp/M%02d_AXI" $i]] [get_bd_intf_pins $s]
    incr i
}

# ---------------------------------------------------------------------------
# External peripheral interfaces (always exported)
# ---------------------------------------------------------------------------
ext_intf [get_bd_intf_pins axi_iic_codec/IIC] codec_iic
ext_intf [get_bd_intf_pins axi_gpio_0/GPIO] ctrl_gpio
ext_intf [get_bd_intf_pins axi_gpio_0/GPIO2] stat_gpio

if {$en_spi} {
    ext_intf [get_bd_intf_pins axi_spi_disp/SPI_0] disp_spi
    ext_intf [get_bd_intf_pins axi_spi_touch/SPI_0] touch_spi
    ext_intf [get_bd_intf_pins axi_spi_flash/SPI_0] flash_spi
} else {
    tied_spi disp
    tied_spi touch
    tied_spi flash
}

if {$en_sdio} {
    foreach p {sd_clk sd_cmd sd_dat} {
        ext_pin [get_bd_pins dynamic_sdio_0/$p] $p
    }
    set cd0 [const_cell xlconstant_sd_cd 1 0]
    connect_bd_net [get_bd_pins xlconstant_sd_cd/dout] [get_bd_pins dynamic_sdio_0/sd_cd]
} else {
    tied_out sd_clk 1 0
    create_bd_port -dir IO sd_cmd
    create_bd_port -dir IO -from 3 -to 0 sd_dat
}

# ---------------------------------------------------------------------------
# ext_irq[7:0]
#   [0] axi_dma MM2S   [1] axi_dma S2MM   [2] dynamic_sdio   [3] axi_iic codec
#   [4] display SPI    [5] touch SPI      [6] flash SPI      [7] axi_gpio
# Disabled sources are tied to 0.
# ---------------------------------------------------------------------------
set irq_cat [create_bd_cell -type ip -vlnv xilinx.com:ip:xlconcat:2.1 xlconcat_irq]
set_property -dict [list CONFIG.NUM_PORTS {8}] $irq_cat
set irq_zero [const_cell xlconst_irq0 1 0]
set irq_src [list DMA0 DMA1 SDIO axi_iic_codec/iic2intc_irpt SPI0 SPI1 SPI2 axi_gpio_0/ip2intc_irpt]
if {$en_dma}  { lset irq_src 0 axi_dma_0/mm2s_introut; lset irq_src 1 axi_dma_0/s2mm_introut }
if {$en_sdio} { lset irq_src 2 dynamic_sdio_0/irq }
if {$en_spi}  { lset irq_src 4 axi_spi_disp/ip2intc_irpt; lset irq_src 5 axi_spi_touch/ip2intc_irpt; lset irq_src 6 axi_spi_flash/ip2intc_irpt }
set i 0
foreach s $irq_src {
    if {$s in {DMA0 DMA1 SDIO SPI0 SPI1 SPI2}} {
        connect_bd_net [get_bd_pins xlconst_irq0/dout] [get_bd_pins xlconcat_irq/In$i]
    } else {
        connect_bd_net [get_bd_pins $s] [get_bd_pins xlconcat_irq/In$i]
    }
    incr i
}
connect_bd_net [get_bd_pins xlconcat_irq/dout] [get_bd_pins dynamic_mcu_0/ext_irq]

# ---------------------------------------------------------------------------
# Address map (same offsets as the Pt V2 Stage 1 BD)
# ---------------------------------------------------------------------------
assign_bd_address
set mem_spaces {}
if {$en_dma}  { lappend mem_spaces axi_dma_0/Data_MM2S axi_dma_0/Data_S2MM }
if {$en_sdio} { lappend mem_spaces dynamic_sdio_0/M_AXI_DMA }
foreach sp $mem_spaces {
    foreach s [get_bd_addr_segs -of_objects [get_bd_addr_spaces $sp]] {
        set_property offset 0x40000000 $s
        set_property range 256M $s
    }
}
array set periph_off {
    axi_dma_0      0x00000000
    axi_gpio_0     0x00010000
    dynamic_sdio_0 0x00020000
    axi_iic_codec  0x00030000
    axi_spi_disp   0x00040000
    axi_spi_touch  0x00050000
    axi_spi_flash  0x00060000
}
# Park every peripheral segment at a distinct high offset first so the final
# assignments below never collide with SmartConnect's auto-assigned defaults.
set park 0x01000000
foreach s [get_bd_addr_segs -of_objects [get_bd_addr_spaces dynamic_mcu_0/M_AXI_DP]] {
    set_property offset $park $s
    set park [format 0x%08X [expr {$park + 0x00010000}]]
}
foreach s [get_bd_addr_segs -of_objects [get_bd_addr_spaces dynamic_mcu_0/M_AXI_DP]] {
    set hit 0
    foreach {cell off} [array get periph_off] {
        # SmartConnect names the master-side segments SEG_<cell>_Reg.
        if {[string match "*/$cell/*" $s] || [string match "$cell/*" $s] || [string match "*/SEG_${cell}_*" $s]} {
            set_property offset $off $s
            set_property range 64K $s
            set hit 1
        }
    }
    if {!$hit} { puts "BLACKROCK-AU: WARNING unassigned peripheral segment $s" }
}
foreach s [get_bd_addr_segs -quiet] {
    puts "BLACKROCK-AU: ADDR $s offset=[get_property offset $s] range=[get_property range $s]"
}

validate_bd_design
save_bd_design
puts "BLACKROCK-AU: BD validated"

make_wrapper -files [get_files $bd_name.bd] -top
set wrapper [glob [file join $proj_dir $proj_name.gen sources_1 bd $bd_name hdl ${bd_name}_wrapper.v]]
add_files -norecurse $wrapper
set_property top blackrock_au_v2_stage1_top [current_fileset]
update_compile_order -fileset sources_1

# Show the generated wrapper ports so the board top can be checked against them.
set fh [open $wrapper r]
puts "BLACKROCK-AU: ---- wrapper ----"
puts [read $fh]
close $fh
puts "BLACKROCK-AU: ---- end wrapper ----"

proc utilization_reports {build_dir tag} {
    report_utilization -file [file join $build_dir blackrock_au_v2_${tag}_utilization.rpt]
    report_utilization -hierarchical -hierarchical_depth 4 \
        -file [file join $build_dir blackrock_au_v2_${tag}_utilization_hier.rpt]
    puts "BLACKROCK-AU: utilization reports written to $build_dir"
}

if {$stage eq "validate"} {
    puts "BLACKROCK-AU: DONE (validate only)"
    return
}

launch_runs synth_1 -jobs $jobs
wait_on_run synth_1
puts "BLACKROCK-AU: synth_1 status = [get_property STATUS [get_runs synth_1]]"
if {[get_property PROGRESS [get_runs synth_1]] ne "100%"} { error "synth_1 failed" }
open_run synth_1
utilization_reports $build_dir synth
if {$stage eq "synth"} {
    check_timing -verbose -file [file join $build_dir blackrock_au_v2_synth_check_timing.rpt]
    puts "BLACKROCK-AU: DONE (synth only)"
    return
}

launch_runs impl_1 -to_step write_bitstream -jobs $jobs
wait_on_run impl_1
puts "BLACKROCK-AU: impl_1 status = [get_property STATUS [get_runs impl_1]]"
if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} { error "impl_1 failed" }

open_run impl_1
report_timing_summary -file [file join $build_dir blackrock_au_v2_timing.rpt]
utilization_reports $build_dir impl
report_drc -file [file join $build_dir blackrock_au_v2_drc.rpt]
report_io -file [file join $build_dir blackrock_au_v2_io.rpt]
set bit [glob -nocomplain [file join $proj_dir $proj_name.runs impl_1 *.bit]]
puts "BLACKROCK-AU: bitstream = $bit"
puts "BLACKROCK-AU: DONE"
