module draw_rect_ctl (
    input  logic clk,
    input  logic rst_n,
    input  logic mouse_left,
    input  logic [11:0] mouse_xpos,
    input  logic [11:0] mouse_ypos,
    input  logic vsync,              
    output logic [11:0] xpos,
    output logic [11:0] ypos
);

    import vga_pkg::*;

    localparam int G_CONST      = 5581;  
    localparam int BOUNCE_COEFF = 819;   
    localparam int RECT_HEIGHT  = 64;
    localparam int BOTTOM_LIMIT = (600 - RECT_HEIGHT) << 10;

    int y_pos_fixed, v_y_fixed; 
    logic vsync_old;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) vsync_old <= 1'b0;
        else        vsync_old <= vsync;
    end
    
    wire frame_tick = (vsync_old == 1'b1 && vsync == 1'b0);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            y_pos_fixed <= 0;
            v_y_fixed   <= 0;
            xpos        <= 0;
        end else begin
            if (!mouse_left) begin
                xpos        <= mouse_xpos;
                y_pos_fixed <= {20'b0, mouse_ypos, 10'b0};
                v_y_fixed   <= 0;
            end else if (frame_tick) begin
                if (y_pos_fixed >= BOTTOM_LIMIT && v_y_fixed > 0) begin
                    if (v_y_fixed < 1000) begin 
                        v_y_fixed   <= 0;
                        y_pos_fixed <= BOTTOM_LIMIT;
                    end else begin
                        v_y_fixed   <= -(v_y_fixed * BOUNCE_COEFF) >>> 10;
                        y_pos_fixed <= BOTTOM_LIMIT;
                    end
                end else if (y_pos_fixed < BOTTOM_LIMIT || v_y_fixed != 0) begin
                    v_y_fixed   <= v_y_fixed + G_CONST;
                    y_pos_fixed <= y_pos_fixed + v_y_fixed;
                end
            end
        end
    end

    assign ypos = y_pos_fixed[21:10];

endmodule