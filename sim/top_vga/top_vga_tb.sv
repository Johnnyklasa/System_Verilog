/**
 * San Jose State University
 * EE178 Lab #4
 * Author: prof. Eric Crabilla
 *
 * Modified by:
 * 2025  AGH University of Science and Technology
 * MTM UEC2
 * Piotr Kaczmarczyk
 *
 * Description:
 * Testbench for top_vga.
 * Thanks to the tiff_writer module, an expected image
 * produced by the project is exported to a tif file.
 * Since the vs signal is connected to the go input of
 * the tiff_writer, the first (top-left) pixel of the tif
 * will not correspond to the vga project (0,0) pixel.
 * The active image (not blanked spaceujuhjhhhhhhhghh        7) in the tif file
 * will be shifted down by the number of lines equal to
 * the difference between VER_SYNC_START and VER_TOTAL_TIME.
 */

module top_vga_tb;

    timeunit 1ns;
    timeprecision 1ps;

    /**
     *  Local parameters
     */

    localparam CLK_PERIOD = 25;     // 40 MHz
    localparam CLK_PERIOD100 = 10;  // 100mhz
    localparam RST_START_TIME = 30;
    localparam RST_ACTIVE_TIME = 30;


    /**
     * Local variables and signals
     */

    logic clk, rst_n,clk100MHz;
    wire vs, hs;
    wire [3:0] r, g, b;
    wire tb_ps2_clk;
    wire tb_ps2_data;

    /**
     * Clock generation
     */

    initial begin
        clk = 1'b0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

    initial begin
        clk100MHz = 1'b0;
        forever #(CLK_PERIOD100/2) clk100MHz = ~clk100MHz;
    end

    /**
     * Submodules instances
     */

    top_vga dut (
        .clk(clk),
        .clk100MHz(clk100MHz),
        .PS2Clk(tb_ps2_clk),
        .PS2Data(tb_ps2_data),
        .rst_n(rst_n),
        .vs(vs),
        .hs(hs),
        .r(r),
        .g(g),
        .b(b)
    );

    tiff_writer #(
        .XDIM(16'd1056),
        .YDIM(16'd628),
        .FILE_DIR("../../results")
    ) u_tiff_writer (
        .clk(clk),
        .r({r,r}), // fabricate an 8-bit value
        .g({g,g}), // fabricate an 8-bit value
        .b({b,b}), // fabricate an 8-bit value
        .go(vs)
    );


    /**
     * Main test
     */

    initial begin
        rst_n = 1'b1;
        #(RST_START_TIME) rst_n = 1'b0;
        #(RST_ACTIVE_TIME) rst_n = 1'b1;
        
        force dut.u_draw_rect_ctl.mouse_left = 1'b0;
        force dut.u_draw_rect_ctl.mouse_ypos = 12'd100;
        force dut.u_draw_rect_ctl.mouse_xpos = 12'd50;
        
        repeat(2) @(negedge vs); 
        force dut.u_draw_rect_ctl.mouse_left = 1'b1;
        repeat(60) @(negedge vs);

        $finish;
    end

endmodule