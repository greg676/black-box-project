# build_stage1_blackrock.tcl - Vivado 2025.2 batch build of the BlackRock Stage 1
# block design (blackrock_bd) and board wrapper (blackrock_stage1_top).
#
#   dynamic_mcu_0    greg676:user:dynamic_mcu:1.0   ENABLE_EXT_IRQ=1, STAGE_ID=1
#   axi_dma_0        0x80000000  DDR3 <-> stream loopback, ready for audio
#   axi_gpio_0       0x80010000  codec RST/A0/A1, display RST/DC/PWM, touch PENIRQ
#   dynamic_sdio_0   0x80020000  greg676:user:dynamic_sdio:1.0, 4-bit SDIO
#   axi_iic_codec    0x80030000  CS42448 control
#   axi_spi_disp     0x80040000  ILI9341
#   axi_spi_touch    0x80050000  XPT2046
#   axi_spi_flash    0x80060000  external SPI flash
#
# M_AXI_DP addresses are BD offsets: CPU 0x80000000 + offset.
# Never programs the FPGA.
#
# Usage (PATH must start with /usr/bin:/bin):
#   vivado -mode batch -source build_stage1_blackrock.tcl
# Environment:
#   BLACKROCK_STAGE=validate | synth | impl   (default impl)
#   BLACKROCK_JOBS                           (default 8)
#   DYNAMIC_MCU_REPO, DYNAMIC_SDIO_REPO       (default sibling repos of this repo)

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
set xdc          [file join $repo_root hardware blackrock_ptv2.xdc]

set stage impl
if {[info exists ::env(BLACKROCK_STAGE)]} { set stage $::env(BLACKROCK_STAGE) }
set jobs 8
if {[info exists ::env(BLACKROCK_JOBS)]} { set jobs $::env(BLACKROCK_JOBS) }

set build_dir [file join $repo_root build stage1_blackrock]
set proj_dir  [file join $build_dir project]
set part      xc7a100tfgg484-2

foreach d [list $mcu_ip_repo $sdio_ip_repo] {
    if {![file isdirectory $d]} { error "IP repo not found: $d" }
}

file mkdir $build_dir
create_project -force blackrock_stage1 $proj_dir -part $part
set_property target_language Verilog [current_project]
set_property ip_repo_paths [list $mcu_ip_repo $sdio_ip_repo] [current_project]
update_ip_catalog -rebuild

add_files -norecurse [file join $script_dir blackrock_stage1_top.v]
add_files -fileset constrs_1 -norecurse $xdc

# BIOS ROM / SRAM / identifier init files read by $readmemh inside dynamic_mcu.
foreach f {dynamic_mcu_core_rom.init dynamic_mcu_core_sram.init dynamic_mcu_core_mem.init} {
    add_files -norecurse [file join $ip_hdl $f]
    set_property file_type {Memory Initialization Files} [get_files [file join $ip_hdl $f]]
}
set_property include_dirs [list $ip_hdl] [get_filesets sources_1]

# ---------------------------------------------------------------------------
# Block design
# ---------------------------------------------------------------------------
create_bd_design blackrock_bd

create_bd_port -dir I -type clk -freq_hz 100000000 clk100
set_property CONFIG.ASSOCIATED_RESET {cpu_reset_n} [get_bd_ports clk100]
create_bd_port -dir I -type rst cpu_reset_n
set_property CONFIG.POLARITY ACTIVE_LOW [get_bd_ports cpu_reset_n]
# Console UART. The board top mirrors it to the FTDI (AA21/AA20) and the
# CMSIS-DAP probe UART (D16 TX / E16 RX), as dynamic-mcu Stage 3 does.
create_bd_port -dir O uart_tx
create_bd_port -dir I uart_rx
create_bd_port -dir I jtag_tck
create_bd_port -dir I jtag_tms
create_bd_port -dir I jtag_tdi
create_bd_port -dir O jtag_tdo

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
    CONFIG.ENABLE_EXT_IRQ {1} \
    CONFIG.ENABLE_M_AXI_DP {1} \
    CONFIG.ENABLE_S_AXI_DDR {1} \
    CONFIG.STAGE_ID {1} \
] $mcu

set rst [create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset:5.0 rst_clk100_0]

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

# MCU stream loopback.
set ififo [create_bd_cell -type ip -vlnv xilinx.com:ip:axis_data_fifo:2.0 axis_data_fifo_1]
set_property -dict [list CONFIG.FIFO_DEPTH {16}] $ififo

# SDIO
set sdio [create_bd_cell -type ip -vlnv greg676:user:dynamic_sdio:1.0 dynamic_sdio_0]

# Memory masters -> S_AXI_DDR: axi_dma MM2S, axi_dma S2MM, dynamic_sdio DMA.
set sc_mem [create_bd_cell -type ip -vlnv xilinx.com:ip:smartconnect:1.0 smartconnect_ddr]
set_property -dict [list CONFIG.NUM_SI {3} CONFIG.NUM_MI {1}] $sc_mem

# M_AXI_DP -> 7 peripherals.
set sc_dp [create_bd_cell -type ip -vlnv xilinx.com:ip:smartconnect:1.0 smartconnect_dp]
set_property -dict [list CONFIG.NUM_SI {1} CONFIG.NUM_MI {7}] $sc_dp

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

# ---------------------------------------------------------------------------
# Clocks and resets. Everything runs on the raw 100 MHz clk100 (as Stage 3).
# ---------------------------------------------------------------------------
set clk_pins {dynamic_mcu_0/sys_clk rst_clk100_0/slowest_sync_clk
    axi_dma_0/s_axi_lite_aclk axi_dma_0/m_axi_mm2s_aclk axi_dma_0/m_axi_s2mm_aclk
    axis_data_fifo_0/s_axis_aclk axis_data_fifo_1/s_axis_aclk
    smartconnect_ddr/aclk smartconnect_dp/aclk
    axi_gpio_0/s_axi_aclk axi_iic_codec/s_axi_aclk
    axi_spi_disp/s_axi_aclk axi_spi_disp/ext_spi_clk
    axi_spi_touch/s_axi_aclk axi_spi_touch/ext_spi_clk
    axi_spi_flash/s_axi_aclk axi_spi_flash/ext_spi_clk
    dynamic_sdio_0/sys_clk}
foreach p $clk_pins { connect_bd_net [get_bd_ports clk100] [get_bd_pins $p] }

connect_bd_net [get_bd_ports cpu_reset_n] [get_bd_pins dynamic_mcu_0/sys_rst_n] \
    [get_bd_pins rst_clk100_0/ext_reset_in] [get_bd_pins dynamic_sdio_0/sys_rst_n]

set rst_pins {axi_dma_0/axi_resetn axis_data_fifo_0/s_axis_aresetn axis_data_fifo_1/s_axis_aresetn
    smartconnect_ddr/aresetn smartconnect_dp/aresetn
    axi_gpio_0/s_axi_aresetn axi_iic_codec/s_axi_aresetn
    axi_spi_disp/s_axi_aresetn axi_spi_touch/s_axi_aresetn axi_spi_flash/s_axi_aresetn}
foreach p $rst_pins { connect_bd_net [get_bd_pins rst_clk100_0/peripheral_aresetn] [get_bd_pins $p] }

# MCU board I/O (leds intentionally not exported)
foreach p {uart_tx uart_rx jtag_tck jtag_tms jtag_tdi jtag_tdo
           ddram_a ddram_ba ddram_cas_n ddram_cke ddram_clk_n ddram_clk_p ddram_cs_n
           ddram_dm ddram_dq ddram_dqs_n ddram_dqs_p ddram_odt ddram_ras_n ddram_reset_n ddram_we_n} {
    connect_bd_net [get_bd_ports $p] [get_bd_pins dynamic_mcu_0/$p]
}

# Streams
connect_bd_intf_net [get_bd_intf_pins axi_dma_0/M_AXIS_MM2S] [get_bd_intf_pins axis_data_fifo_0/S_AXIS]
connect_bd_intf_net [get_bd_intf_pins axis_data_fifo_0/M_AXIS] [get_bd_intf_pins axi_dma_0/S_AXIS_S2MM]
connect_bd_intf_net [get_bd_intf_pins dynamic_mcu_0/M_AXIS] [get_bd_intf_pins axis_data_fifo_1/S_AXIS]
connect_bd_intf_net [get_bd_intf_pins axis_data_fifo_1/M_AXIS] [get_bd_intf_pins dynamic_mcu_0/S_AXIS]

# Memory masters -> S_AXI_DDR
connect_bd_intf_net [get_bd_intf_pins axi_dma_0/M_AXI_MM2S] [get_bd_intf_pins smartconnect_ddr/S00_AXI]
connect_bd_intf_net [get_bd_intf_pins axi_dma_0/M_AXI_S2MM] [get_bd_intf_pins smartconnect_ddr/S01_AXI]
connect_bd_intf_net [get_bd_intf_pins dynamic_sdio_0/M_AXI_DMA] [get_bd_intf_pins smartconnect_ddr/S02_AXI]
connect_bd_intf_net [get_bd_intf_pins smartconnect_ddr/M00_AXI] [get_bd_intf_pins dynamic_mcu_0/S_AXI_DDR]

# Peripheral master -> peripherals
connect_bd_intf_net [get_bd_intf_pins dynamic_mcu_0/M_AXI_DP] [get_bd_intf_pins smartconnect_dp/S00_AXI]
connect_bd_intf_net [get_bd_intf_pins smartconnect_dp/M00_AXI] [get_bd_intf_pins axi_dma_0/S_AXI_LITE]
connect_bd_intf_net [get_bd_intf_pins smartconnect_dp/M01_AXI] [get_bd_intf_pins axi_gpio_0/S_AXI]
connect_bd_intf_net [get_bd_intf_pins smartconnect_dp/M02_AXI] [get_bd_intf_pins dynamic_sdio_0/S_AXI]
connect_bd_intf_net [get_bd_intf_pins smartconnect_dp/M03_AXI] [get_bd_intf_pins axi_iic_codec/S_AXI]
connect_bd_intf_net [get_bd_intf_pins smartconnect_dp/M04_AXI] [get_bd_intf_pins axi_spi_disp/AXI_LITE]
connect_bd_intf_net [get_bd_intf_pins smartconnect_dp/M05_AXI] [get_bd_intf_pins axi_spi_touch/AXI_LITE]
connect_bd_intf_net [get_bd_intf_pins smartconnect_dp/M06_AXI] [get_bd_intf_pins axi_spi_flash/AXI_LITE]

# External peripheral interfaces
proc ext_intf {pin name} {
    make_bd_intf_pins_external $pin
    set p [get_bd_intf_ports -of_objects [get_bd_intf_nets -of_objects $pin]]
    set_property name $name $p
}
ext_intf [get_bd_intf_pins axi_iic_codec/IIC] codec_iic
ext_intf [get_bd_intf_pins axi_spi_disp/SPI_0] disp_spi
ext_intf [get_bd_intf_pins axi_spi_touch/SPI_0] touch_spi
ext_intf [get_bd_intf_pins axi_spi_flash/SPI_0] flash_spi
ext_intf [get_bd_intf_pins axi_gpio_0/GPIO] ctrl_gpio
ext_intf [get_bd_intf_pins axi_gpio_0/GPIO2] stat_gpio

foreach p {sd_clk sd_cmd sd_dat} {
    make_bd_pins_external [get_bd_pins dynamic_sdio_0/$p]
    set ep [get_bd_ports -of_objects [get_bd_nets -of_objects [get_bd_pins dynamic_sdio_0/$p]]]
    set_property name $p $ep
}
set cd0 [create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_sd_cd]
set_property -dict [list CONFIG.CONST_WIDTH {1} CONFIG.CONST_VAL {0}] $cd0
connect_bd_net [get_bd_pins xlconstant_sd_cd/dout] [get_bd_pins dynamic_sdio_0/sd_cd]

# ---------------------------------------------------------------------------
# ext_irq[7:0]
#   [0] axi_dma MM2S   [1] axi_dma S2MM   [2] dynamic_sdio   [3] axi_iic codec
#   [4] display SPI    [5] touch SPI      [6] flash SPI      [7] axi_gpio
# ---------------------------------------------------------------------------
set irq_cat [create_bd_cell -type ip -vlnv xilinx.com:ip:xlconcat:2.1 xlconcat_irq]
set_property -dict [list CONFIG.NUM_PORTS {8}] $irq_cat
set irq_src {axi_dma_0/mm2s_introut axi_dma_0/s2mm_introut dynamic_sdio_0/irq axi_iic_codec/iic2intc_irpt
             axi_spi_disp/ip2intc_irpt axi_spi_touch/ip2intc_irpt axi_spi_flash/ip2intc_irpt axi_gpio_0/ip2intc_irpt}
set i 0
foreach s $irq_src {
    connect_bd_net [get_bd_pins $s] [get_bd_pins xlconcat_irq/In$i]
    incr i
}
connect_bd_net [get_bd_pins xlconcat_irq/dout] [get_bd_pins dynamic_mcu_0/ext_irq]

# ---------------------------------------------------------------------------
# Address map
# ---------------------------------------------------------------------------
assign_bd_address
foreach sp [list [get_bd_addr_spaces axi_dma_0/Data_MM2S] [get_bd_addr_spaces axi_dma_0/Data_S2MM] \
                 [get_bd_addr_spaces dynamic_sdio_0/M_AXI_DMA]] {
    foreach s [get_bd_addr_segs -of_objects $sp] {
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
foreach s [get_bd_addr_segs -of_objects [get_bd_addr_spaces dynamic_mcu_0/M_AXI_DP]] {
    set hit 0
    foreach {cell off} [array get periph_off] {
        if {[string match "*/$cell/*" $s] || [string match "$cell/*" $s]} {
            set_property offset $off $s
            set_property range 64K $s
            set hit 1
        }
    }
    if {!$hit} { puts "BLACKROCK: WARNING unassigned peripheral segment $s" }
}
foreach s [get_bd_addr_segs -quiet] {
    puts "BLACKROCK: ADDR $s offset=[get_property offset $s] range=[get_property range $s]"
}

validate_bd_design
save_bd_design
puts "BLACKROCK: BD validated"

make_wrapper -files [get_files blackrock_bd.bd] -top
set wrapper [glob [file join $proj_dir blackrock_stage1.gen sources_1 bd blackrock_bd hdl blackrock_bd_wrapper.v]]
add_files -norecurse $wrapper
set_property top blackrock_stage1_top [current_fileset]
update_compile_order -fileset sources_1

# Show the generated wrapper ports so the board top can be checked against them.
set fh [open $wrapper r]
puts "BLACKROCK: ---- wrapper ----"
puts [read $fh]
close $fh
puts "BLACKROCK: ---- end wrapper ----"

if {$stage eq "validate"} {
    puts "BLACKROCK: DONE (validate only)"
    return
}

launch_runs synth_1 -jobs $jobs
wait_on_run synth_1
puts "BLACKROCK: synth_1 status = [get_property STATUS [get_runs synth_1]]"
if {[get_property PROGRESS [get_runs synth_1]] ne "100%"} { error "synth_1 failed" }
if {$stage eq "synth"} {
    open_run synth_1
    report_utilization -file [file join $build_dir blackrock_stage1_synth_utilization.rpt]
    check_timing -verbose -file [file join $build_dir blackrock_stage1_synth_check_timing.rpt]
    puts "BLACKROCK: DONE (synth only)"
    return
}

launch_runs impl_1 -to_step write_bitstream -jobs $jobs
wait_on_run impl_1
puts "BLACKROCK: impl_1 status = [get_property STATUS [get_runs impl_1]]"
if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} { error "impl_1 failed" }

open_run impl_1
report_timing_summary -file [file join $build_dir blackrock_stage1_timing.rpt]
report_utilization -file [file join $build_dir blackrock_stage1_utilization.rpt]
report_drc -file [file join $build_dir blackrock_stage1_drc.rpt]
report_io -file [file join $build_dir blackrock_stage1_io.rpt]
set bit [glob -nocomplain [file join $proj_dir blackrock_stage1.runs impl_1 *.bit]]
puts "BLACKROCK: bitstream = $bit"
puts "BLACKROCK: DONE"
