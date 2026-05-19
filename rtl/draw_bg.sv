/**
 * Copyright (C) 2025  AGH University of Science and Technology
 * MTM UEC2
 * Author: Piotr Kaczmarczyk
 *
 * Description:
 * Draw background.
 */

 module draw_bg (
    input  logic clk,
    input  logic rst_n,
    vga_if.in vga_in,
    vga_if.out vga_out
);

timeunit 1ns;
timeprecision 1ps;

import vga_pkg::*;


/**
 * Local variables and signals
 */

vga_if vga_nxt();


/**
 * Internal logic
 */

 always_ff @(posedge clk) begin : bg_ff_blk
    if (!rst_n) begin
        vga_out.vcount <= '0;
        vga_out.vsync  <= '0;
        vga_out.vblnk  <= '0;
        vga_out.hcount <= '0;
        vga_out.hsync  <= '0;
        vga_out.hblnk  <= '0;
        vga_out.rgb    <= '0;
    end else begin
        vga_out.vcount <= vga_nxt.vcount;
        vga_out.vsync  <= vga_nxt.vsync;
        vga_out.vblnk  <= vga_nxt.vblnk;
        vga_out.hcount <= vga_nxt.hcount;
        vga_out.hsync  <= vga_nxt.hsync;
        vga_out.hblnk  <= vga_nxt.hblnk;
        vga_out.rgb    <= vga_nxt.rgb;
    end
end

always_comb begin : bg_comb_blk
    vga_nxt.vcount = vga_in.vcount;
    vga_nxt.hcount = vga_in.hcount;
    vga_nxt.vsync  = vga_in.vsync;
    vga_nxt.hsync  = vga_in.hsync;
    vga_nxt.vblnk  = vga_in.vblnk;
    vga_nxt.hblnk  = vga_in.hblnk;
    

    vga_nxt.rgb    = 12'h0_0_0;

    if (vga_in.vblnk || vga_in.hblnk) begin             // Blanking region:
        vga_nxt.rgb = 12'h0_0_0;                        // - make it black.
    end else begin                                      // Active region:
        if (vga_in.vcount == 0)                         // - top edge:
            vga_nxt.rgb = 12'hf_f_0;                    // - - make a yellow line.
        else if (vga_in.vcount == VER_PIXELS - 1)       // - bottom edge:
            vga_nxt.rgb = 12'hf_0_0;                    // - - make a red line.
        else if (vga_in.hcount == 0)                    // - left edge:
            vga_nxt.rgb = 12'h0_f_0;                    // - - make a green line.
        else if (vga_in.hcount == HOR_PIXELS - 1)       // - right edge:
            vga_nxt.rgb = 12'h0_0_f;                    // - - make a blue line.
        
        // J
        else if ( ((vga_in.hcount >= 260 && vga_in.hcount < 280) && (vga_in.vcount >= 250 && vga_in.vcount < 350)) || // prawy pion
                  ((vga_in.hcount >= 220 && vga_in.hcount < 260) && (vga_in.vcount >= 330 && vga_in.vcount < 350)) || // dolny poziom
                  ((vga_in.hcount >= 220 && vga_in.hcount < 240) && (vga_in.vcount >= 300 && vga_in.vcount < 330)) )  // lewy haczyk
            vga_nxt.rgb = 12'hf_6_b;
            
        // R
        else if ( ((vga_in.hcount >= 320 && vga_in.hcount < 340) && (vga_in.vcount >= 250 && vga_in.vcount < 350)) || // lewy pion
                  ((vga_in.hcount >= 340 && vga_in.hcount < 380) && (vga_in.vcount >= 250 && vga_in.vcount < 270)) || // góra
                  ((vga_in.hcount >= 340 && vga_in.hcount < 360) && (vga_in.vcount >= 290 && vga_in.vcount < 310)) || // środek
                  ((vga_in.hcount >= 360 && vga_in.hcount < 380) && (vga_in.vcount >= 270 && vga_in.vcount < 290)) || // prawe ucho
                  ((vga_in.hcount >= 360 && vga_in.hcount < 380) && (vga_in.vcount >= 310 && vga_in.vcount < 350)) )  // prawa nóżka
            vga_nxt.rgb = 12'hf_6_b;

        // krecha   
        else if (((vga_in.hcount >= 395 && vga_in.hcount < 405) && (vga_in.vcount >= 200 && vga_in.vcount < 400)))
            vga_nxt.rgb = 12'hf_6_b;
            
        // K
        else if ( ((vga_in.hcount >= 420 && vga_in.hcount < 440) && (vga_in.vcount >= 250 && vga_in.vcount < 350)) || // lewy pion
                  ((vga_in.hcount >= 440 && vga_in.hcount < 460) && (vga_in.vcount >= 290 && vga_in.vcount < 310)) || // środkowy łącznik
                  ((vga_in.hcount >= 460 && vga_in.hcount < 480) && (vga_in.vcount >= 250 && vga_in.vcount < 290)) || // prawe górne ramię
                  ((vga_in.hcount >= 460 && vga_in.hcount < 480) && (vga_in.vcount >= 310 && vga_in.vcount < 350)) )  // prawe dolne ramię
            vga_nxt.rgb = 12'hf_6_b;

        // S
        else if ( ((vga_in.hcount >= 520 && vga_in.hcount < 580) && (vga_in.vcount >= 250 && vga_in.vcount < 270)) || // górny poziom
                  ((vga_in.hcount >= 520 && vga_in.hcount < 540) && (vga_in.vcount >= 270 && vga_in.vcount < 290)) || // lewy górny pion
                  ((vga_in.hcount >= 520 && vga_in.hcount < 580) && (vga_in.vcount >= 290 && vga_in.vcount < 310)) || // środkowy poziom
                  ((vga_in.hcount >= 560 && vga_in.hcount < 580) && (vga_in.vcount >= 310 && vga_in.vcount < 330)) || // prawy dolny pion
                  ((vga_in.hcount >= 520 && vga_in.hcount < 580) && (vga_in.vcount >= 330 && vga_in.vcount < 350)) )  // dolny poziom
            vga_nxt.rgb = 12'hf_6_b;

        // u
        else if ( ((vga_in.hcount >= 310 && vga_in.hcount < 320) && (vga_in.vcount >= 450 && vga_in.vcount < 500)) || // lewy pion
                  ((vga_in.hcount >= 340 && vga_in.hcount < 350) && (vga_in.vcount >= 450 && vga_in.vcount < 500)) || // prawy pion
                  ((vga_in.hcount >= 320 && vga_in.hcount < 340) && (vga_in.vcount >= 490 && vga_in.vcount < 500)) )  // dół
            vga_nxt.rgb = 12'hf_6_b;

        // w
        else if ( ((vga_in.hcount >= 370 && vga_in.hcount < 380) && (vga_in.vcount >= 450 && vga_in.vcount < 500)) || // lewy pion
                  ((vga_in.hcount >= 420 && vga_in.hcount < 430) && (vga_in.vcount >= 450 && vga_in.vcount < 500)) || // prawy pion
                  ((vga_in.hcount >= 395 && vga_in.hcount < 405) && (vga_in.vcount >= 470 && vga_in.vcount < 500)) || // środkowy mały pion
                  ((vga_in.hcount >= 370 && vga_in.hcount < 430) && (vga_in.vcount >= 490 && vga_in.vcount < 500)) )  // dół łączący
            vga_nxt.rgb = 12'hf_6_b;

         // u
        else if ( ((vga_in.hcount >= 450 && vga_in.hcount < 460) && (vga_in.vcount >= 450 && vga_in.vcount < 500)) || // lewy pion
                  ((vga_in.hcount >= 480 && vga_in.hcount < 490) && (vga_in.vcount >= 450 && vga_in.vcount < 500)) || // prawy pion
                  ((vga_in.hcount >= 460 && vga_in.hcount < 480) && (vga_in.vcount >= 490 && vga_in.vcount < 500)) )  // dół
            vga_nxt.rgb = 12'hf_6_b;
            
        else                                       
            vga_nxt.rgb = 12'h8_8_8;                    // Tło                 
    end
end

endmodule