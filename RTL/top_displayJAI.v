`timescale 1ns / 1ps

module top_displayJAI(
    input clk_100Mhz,
    input reset,
    output hsync,
    output vsync,
    output [3:0] vga_r,
    output [3:0] vga_g,
    output [3:0] vga_b
);

    wire clk_25Mhz;
    
    wire [9:0] h_counter_wire;
    wire [9:0] v_counter_wire;
    
    reg [3:0] color_r;
    reg [3:0] color_g;
    reg [3:0] color_b;

    clock_divider_25Mhz clock_gen_25Mhz (
        .clock_100Mhz(clk_100Mhz),
        .reset(reset),
        .clock_25Mhz(clk_25Mhz)
    );

    vga_controller vga_inst (
        .clk_25Mhz(clk_25Mhz),
        .rst(reset),    
        .color_r(color_r), 
        .color_g(color_g), 
        .color_b(color_b),
        .hsync(hsync),
        .vsync(vsync),
        .vga_r(vga_r),
        .vga_g(vga_g),
        .vga_b(vga_b),
        .h_counter(h_counter_wire),
        .v_counter(v_counter_wire)
    );
    
    always @(*) begin
        if (
            // Letter J
            ((h_counter_wire > 67 && h_counter_wire < 219) && (v_counter_wire > 145 && v_counter_wire < 185)) ||
            ((h_counter_wire > 142 && h_counter_wire < 193) && (v_counter_wire > 184 && v_counter_wire < 297)) ||
            ((h_counter_wire > 78 && h_counter_wire < 193) && (v_counter_wire > 296 && v_counter_wire < 336)) ||
            ((h_counter_wire > 78 && h_counter_wire < 118) && (v_counter_wire > 268 && v_counter_wire < 297)) ||

            // Letter A
            ((h_counter_wire > 244 && h_counter_wire < 295) && (v_counter_wire > 145 && v_counter_wire < 336)) ||
            ((h_counter_wire > 346 && h_counter_wire < 397) && (v_counter_wire > 145 && v_counter_wire < 336)) ||
            ((h_counter_wire > 294 && h_counter_wire < 347) && (v_counter_wire > 145 && v_counter_wire < 185)) ||
            ((h_counter_wire > 294 && h_counter_wire < 347) && (v_counter_wire > 229 && v_counter_wire < 269)) ||

            // Letter I
            ((h_counter_wire > 422 && h_counter_wire < 574) && (v_counter_wire > 145 && v_counter_wire < 185)) ||
            ((h_counter_wire > 422 && h_counter_wire < 574) && (v_counter_wire > 296 && v_counter_wire < 336)) ||
            ((h_counter_wire > 473 && h_counter_wire < 523) && (v_counter_wire > 184 && v_counter_wire < 297))
        ) begin
            color_r = 4'b1111;
            color_g = 4'b0000;
            color_b = 4'b0000;
        end
        else begin
            color_r = 4'b0000;
            color_g = 4'b0000;
            color_b = 4'b0000;
        end
    end
endmodule