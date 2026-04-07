`timescale 1ns / 1ps

module top_paddles(
    input clk_100Mhz,
    input reset,
    input [1:0] pad_1,
    input [1:0] pad_2,
    output hsync,
    output vsync,
    output [3:0] vga_r,
    output [3:0] vga_g,
    output [3:0] vga_b
);

    wire clk_25Mhz;
    wire clk_120hz;
    wire [9:0] h_counter_wire;
    wire [9:0] v_counter_wire;
    
    reg [3:0] color_r;
    reg [3:0] color_g;
    reg [3:0] color_b;
    
    parameter SCREEN_WIDTH = 640;
    parameter SCREEN_HEIGHT = 480;
    
    parameter PADDLE_WIDTH = 6;
    parameter PADDLE_HEIGHT = 90;

    clock_divider_25Mhz clock_gen_25Mhz (
        .clock_100Mhz(clk_100Mhz),
        .reset(reset),
        .clock_25Mhz(clk_25Mhz)
    );
    
    clock_divider_120hz clock_gen_120hz (
        .clock_100Mhz(clk_100Mhz),
        .reset(reset),
        .clock_120hz(clk_120hz)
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
    
    reg [9:0] pad_1_x = 5;
    reg [9:0] pad_1_y = 195;
    reg [9:0] pad_2_x = 627;
    reg [9:0] pad_2_y = 195;
    
    always @(posedge clk_120hz or posedge reset) begin
        if (reset) begin
            pad_1_x <= 5;
            pad_1_y <= 195;
            pad_2_x <= 627;
            pad_2_y <= 195;
        end else begin
            if(pad_1 == 2'b10) begin
                if(pad_1_y > 0) begin
                    pad_1_y <= pad_1_y - 1;
                end
            end else if(pad_1 == 2'b01) begin
                if(pad_1_y < (SCREEN_HEIGHT-PADDLE_HEIGHT)) begin
                    pad_1_y <= pad_1_y + 1;
                end
            end
            
            if(pad_2 == 2'b10) begin
                if(pad_2_y > 0) begin
                    pad_2_y <= pad_2_y - 1;
                end
            end else if(pad_2 == 2'b01) begin
                if(pad_2_y < (SCREEN_HEIGHT-PADDLE_HEIGHT)) begin
                    pad_2_y <= pad_2_y + 1;
                end
            end
        end
    end

    always @(*) begin
        if(
           ((h_counter_wire - pad_1_x <= PADDLE_WIDTH) && (v_counter_wire - pad_1_y <= PADDLE_HEIGHT)) ||
           ((h_counter_wire - pad_2_x <= PADDLE_WIDTH) && (v_counter_wire - pad_2_y <= PADDLE_HEIGHT))
          ) begin
            color_r <= 4'b0000;
            color_g <= 4'b0000;
            color_b <= 4'b1111;
        end else begin
            color_r <= 4'b0000;
            color_g <= 4'b0000;
            color_b <= 4'b0000;
        end
    end
    
endmodule
