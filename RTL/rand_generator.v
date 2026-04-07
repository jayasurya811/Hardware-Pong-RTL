`timescale 1ns / 1ps

// This is random ball speed generator
//module rand_generator_ball_speed(
//    input clk_120hz,
//    input reset,
//    input ball_dx,
//    output reg [1:0] ball_speed_gen
//    );
    
//    reg [7:0] lfsr;
//    wire feedback;
    
//    assign feedback = lfsr[7] ^ lfsr[5] ^ lfsr[4] ^ lfsr[3];
    
//    always @(posedge clk_120hz or posedge reset) begin
//        if (reset) begin
//            lfsr <= 8'hAA;
//        end else begin
//            lfsr <= {lfsr[6:0], feedback}; 
//        end
//    end
    
//    reg ball_dx_prev;
    
//    always @(posedge clk_120hz or posedge reset) begin
//        if (reset) begin
//            ball_dx_prev   <= ball_dx;
//            ball_speed_gen <= 2'b01;
//        end else begin
//            ball_dx_prev <= ball_dx;         
//            if (ball_dx != ball_dx_prev) begin
//                ball_speed_gen <= (lfsr % 3) + 1;
//            end
//        end
//    end

//endmodule

// This is ball random direction generator
module rand_generator_dx_dy(
    input clk_120hz,
    input reset,
    output ball_dx_ran,
    output ball_dy_ran
    );
    
    reg [7:0] lfsr;
    wire feedback;
    
    assign feedback = lfsr[7] ^ lfsr[5] ^ lfsr[4] ^ lfsr[3];
    
    always @(posedge clk_120hz or posedge reset) begin
        if (reset) begin
            lfsr <= 8'hAA;
        end else begin
            lfsr <= {lfsr[6:0], feedback}; 
        end
    end
    
    assign ball_dx_ran = lfsr[0];
    assign ball_dy_ran = lfsr[7];
    
endmodule

// This is powerup random coordinate generator
module rand_generator_power_up(
    input clk_120hz,
    input reset,
    output [9:0] pu_x,
    output [9:0] pu_y,
    output [10:0] pu_time
    );
    
    reg [19:0] lfsr;
    wire feedback;
    
    assign feedback = lfsr[19] ^ lfsr[16] ^ lfsr[13] ^ lfsr[12];
    
    always @(posedge clk_120hz or posedge reset) begin
        if (reset) begin
            lfsr <= 20'hABCDE;
        end else begin
            lfsr <= {lfsr[18:0], feedback}; 
        end
    end
    
    assign pu_x = lfsr[19:11] + 64;
    assign pu_y = lfsr[7:0] + 112;
//    assign pu_time = lfsr[18:10] + 600;
    assign pu_time = lfsr[17:10] + 120;
    
endmodule
