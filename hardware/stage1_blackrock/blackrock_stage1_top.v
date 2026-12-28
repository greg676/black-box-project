// blackrock_stage1_top.v - BlackRock Stage 1 board wrapper.
// Alchitry Pt V2 (xc7a100tfgg484-2) on the BlackRock wide carrier (bottom-side
// Bank A / Bank B connectors). Wraps the IP Integrator design blackrock_bd
// (dynamic_mcu + axi_dma + dynamic_sdio + axi_iic + 3x axi_quad_spi + axi_gpio).
//
// LEDs (driven here, not by the MCU):
//   leds[0]   (P19) LED ID 4: 4 quick blinks (80 ms on / 80 ms off each),
//                   then a 500 ms off pause, repeating. Clocked by 100 MHz clk100.
//   leds[1]   (P20) lit while the board reset is released (cpu_reset_n = 1).
//                   dynamic_mcu does not export its PLL lock, so this is the
//                   closest live status available at the wrapper.
//   leds[2]   (T21) spare, off
//   leds[3]   (R19) spare, off
//   leds[7:4] (W20 T20 U21 V22) Stage ID = 0001 (leds[4] = LSB = 1)
//
// Bidirectional pads (I2C, flash MOSI) get IOBUFs here; the BD exports
// the split _i/_o/_t signals.
`timescale 1ns / 1ps

module blackrock_stage1_top (
    input  wire        clk100,
    input  wire        cpu_reset_n,

    output wire        ftdi_uart_tx,
    input  wire        ftdi_uart_rx,
    output wire        probe_uart_tx,   // CMSIS-DAP probe UART TX, D16 (Bank A pin 9)
    input  wire        probe_uart_rx,   // CMSIS-DAP probe UART RX, E16 (Bank A pin 11), pulled up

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
    output wire        disp_rst_n,
    output wire        disp_dc,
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
    // Console UART mirrored to the FTDI (AA21/AA20) and the CMSIS-DAP probe
    // (D16/E16), exactly as dynamic-mcu Stage 3: TX goes to both, and the two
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
    wire codec_scl_i, codec_scl_o, codec_scl_t;
    wire codec_sda_i, codec_sda_o, codec_sda_t;
    IOBUF iobuf_codec_scl (.I(codec_scl_o), .O(codec_scl_i), .T(codec_scl_t), .IO(codec_scl));
    IOBUF iobuf_codec_sda (.I(codec_sda_o), .O(codec_sda_i), .T(codec_sda_t), .IO(codec_sda));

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
    assign disp_rst_n  = gpio_out[3];
    assign disp_dc     = gpio_out[4];
    assign disp_pwm    = gpio_out[5];

    // stat_gpio (axi_gpio channel 2): [0] touch PENIRQ (active low), [1] spare.
    reg [1:0] penirq_sync = 2'b11;
    always @(posedge clk100) penirq_sync <= {penirq_sync[0], touch_penirq_n};
    assign gpio_in = {1'b0, penirq_sync[1]};

    blackrock_bd_wrapper blackrock_bd_i (
        .clk100        (clk100),
        .cpu_reset_n   (cpu_reset_n),
        .uart_tx       (uart_tx),
        .uart_rx       (uart_rx),
        .jtag_tck      (jtag_tck),
        .jtag_tms      (jtag_tms),
        .jtag_tdi      (jtag_tdi),
        .jtag_tdo      (jtag_tdo),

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

        .codec_iic_scl_i (codec_scl_i),
        .codec_iic_scl_o (codec_scl_o),
        .codec_iic_scl_t (codec_scl_t),
        .codec_iic_sda_i (codec_sda_i),
        .codec_iic_sda_o (codec_sda_o),
        .codec_iic_sda_t (codec_sda_t),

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
