`timescale 1ns / 1ps

module score_screen(
    input [9:0] h_counter_wire,
    input [9:0] v_counter_wire,
    input [1:0] pla1_score,
    input [1:0] pla2_score,
    input game_over,
    output reg [3:0] color_r,
    output reg [3:0] color_g,
    output reg [3:0] color_b
    );
    
    // --- COLUMNS FOR P1 (16 pixels wide each, from X: 259 to 307) ---
    wire col_L1 = (259 <= h_counter_wire && h_counter_wire < 275); // Left
    wire col_M1 = (275 <= h_counter_wire && h_counter_wire < 291); // Middle
    wire col_R1 = (291 <= h_counter_wire && h_counter_wire < 307); // Right
    
    // --- COLUMNS FOR P2 (16 pixels wide each, from X: 334 to 382) ---
    wire col_L2 = (334 <= h_counter_wire && h_counter_wire < 350); // Left
    wire col_M2 = (350 <= h_counter_wire && h_counter_wire < 366); // Middle
    wire col_R2 = (366 <= h_counter_wire && h_counter_wire < 382); // Right
    
    // --- ROWS (16 pixels tall each, from Y: 16 to 96) ---
    wire row_T  = (16 <= v_counter_wire && v_counter_wire < 32); // Top
    wire row_UM = (32 <= v_counter_wire && v_counter_wire < 48); // Upper-Middle
    wire row_M  = (48 <= v_counter_wire && v_counter_wire < 64); // Middle
    wire row_LM = (64 <= v_counter_wire && v_counter_wire < 80); // Lower-Middle
    wire row_B  = (80 <= v_counter_wire && v_counter_wire < 96); // Bottom
    
    always @(*) begin
    
        color_r = 4'b0000;
        color_g = 4'b0000;
        color_b = 4'b0000;
    
        if (game_over != 1) begin
        
            // If conditions for P1 score
            if ((259 <= h_counter_wire && h_counter_wire < 307) && (16 <= v_counter_wire && v_counter_wire < 96)) begin
                if (pla1_score == 0) begin
                    if (row_T | row_B | col_L1 | col_R1) begin
                        color_r = 4'b1111;
                        color_g = 4'b1111;
                        color_b = 4'b1111;
                    end
                end else if (pla1_score == 1) begin
                    if (col_M1) begin
                        color_r = 4'b1111;
                        color_g = 4'b1111;
                        color_b = 4'b1111;
                    end
                end else if (pla1_score == 2) begin
                    if (row_T | row_M | row_B | (row_UM & col_R1) | (row_LM & col_L1)) begin
                        color_r = 4'b1111;
                        color_g = 4'b1111;
                        color_b = 4'b1111;
                    end
                end else begin
                    if (row_T | row_M | row_B | col_R1) begin
                        color_r = 4'b1111;
                        color_g = 4'b1111;
                        color_b = 4'b1111;
                    end
                end
            end 
            
            // If conditions for P2 score
            if ((334 <= h_counter_wire && h_counter_wire < 382) && (16 <= v_counter_wire && v_counter_wire < 96)) begin
                if (pla2_score == 0) begin
                    if (row_T | row_B | col_L2 | col_R2) begin
                        color_r = 4'b1111;
                        color_g = 4'b1111;
                        color_b = 4'b1111;
                    end
                end else if (pla2_score == 1) begin
                    if (col_M2) begin
                        color_r = 4'b1111;
                        color_g = 4'b1111;
                        color_b = 4'b1111;
                    end
                end else if (pla2_score == 2) begin
                    if (row_T | row_M | row_B | (row_UM & col_R2) | (row_LM & col_L2)) begin
                        color_r = 4'b1111;
                        color_g = 4'b1111;
                        color_b = 4'b1111;
                    end
                end else begin
                    if (row_T | row_M | row_B | col_R2) begin
                        color_r = 4'b1111;
                        color_g = 4'b1111;
                        color_b = 4'b1111;
                    end
                end
            end
        end
    end
endmodule
