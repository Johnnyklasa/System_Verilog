
module draw_rect_ctl_prog (
    output logic clk,
    output logic rst_n,
    output logic mouse_left,
    output logic [11:0] mouse_xpos,
    output logic [11:0] mouse_ypos,
    output logic vsync
);
    // Generator zegara 40 MHz
    initial begin
        clk = 0;
        forever #12.5 clk = ~clk; 
    end

    // Generator sygnału vsync (~60 Hz)
    initial begin
        vsync = 0;
        forever begin
            #16000000 vsync = 1; 
            #600000   vsync = 0; 
        end
    end

    initial begin
        rst_n = 0; 
        mouse_left = 0; 
        mouse_xpos = 400; 
        mouse_ypos = 50;
        
        #100 rst_n = 1;
        
        // Czekaj chwilę w trybie śledzenia
        #20000000; 
        
        // Kliknięcie lewym przyciskiem myszy - start grawitacji
        mouse_left = 1; 
        
        // Symuluj przez 1 sekundę czasu rzeczywistego
        #1000000000; 
        $finish;
    end
endmodule