module draw_rect_ctl_tb;
    wire clk, rst_n, mouse_left, vsync;
    wire [11:0] mouse_xpos, mouse_ypos, xpos, ypos;

    draw_rect_ctl_prog prog_inst (.*);
    
    draw_rect_ctl dut (
        .clk,
        .rst_n,
        .mouse_left,
        .mouse_xpos,
        .mouse_ypos,
        .vsync,
        .xpos,
        .ypos
    );

endmodule