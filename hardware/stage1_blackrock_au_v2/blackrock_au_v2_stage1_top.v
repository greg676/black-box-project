// blackrock_au_v2_stage1_top.v - BlackRock Stage 1 board wrapper for the
// Alchitry Au V2 (xc7a35tftg256-2) bench board on the BlackRock wide Br carrier
// (Au V2 top-side connectors mate with the Br bottom-side connectors).
// Wraps the IP Integrator design blackrock_au_v2_bd built by
// build_stage1_blackrock_au_v2.tcl (dynamic_mcu + AXI Interconnect + optional
// axi_dma / dynamic_sdio / axi_iic / 3x axi_quad_spi + axi_gpio).
//
// The BD always exports the same external ports, whatever ENABLE_DMA,
// ENABLE_SDIO and ENABLE_SPI are set to (disabled blocks have their ports tied
// off inside the BD), so this wrapper is identical for Stage 1A/1B/1C.
//
// Au V2 caution: disp_dc (Br B46 = D9) and disp_rst_n (Br B48 = D10) are in
// bank 15 at 1.35 V. See docs/PIN-MAP-AU-V2.md.
// Stage 1A (build defines BLACKROCK_AU_STAGE1A): disp_dc and disp_rst_n are
// omitted from this wrapper entirely, so D9/D10 stay unused.
//
// Clocking follows the silicon-verified dynamic-mcu Au V2 Stage 3 wrapper:
// board PLLE2_BASE + BUFG, and a pll_locked-gated reset synchronizer feeding
// the block design. JTAG is disabled in the BD (ENABLE_JTAG=0); the Br JTAG
// pins and jtag_ext_rstn are left as unused inputs.
//
// LEDs (driven here, not by the MCU):
//   leds[0]   (K13) LED ID 4: 4 quick blinks (80 ms on / 80 ms off each),
//                   then a 500 ms off pause, repeating. Clocked by 100 MHz clk100.
//   leds[1]   (K12) lit while the board reset is released (cpu_reset_n = 1).
//                   dynamic_mcu does not export its PLL lock, so this is the
//                   closest live status available at the wrapper.
//   leds[2]   (L14) spare, off
//   leds[3]   (L13) spare, off
//   leds[7:4] (P14 M12 M14 M15) Stage ID = 0001 (leds[4] = LSB = 1)
//
// Bidirectional pads (I2C, flash MOSI) get IOBUFs here; the BD exports
// the split _i/_o/_t signals.
`timescale 1ns / 1ps

module blackrock_au_v2_stage1_top (
    input  wire        clk100,
    input  wire        cpu_reset_n,

    output wire        ftdi_uart_tx,
    input  wire        ftdi_uart_rx,
    output wire        probe_uart_tx,   // CMSIS-DAP probe UART TX, Br A9 = Au V2 J1
    input  wire        probe_uart_rx,   // CMSIS-DAP probe UART RX, Br A11 = Au V2 K1, pulled up

    input  wire        jtag_tck,
    input  wire        jtag_tms,
    input  wire        jtag_tdi,
    output wire        jtag_tdo,
    input  wire        jtag_ext_rstn,   // Bank A pin 12, reserved (pulled up)

    output wire [7:0]  leds,

    // DDR3
    output wire [13:0] ddram_a,
    output wire [2:0]  ddram_ba,
    output wire        ddram_cas_n,
    output wire        ddram_cke,
    output wire        ddram_clk_n,
    output wire        ddram_clk_p,
    output wire        ddram_cs_n,
    output wire [1:0]  ddram_dm,
    inout  wire [15:0] ddram_dq,
    inout  wire [1:0]  ddram_dqs_n,
    inout  wire [1:0]  ddram_dqs_p,
    output wire        ddram_odt,
    output wire        ddram_ras_n,
    output wire        ddram_reset_n,
    output wire        ddram_we_n,

    // MEMS mic I2S (reserved until the I2S receiver is added)
    output wire        mic_sclk,
    output wire        mic_lrclk,
    input  wire        mic_data,

    // CS42448 control
    inout  wire        codec_scl,
    inout  wire        codec_sda,
    output wire        codec_rst_n,
    output wire        codec_a0,
    output wire        codec_a1,
    // CS42448 TDM audio (reserved until the TDM stream is added)
    output wire        codec_mclk,
    output wire        codec_sclk,
    output wire        codec_lrclk,
    output wire        codec_dout,
    input  wire        codec_din,

    // ILI9341 display
    output wire        disp_sclk,
    output wire        disp_mosi,
    input  wire        disp_miso,
    output wire        disp_cs_n,
`ifndef BLACKROCK_AU_STAGE1A
    output wire        disp_rst_n,
    output wire        disp_dc,
`endif
    output wire        disp_pwm,

    // XPT2046 touch
    output wire        touch_sclk,
    output wire        touch_mosi,
    input  wire        touch_miso,
    output wire        touch_cs_n,
    input  wire        touch_penirq_n,

    // External SPI flash
    output wire        flash_sclk,
    inout  wire        flash_mosi,
    input  wire        flash_miso,
    output wire        flash_cs_n,

    // SD card, 4-bit SDIO
    output wire        sd_clk,
    inout  wire        sd_cmd,
    inout  wire [3:0]  sd_dat
);

    // -----------------------------------------------------------------------
    // Console UART mirrored to the FTDI (P16/P15) and the CMSIS-DAP probe
    // (Br A9 = J1 TX / Br A11 = K1 RX), exactly as dynamic-mcu Stage 3: TX goes to both, and the two
    // RX lines are AND-combined so either console can type while the other
    // idles high.
    // -----------------------------------------------------------------------
    wire uart_tx;
    wire uart_rx = ftdi_uart_rx & probe_uart_rx;
    assign ftdi_uart_tx  = uart_tx;
    assign probe_uart_tx = uart_tx;

    // -----------------------------------------------------------------------
    // Reserved pins held idle
    // -----------------------------------------------------------------------
    assign mic_sclk    = 1'b0;
    assign mic_lrclk   = 1'b0;
    assign codec_mclk  = 1'b0;
    assign codec_sclk  = 1'b0;
    assign codec_lrclk = 1'b0;
    assign codec_dout  = 1'b0;

    // -----------------------------------------------------------------------
    // Tristate pads
    // -----------------------------------------------------------------------
    // axi_iic IIC is exported by the BD wrapper as inout codec_iic_scl_io /
    // codec_iic_sda_io (IOBUFs inside the wrapper), passed straight through.

    // SDIO pads are inout on dynamic_sdio (IOBUFs inside the IP), passed straight through.

    // SPI: io0 = MOSI (driven by master), io1 = MISO (read by master).
    wire disp_io0_o, disp_io0_t, disp_io1_i, disp_sck_o, disp_sck_t, disp_ss_o, disp_ss_t;
    wire touch_io0_o, touch_io0_t, touch_io1_i, touch_sck_o, touch_sck_t, touch_ss_o, touch_ss_t;
    wire flash_io0_i, flash_io0_o, flash_io0_t, flash_io1_i, flash_sck_o, flash_sck_t, flash_ss_o, flash_ss_t;

    assign disp_sclk  = disp_sck_t  ? 1'b0 : disp_sck_o;
    assign disp_mosi  = disp_io0_t  ? 1'b1 : disp_io0_o;
    assign disp_cs_n  = disp_ss_t   ? 1'b1 : disp_ss_o;
    assign disp_io1_i = disp_miso;

    assign touch_sclk  = touch_sck_t ? 1'b0 : touch_sck_o;
    assign touch_mosi  = touch_io0_t ? 1'b1 : touch_io0_o;
    assign touch_cs_n  = touch_ss_t  ? 1'b1 : touch_ss_o;
    assign touch_io1_i = touch_miso;

    // Flash keeps a real IOBUF on IO0 so the core can release it.
    IOBUF iobuf_flash_mosi (.I(flash_io0_o), .O(flash_io0_i), .T(flash_io0_t), .IO(flash_mosi));
    assign flash_sclk  = flash_sck_t ? 1'b0 : flash_sck_o;
    assign flash_cs_n  = flash_ss_t  ? 1'b1 : flash_ss_o;
    assign flash_io1_i = flash_miso;

    // -----------------------------------------------------------------------
    // Block design
    // -----------------------------------------------------------------------
    wire [7:0] gpio_out;
    wire [1:0] gpio_in;

    // ctrl_gpio (axi_gpio channel 1) bit assignment:
    //   [0] codec_rst_n  [1] codec_a0  [2] codec_a1
    //   [3] disp_rst_n   [4] disp_dc   [5] disp_pwm   [7:6] spare
    assign codec_rst_n = gpio_out[0];
    assign codec_a0    = gpio_out[1];
    assign codec_a1    = gpio_out[2];
`ifndef BLACKROCK_AU_STAGE1A
    assign disp_rst_n  = gpio_out[3];
    assign disp_dc     = gpio_out[4];
`endif
    assign disp_pwm    = gpio_out[5];

    // stat_gpio (axi_gpio channel 2): [0] touch PENIRQ (active low), [1] spare.
    reg [1:0] penirq_sync = 2'b11;
    always @(posedge clk100) penirq_sync <= {penirq_sync[0], touch_penirq_n};
    assign gpio_in = {1'b0, penirq_sync[1]};

    // JTAG disabled (ENABLE_JTAG=0): drive TDO inactive, inputs unused.
    assign jtag_tdo = 1'b0;

    // Board PLL + BUFG + locked-gated reset synchronizer (as au_v2_stage3_top).
    wire pll_fb;
    wire pll_clk100;
    wire pll_locked;
    wire sys_clk_g;

    PLLE2_BASE #(
        .CLKIN1_PERIOD (10.0),
        .DIVCLK_DIVIDE (1),
        .CLKFBOUT_MULT (10),
        .CLKOUT0_DIVIDE(10),
        .CLKOUT0_PHASE (0.0),
        .STARTUP_WAIT  ("FALSE")
    ) board_pll (
        .CLKIN1  (clk100),
        .CLKFBIN (pll_fb),
        .CLKFBOUT(pll_fb),
        .CLKOUT0 (pll_clk100),
        .LOCKED  (pll_locked),
        .PWRDWN  (1'b0),
        .RST     (1'b0)
    );

    BUFG board_bufg (
        .I(pll_clk100),
        .O(sys_clk_g)
    );

    (* ASYNC_REG = "TRUE" *) reg [3:0] rst_sync = 4'b0000;
    always @(posedge sys_clk_g or negedge pll_locked) begin
        if (!pll_locked)
            rst_sync <= 4'b0000;
        else
            rst_sync <= {rst_sync[2:0], cpu_reset_n};
    end
    wire sys_rst_n_g = rst_sync[3];

    blackrock_au_v2_bd_wrapper blackrock_au_v2_bd_i (
        .clk100        (sys_clk_g),
        .cpu_reset_n   (sys_rst_n_g),
        .uart_tx       (uart_tx),
        .uart_rx       (uart_rx),

        .ddram_a       (ddram_a),
        .ddram_ba      (ddram_ba),
        .ddram_cas_n   (ddram_cas_n),
        .ddram_cke     (ddram_cke),
        .ddram_clk_n   (ddram_clk_n),
        .ddram_clk_p   (ddram_clk_p),
        .ddram_cs_n    (ddram_cs_n),
        .ddram_dm      (ddram_dm),
        .ddram_dq      (ddram_dq),
        .ddram_dqs_n   (ddram_dqs_n),
        .ddram_dqs_p   (ddram_dqs_p),
        .ddram_odt     (ddram_odt),
        .ddram_ras_n   (ddram_ras_n),
        .ddram_reset_n (ddram_reset_n),
        .ddram_we_n    (ddram_we_n),

        .codec_iic_scl_io (codec_scl),
        .codec_iic_sda_io (codec_sda),

        .disp_spi_io0_i  (1'b0),
        .disp_spi_io0_o  (disp_io0_o),
        .disp_spi_io0_t  (disp_io0_t),
        .disp_spi_io1_i  (disp_io1_i),
        .disp_spi_io1_o  (),
        .disp_spi_io1_t  (),
        .disp_spi_sck_i  (1'b0),
        .disp_spi_sck_o  (disp_sck_o),
        .disp_spi_sck_t  (disp_sck_t),
        .disp_spi_ss_i   (1'b1),
        .disp_spi_ss_o   (disp_ss_o),
        .disp_spi_ss_t   (disp_ss_t),

        .touch_spi_io0_i (1'b0),
        .touch_spi_io0_o (touch_io0_o),
        .touch_spi_io0_t (touch_io0_t),
        .touch_spi_io1_i (touch_io1_i),
        .touch_spi_io1_o (),
        .touch_spi_io1_t (),
        .touch_spi_sck_i (1'b0),
        .touch_spi_sck_o (touch_sck_o),
        .touch_spi_sck_t (touch_sck_t),
        .touch_spi_ss_i  (1'b1),
        .touch_spi_ss_o  (touch_ss_o),
        .touch_spi_ss_t  (touch_ss_t),

        .flash_spi_io0_i (flash_io0_i),
        .flash_spi_io0_o (flash_io0_o),
        .flash_spi_io0_t (flash_io0_t),
        .flash_spi_io1_i (flash_io1_i),
        .flash_spi_io1_o (),
        .flash_spi_io1_t (),
        .flash_spi_sck_i (1'b0),
        .flash_spi_sck_o (flash_sck_o),
        .flash_spi_sck_t (flash_sck_t),
        .flash_spi_ss_i  (1'b1),
        .flash_spi_ss_o  (flash_ss_o),
        .flash_spi_ss_t  (flash_ss_t),

        .ctrl_gpio_tri_o (gpio_out),
        .stat_gpio_tri_i (gpio_in),

        .sd_clk          (sd_clk),
        .sd_cmd          (sd_cmd),
        .sd_dat          (sd_dat)
    );

    // -----------------------------------------------------------------------
    // LED ID 4 pattern on leds[0]: 4 x (80 ms on, 80 ms off), with the off
    // after the 4th blink stretched to a 500 ms pause.
    //   slots 0..2 : 80 ms on + 80 ms off  = 16,000,000 cycles
    //   slot 3     : 80 ms on + 500 ms off = 58,000,000 cycles
    // -----------------------------------------------------------------------
    localparam [25:0] ON_CYCLES   = 26'd8000000;
    localparam [25:0] SLOT_CYCLES = 26'd16000000;
    localparam [25:0] LAST_SLOT   = 26'd58000000;

    reg [25:0] led_cnt  = 26'd0;
    reg [1:0]  led_slot = 2'd0;
    reg        led_id   = 1'b0;

    wire [25:0] slot_len = (led_slot == 2'd3) ? LAST_SLOT : SLOT_CYCLES;

    always @(posedge clk100) begin
        if (!cpu_reset_n) begin
            led_cnt  <= 26'd0;
            led_slot <= 2'd0;
        end else if (led_cnt >= slot_len - 26'd1) begin
            led_cnt  <= 26'd0;
            led_slot <= (led_slot == 2'd3) ? 2'd0 : led_slot + 2'd1;
        end else begin
            led_cnt <= led_cnt + 26'd1;
        end
        led_id <= cpu_reset_n && (led_cnt < ON_CYCLES);
    end

    reg rst_released = 1'b0;
    always @(posedge clk100) rst_released <= cpu_reset_n;

    assign leds[0]   = led_id;
    assign leds[1]   = rst_released;
    assign leds[2]   = 1'b0;
    assign leds[3]   = 1'b0;
    assign leds[7:4] = 4'b0001;

endmodule
