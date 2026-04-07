`timescale 1ns / 1ps

module renderer(
    input clk_100Mhz,
    input reset,
    input [9:0] ball_x,
    input [9:0] ball_y,
    input [9:0] pad_1_x,
    input [9:0] pad_1_y,
    input [9:0] pad_2_x,
    input [9:0] pad_2_y,
    input [7:0] pad1_height,
    input [7:0] pad2_height,
    input [1:0] pla1_score,
    input [1:0] pla2_score,
    input game_over,
    input start_screen,
    input cpu_switch,
    input [9:0] pu_x,
    input [9:0] pu_y,
    input pu_active,
    output hsync,
    output vsync,
    output [3:0] vga_r,
    output [3:0] vga_g,
    output [3:0] vga_b
    );
    
    parameter SCREEN_WIDTH = 640;
    parameter SCREEN_HEIGHT = 480;
    
    parameter BORDER_WIDTH = 8;
    
    parameter PADDLE_WIDTH = 8;
    
    parameter RADIUS = 8;
    parameter RADIUS_SQ = 64;
    
    parameter POWERUP_SIZE = 30;
    
    wire clk_25Mhz;
    wire [9:0] h_counter_wire;
    wire [9:0] v_counter_wire;
    
    reg [3:0] color_r;
    reg [3:0] color_g;
    reg [3:0] color_b;
    
    wire [3:0] color_rs;
    wire [3:0] color_gs;
    wire [3:0] color_bs;
    
    wire signed [10:0] diff_x;
    wire signed [10:0] diff_y;
    
    assign diff_x = $signed({1'b0, h_counter_wire}) - $signed({1'b0, ball_x});
    assign diff_y = $signed({1'b0, v_counter_wire}) - $signed({1'b0, ball_y});
    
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
    
    score_screen score_inst (
        .h_counter_wire(h_counter_wire),
        .v_counter_wire(v_counter_wire),
        .pla1_score(pla1_score),
        .pla2_score(pla2_score),
        .game_over(game_over),
        .color_r(color_rs),
        .color_g(color_gs),
        .color_b(color_bs)
    );
    
    wire drawing_pad1, drawing_pad2, drawing_ball, drawing_border, drawing_centreline;

    assign drawing_pad1 = (h_counter_wire >= pad_1_x) && (h_counter_wire < pad_1_x + PADDLE_WIDTH) &&
                          (v_counter_wire >= pad_1_y) && (v_counter_wire < pad_1_y + pad1_height);
                          
    assign drawing_pad2 = (h_counter_wire >= pad_2_x) && (h_counter_wire < pad_2_x + PADDLE_WIDTH) &&
                          (v_counter_wire >= pad_2_y) && (v_counter_wire < pad_2_y + pad2_height);
                          
    assign drawing_ball = ((diff_x * diff_x) + (diff_y * diff_y) <= RADIUS_SQ);
    
    assign drawing_border = (h_counter_wire < BORDER_WIDTH || h_counter_wire > SCREEN_WIDTH - BORDER_WIDTH - 1) || (v_counter_wire < BORDER_WIDTH || v_counter_wire > SCREEN_HEIGHT - BORDER_WIDTH - 1);
    
    assign drawing_centreline = (h_counter_wire > 320 - (BORDER_WIDTH/2) && h_counter_wire <= 320 + (BORDER_WIDTH/2)) && v_counter_wire[3];
    
    //Colors display on monitor
    always @(*) begin
        color_r = 4'b0000;
        color_g = 4'b0000;
        color_b = 4'b0000;
        
        if(drawing_border) begin
            color_r = 4'b1111;
            color_g = 4'b1111;
            color_b = 4'b1111;
        end
        
        if ((!game_over) && (!start_screen)) begin
            if ((drawing_pad1) || (drawing_pad2) || (drawing_ball)) begin
                color_r = 4'b1111;
                color_g = 4'b1111;
                color_b = 4'b1111;
            end else if (drawing_centreline) begin
                color_r = 4'b1000;
                color_g = 4'b1000;
                color_b = 4'b1000;
            end else if (pu_active && (h_counter_wire >= pu_x) && (h_counter_wire < pu_x + POWERUP_SIZE) && (v_counter_wire >= pu_y) && (v_counter_wire < pu_y + POWERUP_SIZE)) begin
                color_r = 4'b1111;
                color_g = 4'b0000;
                color_b = 4'b0000;
            end else if (color_rs != 4'b0000 || color_gs != 4'b0000 || color_bs != 4'b0000) begin
                color_r = color_rs;
                color_g = color_gs;
                color_b = color_bs;
            end
        end else if (start_screen) begin
            if (drawing_ball) begin
                color_r = 4'b1111;
                color_g = 4'b1111;
                color_b = 4'b1111;
            end else if (
                // Letter P (X: 56 to 104)
                ((h_counter_wire >= 56 && h_counter_wire < 72) && (v_counter_wire >= 164 && v_counter_wire < 244)) || // Left Vert
                ((h_counter_wire >= 56 && h_counter_wire < 88) && (v_counter_wire >= 164 && v_counter_wire < 180)) || // Top Horiz
                ((h_counter_wire >= 88 && h_counter_wire < 104) && (v_counter_wire >= 180 && v_counter_wire < 196)) || // Right Curve
                ((h_counter_wire >= 56 && h_counter_wire < 88) && (v_counter_wire >= 196 && v_counter_wire < 212)) || // Middle Horiz
        
                // Letter I (X: 120 to 168)
                ((h_counter_wire >= 136 && h_counter_wire < 152) && (v_counter_wire >= 164 && v_counter_wire < 244)) || // Center Vert
                ((h_counter_wire >= 120 && h_counter_wire < 168) && (v_counter_wire >= 164 && v_counter_wire < 180)) || // Top Cap
                ((h_counter_wire >= 120 && h_counter_wire < 168) && (v_counter_wire >= 228 && v_counter_wire < 244)) || // Bot Cap
        
                // Letter N (X: 184 to 232)
                ((h_counter_wire >= 184 && h_counter_wire < 200) && (v_counter_wire >= 164 && v_counter_wire < 244)) || // Left Vert
                ((h_counter_wire >= 216 && h_counter_wire < 232) && (v_counter_wire >= 164 && v_counter_wire < 244)) || // Right Vert
                ((h_counter_wire >= 184 && h_counter_wire < 232) && (v_counter_wire >= 164 && v_counter_wire < 180)) || // Top Arch
        
                // Letter G (X: 248 to 296)
                ((h_counter_wire >= 248 && h_counter_wire < 264) && (v_counter_wire >= 164 && v_counter_wire < 244)) || // Left Vert
                ((h_counter_wire >= 248 && h_counter_wire < 296) && (v_counter_wire >= 164 && v_counter_wire < 180)) || // Top Horiz
                ((h_counter_wire >= 248 && h_counter_wire < 296) && (v_counter_wire >= 228 && v_counter_wire < 244)) || // Bot Horiz
                ((h_counter_wire >= 280 && h_counter_wire < 296) && (v_counter_wire >= 196 && v_counter_wire < 244)) || // Right Lower Vert
                ((h_counter_wire >= 264 && h_counter_wire < 296) && (v_counter_wire >= 196 && v_counter_wire < 212)) || // Middle Nub
        
                // Letter P (X: 344 to 392)
                ((h_counter_wire >= 344 && h_counter_wire < 360) && (v_counter_wire >= 164 && v_counter_wire < 244)) || // Left Vert
                ((h_counter_wire >= 344 && h_counter_wire < 376) && (v_counter_wire >= 164 && v_counter_wire < 180)) || // Top Horiz
                ((h_counter_wire >= 376 && h_counter_wire < 392) && (v_counter_wire >= 180 && v_counter_wire < 196)) || // Right Curve
                ((h_counter_wire >= 344 && h_counter_wire < 376) && (v_counter_wire >= 196 && v_counter_wire < 212)) || // Middle Horiz
        
                // Letter O (X: 408 to 456)
                ((h_counter_wire >= 408 && h_counter_wire < 424) && (v_counter_wire >= 164 && v_counter_wire < 244)) || // Left Vert
                ((h_counter_wire >= 440 && h_counter_wire < 456) && (v_counter_wire >= 164 && v_counter_wire < 244)) || // Right Vert
                ((h_counter_wire >= 408 && h_counter_wire < 456) && (v_counter_wire >= 164 && v_counter_wire < 180)) || // Top Horiz
                ((h_counter_wire >= 408 && h_counter_wire < 456) && (v_counter_wire >= 228 && v_counter_wire < 244)) || // Bot Horiz
        
                // Letter N (X: 472 to 520)
                ((h_counter_wire >= 472 && h_counter_wire < 488) && (v_counter_wire >= 164 && v_counter_wire < 244)) || // Left Vert
                ((h_counter_wire >= 504 && h_counter_wire < 520) && (v_counter_wire >= 164 && v_counter_wire < 244)) || // Right Vert
                ((h_counter_wire >= 472 && h_counter_wire < 520) && (v_counter_wire >= 164 && v_counter_wire < 180)) || // Top Arch
        
                // Letter G (X: 536 to 584)
                ((h_counter_wire >= 536 && h_counter_wire < 552) && (v_counter_wire >= 164 && v_counter_wire < 244)) || // Left Vert
                ((h_counter_wire >= 536 && h_counter_wire < 584) && (v_counter_wire >= 164 && v_counter_wire < 180)) || // Top Horiz
                ((h_counter_wire >= 536 && h_counter_wire < 584) && (v_counter_wire >= 228 && v_counter_wire < 244)) || // Bot Horiz
                ((h_counter_wire >= 568 && h_counter_wire < 584) && (v_counter_wire >= 196 && v_counter_wire < 244)) || // Right Lower Vert
                ((h_counter_wire >= 552 && h_counter_wire < 584) && (v_counter_wire >= 196 && v_counter_wire < 212)) || // Middle Nub
        
                // ===========================================================
        
                // Letter I (X: 260 to 284)
                ((h_counter_wire >= 268 && h_counter_wire < 276) && (v_counter_wire >= 276 && v_counter_wire < 316)) || // Center Vert
                ((h_counter_wire >= 260 && h_counter_wire < 284) && (v_counter_wire >= 276 && v_counter_wire < 284)) || // Top Cap
                ((h_counter_wire >= 260 && h_counter_wire < 284) && (v_counter_wire >= 308 && v_counter_wire < 316)) || // Bot Cap
        
                // Letter E (X: 292 to 316)
                ((h_counter_wire >= 292 && h_counter_wire < 300) && (v_counter_wire >= 276 && v_counter_wire < 316)) || // Left Vert
                ((h_counter_wire >= 292 && h_counter_wire < 316) && (v_counter_wire >= 276 && v_counter_wire < 284)) || // Top Horiz
                ((h_counter_wire >= 292 && h_counter_wire < 316) && (v_counter_wire >= 292 && v_counter_wire < 300)) || // Mid Horiz
                ((h_counter_wire >= 292 && h_counter_wire < 316) && (v_counter_wire >= 308 && v_counter_wire < 316)) || // Bot Horiz
        
                // Letter E (X: 324 to 348)
                ((h_counter_wire >= 324 && h_counter_wire < 332) && (v_counter_wire >= 276 && v_counter_wire < 316)) || // Left Vert
                ((h_counter_wire >= 324 && h_counter_wire < 348) && (v_counter_wire >= 276 && v_counter_wire < 284)) || // Top Horiz
                ((h_counter_wire >= 324 && h_counter_wire < 348) && (v_counter_wire >= 292 && v_counter_wire < 300)) || // Mid Horiz
                ((h_counter_wire >= 324 && h_counter_wire < 348) && (v_counter_wire >= 308 && v_counter_wire < 316)) || // Bot Horiz
        
                // Letter E (X: 356 to 380)
                ((h_counter_wire >= 356 && h_counter_wire < 364) && (v_counter_wire >= 276 && v_counter_wire < 316)) || // Left Vert
                ((h_counter_wire >= 356 && h_counter_wire < 380) && (v_counter_wire >= 276 && v_counter_wire < 284)) || // Top Horiz
                ((h_counter_wire >= 356 && h_counter_wire < 380) && (v_counter_wire >= 292 && v_counter_wire < 300)) || // Mid Horiz
                ((h_counter_wire >= 356 && h_counter_wire < 380) && (v_counter_wire >= 308 && v_counter_wire < 316))    // Bot Horiz
            
            ) begin
                color_r = 4'b1111; 
                color_g = 4'b1111;
                color_b = 4'b1111;
            end
        end else begin
            if (
                // Letter G (X: 56 to 104)
                ((h_counter_wire >= 56 && h_counter_wire < 104) && (v_counter_wire >= 144 && v_counter_wire < 160)) || // Top
                ((h_counter_wire >= 56 && h_counter_wire < 104) && (v_counter_wire >= 208 && v_counter_wire < 224)) || // Bottom
                ((h_counter_wire >= 56 && h_counter_wire < 72)  && (v_counter_wire >= 144 && v_counter_wire < 224)) || // Left
                ((h_counter_wire >= 88 && h_counter_wire < 104) && (v_counter_wire >= 176 && v_counter_wire < 208)) || // Right-Mid/Lower
            
                // Letter A (X: 120 to 168)
                ((h_counter_wire >= 120 && h_counter_wire < 168) && (v_counter_wire >= 144 && v_counter_wire < 160)) || // Top
                ((h_counter_wire >= 120 && h_counter_wire < 168) && (v_counter_wire >= 176 && v_counter_wire < 192)) || // Middle
                ((h_counter_wire >= 120 && h_counter_wire < 136) && (v_counter_wire >= 144 && v_counter_wire < 224)) || // Left
                ((h_counter_wire >= 152 && h_counter_wire < 168) && (v_counter_wire >= 144 && v_counter_wire < 224)) || // Right
            
                // Letter M (X: 184 to 232)
                ((h_counter_wire >= 184 && h_counter_wire < 200) && (v_counter_wire >= 144 && v_counter_wire < 224)) || // Left Pillar
                ((h_counter_wire >= 216 && h_counter_wire < 232) && (v_counter_wire >= 144 && v_counter_wire < 224)) || // Right Pillar
                ((h_counter_wire >= 200 && h_counter_wire < 216) && (v_counter_wire >= 160 && v_counter_wire < 176)) || // Middle Drop
            
                // Letter E (X: 248 to 296)
                ((h_counter_wire >= 248 && h_counter_wire < 296) && (v_counter_wire >= 144 && v_counter_wire < 160)) || // Top
                ((h_counter_wire >= 248 && h_counter_wire < 296) && (v_counter_wire >= 176 && v_counter_wire < 192)) || // Middle
                ((h_counter_wire >= 248 && h_counter_wire < 296) && (v_counter_wire >= 208 && v_counter_wire < 224)) || // Bottom
                ((h_counter_wire >= 248 && h_counter_wire < 264) && (v_counter_wire >= 144 && v_counter_wire < 224)) || // Left
            
                // Letter O (X: 344 to 392)
                ((h_counter_wire >= 344 && h_counter_wire < 392) && (v_counter_wire >= 144 && v_counter_wire < 160)) || // Top
                ((h_counter_wire >= 344 && h_counter_wire < 392) && (v_counter_wire >= 208 && v_counter_wire < 224)) || // Bottom
                ((h_counter_wire >= 344 && h_counter_wire < 360) && (v_counter_wire >= 144 && v_counter_wire < 224)) || // Left
                ((h_counter_wire >= 376 && h_counter_wire < 392) && (v_counter_wire >= 144 && v_counter_wire < 224)) || // Right
            
                // Letter V (X: 408 to 456)
                ((h_counter_wire >= 408 && h_counter_wire < 424) && (v_counter_wire >= 144 && v_counter_wire < 208)) || // Left (Upper 4/5ths)
                ((h_counter_wire >= 440 && h_counter_wire < 456) && (v_counter_wire >= 144 && v_counter_wire < 208)) || // Right (Upper 4/5ths)
                ((h_counter_wire >= 424 && h_counter_wire < 440) && (v_counter_wire >= 208 && v_counter_wire < 224)) || // Middle (Bottom Tip)
            
                // Letter E (X: 472 to 520)
                ((h_counter_wire >= 472 && h_counter_wire < 520) && (v_counter_wire >= 144 && v_counter_wire < 160)) || // Top
                ((h_counter_wire >= 472 && h_counter_wire < 520) && (v_counter_wire >= 176 && v_counter_wire < 192)) || // Middle
                ((h_counter_wire >= 472 && h_counter_wire < 520) && (v_counter_wire >= 208 && v_counter_wire < 224)) || // Bottom
                ((h_counter_wire >= 472 && h_counter_wire < 488) && (v_counter_wire >= 144 && v_counter_wire < 224)) || // Left
            
                // Letter R (X: 536 to 584)
                ((h_counter_wire >= 536 && h_counter_wire < 552) && (v_counter_wire >= 144 && v_counter_wire < 224)) || // Left Vertical
                ((h_counter_wire >= 536 && h_counter_wire < 584) && (v_counter_wire >= 144 && v_counter_wire < 160)) || // Top Horizontal
                ((h_counter_wire >= 568 && h_counter_wire < 584) && (v_counter_wire >= 160 && v_counter_wire < 176)) || // Right (Upper Loop)
                ((h_counter_wire >= 536 && h_counter_wire < 584) && (v_counter_wire >= 176 && v_counter_wire < 192)) || // Middle Horizontal
                ((h_counter_wire >= 552 && h_counter_wire < 568) && (v_counter_wire >= 192 && v_counter_wire < 208)) || // Leg Step 1 (Middle Col)
                ((h_counter_wire >= 568 && h_counter_wire < 584) && (v_counter_wire >= 208 && v_counter_wire < 224))    // Leg Step 2 (Right Col)
        
            ) begin
                color_r = 4'b1111; 
                color_g = 4'b1111;
                color_b = 4'b1111;
            end
            else if (pla1_score == 3 && cpu_switch == 0 && (
                        // Letter P (X: 152 to 200)
                        ((h_counter_wire >= 152 && h_counter_wire < 168) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Left Vertical
                        ((h_counter_wire >= 152 && h_counter_wire < 200) && (v_counter_wire >= 256 && v_counter_wire < 272)) || // Top Horizontal
                        ((h_counter_wire >= 152 && h_counter_wire < 200) && (v_counter_wire >= 288 && v_counter_wire < 304)) || // Middle Horizontal
                        ((h_counter_wire >= 184 && h_counter_wire < 200) && (v_counter_wire >= 272 && v_counter_wire < 288)) || // Right Upper Loop
    
                        // Number 1 (X: 232 to 248) - Centered in its 48px box
                        ((h_counter_wire >= 232 && h_counter_wire < 248) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Main Vertical
    
                        // Letter W (X: 312 to 360)
                        ((h_counter_wire >= 312 && h_counter_wire < 328) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Left Pillar
                        ((h_counter_wire >= 344 && h_counter_wire < 360) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Right Pillar
                        ((h_counter_wire >= 328 && h_counter_wire < 344) && (v_counter_wire >= 304 && v_counter_wire < 320)) || // Middle Raised Nub
    
                        // Letter O (X: 376 to 424)
                        ((h_counter_wire >= 376 && h_counter_wire < 424) && (v_counter_wire >= 256 && v_counter_wire < 272)) || // Top Horizontal
                        ((h_counter_wire >= 376 && h_counter_wire < 424) && (v_counter_wire >= 320 && v_counter_wire < 336)) || // Bottom Horizontal
                        ((h_counter_wire >= 376 && h_counter_wire < 392) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Left Vertical
                        ((h_counter_wire >= 408 && h_counter_wire < 424) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Right Vertical
    
                        // Letter N (X: 440 to 488)
                        ((h_counter_wire >= 440 && h_counter_wire < 456) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Left Vertical
                        ((h_counter_wire >= 472 && h_counter_wire < 488) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Right Vertical
                        ((h_counter_wire >= 440 && h_counter_wire < 488) && (v_counter_wire >= 256 && v_counter_wire < 272))    // Top Horizontal
                        )
                        ) begin
                        color_r = 4'b1111; 
                        color_g = 4'b1111;
                        color_b = 4'b1111; 
                end
                else if (pla1_score == 3 && cpu_switch == 1 && (
                        // Letter C (X: 128 to 176)
                        ((h_counter_wire >= 128 && h_counter_wire < 144) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Left Vertical
                        ((h_counter_wire >= 128 && h_counter_wire < 176) && (v_counter_wire >= 256 && v_counter_wire < 272)) || // Top Horizontal
                        ((h_counter_wire >= 128 && h_counter_wire < 176) && (v_counter_wire >= 320 && v_counter_wire < 336)) || // Bottom Horizontal

                        // Letter P (X: 192 to 240)
                        ((h_counter_wire >= 192 && h_counter_wire < 208) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Left Vertical
                        ((h_counter_wire >= 192 && h_counter_wire < 240) && (v_counter_wire >= 256 && v_counter_wire < 272)) || // Top Horizontal
                        ((h_counter_wire >= 192 && h_counter_wire < 240) && (v_counter_wire >= 288 && v_counter_wire < 304)) || // Middle Horizontal
                        ((h_counter_wire >= 224 && h_counter_wire < 240) && (v_counter_wire >= 272 && v_counter_wire < 288)) || // Right Upper Loop

                        // Letter U (X: 256 to 304)
                        ((h_counter_wire >= 256 && h_counter_wire < 272) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Left Vertical
                        ((h_counter_wire >= 288 && h_counter_wire < 304) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Right Vertical
                        ((h_counter_wire >= 256 && h_counter_wire < 304) && (v_counter_wire >= 320 && v_counter_wire < 336)) || // Bottom Horizontal
                        
                        // Letter W (X: 336 to 384)
                        ((h_counter_wire >= 336 && h_counter_wire < 352) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Left Pillar
                        ((h_counter_wire >= 368 && h_counter_wire < 384) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Right Pillar
                        ((h_counter_wire >= 352 && h_counter_wire < 368) && (v_counter_wire >= 304 && v_counter_wire < 320)) || // Middle Raised Nub

                        // Letter O (X: 400 to 448)
                        ((h_counter_wire >= 400 && h_counter_wire < 448) && (v_counter_wire >= 256 && v_counter_wire < 272)) || // Top Horizontal
                        ((h_counter_wire >= 400 && h_counter_wire < 448) && (v_counter_wire >= 320 && v_counter_wire < 336)) || // Bottom Horizontal
                        ((h_counter_wire >= 400 && h_counter_wire < 416) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Left Vertical
                        ((h_counter_wire >= 432 && h_counter_wire < 448) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Right Vertical

                        // Letter N (X: 464 to 512)
                        ((h_counter_wire >= 464 && h_counter_wire < 480) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Left Vertical
                        ((h_counter_wire >= 496 && h_counter_wire < 512) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Right Vertical
                        ((h_counter_wire >= 464 && h_counter_wire < 512) && (v_counter_wire >= 256 && v_counter_wire < 272))    // Top Horizontal
                        )
                        ) begin
                        color_r = 4'b1111; 
                        color_g = 4'b1111;
                        color_b = 4'b1111; 
                end
                else if (pla2_score == 3 && cpu_switch == 0 && (
                            // Letter P (X: 152 to 200)
                            ((h_counter_wire >= 152 && h_counter_wire < 168) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Left Vertical
                            ((h_counter_wire >= 152 && h_counter_wire < 200) && (v_counter_wire >= 256 && v_counter_wire < 272)) || // Top Horizontal
                            ((h_counter_wire >= 152 && h_counter_wire < 200) && (v_counter_wire >= 288 && v_counter_wire < 304)) || // Middle Horizontal
                            ((h_counter_wire >= 184 && h_counter_wire < 200) && (v_counter_wire >= 272 && v_counter_wire < 288)) || // Right Upper Loop
        
                            // Number 2 (X: 216 to 264)
                            ((h_counter_wire >= 216 && h_counter_wire < 264) && (v_counter_wire >= 256 && v_counter_wire < 272)) || // Top Horizontal
                            ((h_counter_wire >= 248 && h_counter_wire < 264) && (v_counter_wire >= 272 && v_counter_wire < 288)) || // Right Upper Vertical
                            ((h_counter_wire >= 216 && h_counter_wire < 264) && (v_counter_wire >= 288 && v_counter_wire < 304)) || // Middle Horizontal
                            ((h_counter_wire >= 216 && h_counter_wire < 232) && (v_counter_wire >= 304 && v_counter_wire < 320)) || // Left Lower Vertical
                            ((h_counter_wire >= 216 && h_counter_wire < 264) && (v_counter_wire >= 320 && v_counter_wire < 336)) || // Bottom Horizontal
        
                            // Letter W (X: 312 to 360)
                            ((h_counter_wire >= 312 && h_counter_wire < 328) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Left Pillar
                            ((h_counter_wire >= 344 && h_counter_wire < 360) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Right Pillar
                            ((h_counter_wire >= 328 && h_counter_wire < 344) && (v_counter_wire >= 304 && v_counter_wire < 320)) || // Middle Raised Nub
        
                            // Letter O (X: 376 to 424)
                            ((h_counter_wire >= 376 && h_counter_wire < 424) && (v_counter_wire >= 256 && v_counter_wire < 272)) || // Top Horizontal
                            ((h_counter_wire >= 376 && h_counter_wire < 424) && (v_counter_wire >= 320 && v_counter_wire < 336)) || // Bottom Horizontal
                            ((h_counter_wire >= 376 && h_counter_wire < 392) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Left Vertical
                            ((h_counter_wire >= 408 && h_counter_wire < 424) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Right Vertical
        
                            // Letter N (X: 440 to 488)
                            ((h_counter_wire >= 440 && h_counter_wire < 456) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Left Vertical
                            ((h_counter_wire >= 472 && h_counter_wire < 488) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Right Vertical
                            ((h_counter_wire >= 440 && h_counter_wire < 488) && (v_counter_wire >= 256 && v_counter_wire < 272))    // Top Horizontal
                            )) begin
                            color_r = 4'b1111; 
                            color_g = 4'b1111;
                            color_b = 4'b1111;
                end
                else if (pla2_score == 3 && cpu_switch == 1 && (
                            // Letter Y (X: 128 to 176)
                            ((h_counter_wire >= 128 && h_counter_wire < 144) && (v_counter_wire >= 256 && v_counter_wire < 296)) || // Left Upper Branch
                            ((h_counter_wire >= 160 && h_counter_wire < 176) && (v_counter_wire >= 256 && v_counter_wire < 296)) || // Right Upper Branch
                            ((h_counter_wire >= 128 && h_counter_wire < 176) && (v_counter_wire >= 296 && v_counter_wire < 312)) || // Middle Connection
                            ((h_counter_wire >= 144 && h_counter_wire < 160) && (v_counter_wire >= 312 && v_counter_wire < 336)) || // Bottom Stem

                            // Letter O (X: 192 to 240)
                            ((h_counter_wire >= 192 && h_counter_wire < 240) && (v_counter_wire >= 256 && v_counter_wire < 272)) || // Top Horizontal
                            ((h_counter_wire >= 192 && h_counter_wire < 240) && (v_counter_wire >= 320 && v_counter_wire < 336)) || // Bottom Horizontal
                            ((h_counter_wire >= 192 && h_counter_wire < 208) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Left Vertical
                            ((h_counter_wire >= 224 && h_counter_wire < 240) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Right Vertical

                            // Letter U (X: 256 to 304)
                            ((h_counter_wire >= 256 && h_counter_wire < 272) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Left Vertical
                            ((h_counter_wire >= 288 && h_counter_wire < 304) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Right Vertical
                            ((h_counter_wire >= 256 && h_counter_wire < 304) && (v_counter_wire >= 320 && v_counter_wire < 336)) || // Bottom Horizontal

                            // Letter W (X: 336 to 384)
                            ((h_counter_wire >= 336 && h_counter_wire < 352) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Left Pillar
                            ((h_counter_wire >= 368 && h_counter_wire < 384) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Right Pillar
                            ((h_counter_wire >= 352 && h_counter_wire < 368) && (v_counter_wire >= 304 && v_counter_wire < 320)) || // Middle Raised Nub

                            // Letter O (X: 400 to 448)
                            ((h_counter_wire >= 400 && h_counter_wire < 448) && (v_counter_wire >= 256 && v_counter_wire < 272)) || // Top Horizontal
                            ((h_counter_wire >= 400 && h_counter_wire < 448) && (v_counter_wire >= 320 && v_counter_wire < 336)) || // Bottom Horizontal
                            ((h_counter_wire >= 400 && h_counter_wire < 416) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Left Vertical
                            ((h_counter_wire >= 432 && h_counter_wire < 448) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Right Vertical

                            // Letter N (X: 464 to 512)
                            ((h_counter_wire >= 464 && h_counter_wire < 480) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Left Vertical
                            ((h_counter_wire >= 496 && h_counter_wire < 512) && (v_counter_wire >= 256 && v_counter_wire < 336)) || // Right Vertical
                            ((h_counter_wire >= 464 && h_counter_wire < 512) && (v_counter_wire >= 256 && v_counter_wire < 272))    // Top Horizontal
                            )
                            ) begin
                            color_r = 4'b1111; 
                            color_g = 4'b1111;
                            color_b = 4'b1111;
                end
        end
    end
    
endmodule
