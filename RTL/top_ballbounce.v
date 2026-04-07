`timescale 1ns / 1ps

module top_ballbounce(
    input clk_100Mhz,
    input reset,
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

    parameter RADIUS = 30;
    parameter RADIUS_SQ = 900;
    
    reg [9:0] ball_x = 320;
    reg [9:0] ball_y = 240;
    reg ball_dx = 0;
    reg ball_dy = 0;
    
    parameter SCREEN_WIDTH = 640;
    parameter SCREEN_HEIGHT = 480;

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

    always @(posedge clk_120hz or posedge reset) begin
        if (reset) begin
            ball_x <= 320;
            ball_y <= 240;
            ball_dx <= 0;
            ball_dy <= 0;
        end else begin
            if (ball_dx == 0) begin
                if (ball_x >= (SCREEN_WIDTH - RADIUS)) begin
                    ball_dx <= 1;
                    ball_x <= ball_x - 1;
                end else 
                    ball_x <= ball_x + 1;
            end else begin
                if (ball_x <= RADIUS) begin
                    ball_dx <= 0;
                    ball_x <= ball_x + 1;
                end else 
                    ball_x <= ball_x - 1;
            end

            if (ball_dy == 0) begin
                if (ball_y >= (SCREEN_HEIGHT - RADIUS - 1)) begin
                    ball_dy <= 1;
                    ball_y <= ball_y - 1;
                end else 
                    ball_y <= ball_y + 1;
            end else begin
                if (ball_y <= RADIUS + 1) begin
                    ball_dy <= 0;
                    ball_y <= ball_y + 1;
                end else 
                    ball_y <= ball_y - 1;
            end
        end
    end

    wire signed [10:0] diff_x;
    wire signed [10:0] diff_y;
    
    assign diff_x = $signed({1'b0, h_counter_wire}) - $signed({1'b0, ball_x});
    assign diff_y = $signed({1'b0, v_counter_wire}) - $signed({1'b0, ball_y});

    always @(*) begin
        if ( (diff_x * diff_x) + (diff_y * diff_y) <= RADIUS_SQ ) begin
            color_r = 4'b1111;
            color_g = 4'b0000;
            color_b = 4'b0000;
        end else begin
            color_r = 4'b0000;
            color_g = 4'b0000;
            color_b = 4'b0000;
        end
    end

endmodule