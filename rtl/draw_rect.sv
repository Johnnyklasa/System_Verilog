/**
 * Opis:
 * Moduł rysujący prostokąt 48x64 z logo AGH z pamięci ROM.
 * Wprowadza 2-taktowe opóźnienie, aby zsynchronizować sygnały z czasem dostępu do ROM.
 */

 module draw_rect (
    input  logic clk,
    input  logic rst_n,
    input  logic [11:0] X_POS,
    input  logic [11:0] Y_POS,
    input  logic [11:0] rgb_pixel,    
    output logic [11:0] pixel_addr,   
    vga_if.in vga_in,
    vga_if.out vga_out
);

    import vga_pkg::*;

    localparam WIDTH  = 48;
    localparam HEIGHT = 64;

    logic [11:0] x_dist, y_dist;
    logic is_rect_p, is_top_p, is_bottom_p, is_left_p, is_right_p;

    // Stage 1 registers
    logic [10:0] vcount_p1, hcount_p1;
    logic vsync_p1, vblnk_p1, hsync_p1, hblnk_p1;
    logic [11:0] rgb_p1;
    logic is_rect_p1, is_top_p1, is_bottom_p1, is_left_p1, is_right_p1;

    // Stage 2 registers
    logic is_rect_p2, is_top_p2, is_bottom_p2, is_left_p2, is_right_p2;

    always_comb begin
        x_dist = vga_in.hcount - X_POS;
        y_dist = vga_in.vcount - Y_POS;
        pixel_addr = {y_dist[5:0], + x_dist[5:0] };

        is_rect_p   = (vga_in.hcount >= X_POS && vga_in.hcount < X_POS + WIDTH) && 
                      (vga_in.vcount >= Y_POS && vga_in.vcount < Y_POS + HEIGHT);
        is_top_p    = is_rect_p && (vga_in.vcount == Y_POS);
        is_bottom_p = is_rect_p && (vga_in.vcount == Y_POS + HEIGHT - 1);
        is_left_p   = is_rect_p && (vga_in.hcount == X_POS);
        is_right_p  = is_rect_p && (vga_in.hcount == X_POS + WIDTH - 1);
    end

    // Etap 1: Pierwszy stopien opoznienia
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            {vcount_p1, hcount_p1, vsync_p1, hsync_p1, vblnk_p1, hblnk_p1} <= '0;
            rgb_p1 <= '0;
            {is_rect_p1, is_top_p1, is_bottom_p1, is_left_p1, is_right_p1} <= '0;
        end else begin
            vcount_p1 <= vga_in.vcount; hcount_p1 <= vga_in.hcount;
            vsync_p1  <= vga_in.vsync;  hsync_p1  <= vga_in.hsync;
            vblnk_p1  <= vga_in.vblnk;  hblnk_p1  <= vga_in.hblnk;
            rgb_p1    <= vga_in.rgb;
            is_rect_p1 <= is_rect_p; is_top_p1 <= is_top_p; is_bottom_p1 <= is_bottom_p;
            is_left_p1 <= is_left_p; is_right_p1 <= is_right_p;
        end
    end

    // Etap 2: Drugi stopien opoznienia i wyjscie
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            {vga_out.vcount, vga_out.hcount, vga_out.vsync, vga_out.hsync, vga_out.vblnk, vga_out.hblnk} <= '0;
            vga_out.rgb <= '0;
            {is_rect_p2, is_top_p2, is_bottom_p2, is_left_p2, is_right_p2} <= '0;
        end else begin
            vga_out.vcount <= vcount_p1; vga_out.hcount <= hcount_p1;
            vga_out.vsync  <= vsync_p1;  vga_out.hsync  <= hsync_p1;
            vga_out.vblnk  <= vblnk_p1;  vga_out.hblnk  <= hblnk_p1;
            
            is_rect_p2 <= is_rect_p1; is_top_p2 <= is_top_p1; is_bottom_p2 <= is_bottom_p1;
            is_left_p2 <= is_left_p1; is_right_p2 <= is_right_p1;

            if (is_top_p2)         vga_out.rgb <= 12'h0_f_0; 
            else if (is_bottom_p2) vga_out.rgb <= 12'hF_F_0; 
            else if (is_left_p2)   vga_out.rgb <= 12'h0_0_f; 
            else if (is_right_p2)  vga_out.rgb <= 12'hf_0_0; 
            else if (is_rect_p2)   vga_out.rgb <= rgb_pixel; 
            else                   vga_out.rgb <= rgb_p1;     
        end
    end

endmodule