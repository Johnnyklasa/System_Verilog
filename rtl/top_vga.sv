/**
 * Description:
 * Top level module with integrated gravity controller.
 */

 module top_vga (
    input  logic clk,
    input  logic rst_n,
    input  logic clk100MHz,
    output logic vs,
    output logic hs,
    output logic [3:0] r,
    output logic [3:0] g,
    output logic [3:0] b,
    inout  wire  PS2Data,
    inout  wire  PS2Clk
);

    import vga_pkg::*;

    /**
     * Local variables and signals
     */
    logic [11:0] x_mouse, y_mouse;
    logic mouse_left;
    
   
    logic [11:0] x_ctl, y_ctl;
    
    
    logic [11:0] x_ctl_s1, x_ctl_s2, x_ctl_s3;
    logic [11:0] y_ctl_s1, y_ctl_s2, y_ctl_s3;

    logic [11:0] x_mouse_s1, x_mouse_s2, x_mouse_s3;
    logic [11:0] y_mouse_s1, y_mouse_s2, y_mouse_s3;

    
    logic [11:0] rom_pixel_addr, rom_rgb_data;

  
    always_ff @(posedge clk) begin
        x_ctl_s1 <= x_ctl; 
        x_ctl_s2 <= x_ctl_s1;
        x_ctl_s3 <= x_ctl_s2;
        y_ctl_s1 <= y_ctl; 
        y_ctl_s2 <= y_ctl_s1;
        y_ctl_s3 <= y_ctl_s2;

        x_mouse_s1 <= x_mouse;
        x_mouse_s2 <= x_mouse_s1; 
        x_mouse_s3 <= x_mouse_s2;
        y_mouse_s1 <= y_mouse; 
        y_mouse_s2 <= y_mouse_s1; 
        y_mouse_s3 <= y_mouse_s2;
    end

    vga_if vga_tim(); 
    vga_if vga_bg();
    vga_if vga_rect();
    vga_if vga_mouse();

    assign vs = vga_mouse.vsync;
    assign hs = vga_mouse.hsync;
    assign {r,g,b} = vga_mouse.rgb;
    assign vga_tim.rgb = 12'h0_0_0;

    /**
     * Submodules instances
     */

    
    MouseCtl u_Mouse_ctl(
        .clk(clk100MHz), .rst(!rst_n),
        .xpos(x_mouse), .ypos(y_mouse),
        .left(mouse_left), 
        .ps2_clk(PS2Clk), .ps2_data(PS2Data),
        .value(12'b0), .setx(1'b0), .sety(1'b0), .setmax_x(1'b0), .setmax_y(1'b0)
    );

   
    draw_rect_ctl u_draw_rect_ctl (
        .clk(clk),
        .rst_n(rst_n),
        .mouse_left(mouse_left),
        .mouse_xpos(x_mouse),
        .mouse_ypos(y_mouse),
        .vsync(vga_tim.vsync), 
        .xpos(x_ctl),
        .ypos(y_ctl)
    );

 
    image_rom u_image_rom (
        .clk (clk),
        .address (rom_pixel_addr),
        .rgb (rom_rgb_data)
    );

    vga_timing u_vga_timing (
        .clk, .rst_n (rst_n),
        .vcount (vga_tim.vcount), .vsync (vga_tim.vsync), .vblnk (vga_tim.vblnk),
        .hcount (vga_tim.hcount), .hsync (vga_tim.hsync), .hblnk (vga_tim.hblnk)
    );

    draw_bg u_draw_bg (
        .clk(clk), .rst_n(rst_n),
        .vga_in(vga_tim), .vga_out(vga_bg)
    );

   
    draw_rect u_draw_rect(
        .clk(clk), .rst_n(rst_n),
        .X_POS(x_ctl_s2),
        .Y_POS(y_ctl_s2),
        .rgb_pixel (rom_rgb_data),
        .pixel_addr (rom_pixel_addr),
        .vga_in(vga_bg), .vga_out(vga_rect)
    );

    
    draw_mouse u_draw_mouse(
        .clk(clk), .rst_n(rst_n),
        .X_POS(x_mouse_s3),
        .Y_POS(y_mouse_s3),
        .vga_in(vga_rect), .vga_out(vga_mouse)
    );

endmodule