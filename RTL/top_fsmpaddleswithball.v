`timescale 1ns / 1ps

module top_fsmpaddleswithball(
    input clk_100Mhz,
    input reset,
    input [1:0] pad_1,
    input [1:0] pad_2,
    input noob_switch,
    input cpu_switch,
    input boss_cpu,
    output noob_ind,
    output cpu_ind,
    output boss_ind,
    output [7:0] ssd_an,
    output [7:0] ssd_digit,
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
    reg [7:0] pad1_height;
    reg [7:0] pad2_height;
    wire [7:0] pad1_height_wire;
    wire [7:0] pad2_height_wire;
    
    parameter RADIUS = 8;
    parameter RADIUS_SQ = 64;
    
    parameter POWERUP_SIZE = 30;
    
    wire clk_25Mhz;
    wire clk_120hz;
    wire clk_500hz;
    wire clk_60hz;
    
    reg [9:0] ball_x;
    reg [9:0] ball_y;
    reg ball_dx;
    reg ball_dy;
    wire ball_dx_ran;
    wire ball_dy_ran;
    reg [3:0] ball_speed;
    
    reg [1:0] pla1_score;
    reg [1:0] pla2_score;
    
    reg [9:0] pad_1_x;
    reg [9:0] pad_1_y;
    reg [9:0] pad_2_x;
    reg [9:0] pad_2_y;
    reg [3:0] pad_speed;
    wire signed [10:0] diff_x;
    wire signed [10:0] diff_y;
    reg game_over;
    reg start_screen;
    reg cpu_or_player;
    wire cpu_player;
    
    reg [8:0] counter;
    reg pu_collected;
    wire pu_active;
    wire [9:0] pu_x;
    wire [9:0] pu_y;
    
    localparam START = 3'b000;
    localparam RESET = 3'b001;
    localparam WAIT = 3'b010;
    localparam IDLE = 3'b011;
    localparam PLAY = 3'b100;
    localparam MISS = 3'b101;
    reg [2:0] state;
    
    clock_divider_120hz clock_gen_120hz (
        .clock_100Mhz(clk_100Mhz),
        .reset(reset),
        .clock_120hz(clk_120hz)
    );
    
    clock_divider_500hz clock_gen_500hz (
        .clock_100Mhz(clk_100Mhz),
        .reset(reset),
        .clock_500hz(clk_500hz)
    );
    
    clock_divider_60hz clock_gen_60hz (
        .clock_100Mhz(clk_100Mhz),
        .reset(reset),
        .clock_60hz(clk_60hz)
    );
    
    // THIS CHANGES THE BALL SPEED EVERYTIME IT CHANGES THE X DIRECTION
//    rand_generator_ball_speed ball_speed_ran (
//        .clk_120hz(clk_120hz),
//        .reset(reset),
//        .ball_dx(ball_dx),
//        .ball_speed_gen(ball_speed)
//    );
    
    rand_generator_dx_dy ball_direction_ran (
        .clk_120hz(clk_120hz),
        .reset(reset),
        .ball_dx_ran(ball_dx_ran),
        .ball_dy_ran(ball_dy_ran)
    );
    
    power_ups pu_inst(
        .clk_60hz(clk_60hz),
        .clk_120hz(clk_120hz),
        .reset(reset || state != PLAY),
        .pu_collected(pu_collected),
        .pu_active(pu_active),
        .curr_ran_x(pu_x),
        .curr_ran_y(pu_y)
    );
    
    sevseg_score ssd_inst (
        .clk_500hz(clk_500hz),
        .reset(reset),
        .pla1_score(pla1_score),
        .pla2_score(pla2_score),
        .an(ssd_an),
        .digit(ssd_digit)
    );
    
    renderer renderer_inst (
        .clk_100Mhz(clk_100Mhz),
        .reset(reset),
        .ball_x(ball_x),
        .ball_y(ball_y),
        .pad_1_x(pad_1_x),
        .pad_1_y(pad_1_y),
        .pad_2_x(pad_2_x),
        .pad_2_y(pad_2_y),
        .pad1_height(pad1_height_wire),
        .pad2_height(pad2_height_wire),
        .pla1_score(pla1_score),
        .pla2_score(pla2_score),
        .game_over(game_over),
        .start_screen(start_screen),
        .cpu_switch(cpu_player),
        .pu_x(pu_x),
        .pu_y(pu_y),
        .pu_active(pu_active),
        .hsync(hsync),
        .vsync(vsync),
        .vga_r(vga_r),
        .vga_g(vga_g),
        .vga_b(vga_b)
    );
    
    assign noob_ind = noob_switch;
    assign cpu_ind = cpu_switch;
    assign boss_ind = boss_cpu;
    assign cpu_player = cpu_or_player;
    assign pad1_height_wire = pad1_height;
    assign pad2_height_wire = pad2_height;
    
    always @(posedge clk_60hz or posedge reset) begin
        if (reset) begin
            state <= START;
            pla1_score <= 0;
            pla2_score <= 0;
            
            start_screen <= 1;
            ball_x  <= 320;
            ball_y  <= 240;
            ball_dx <= 0;
            ball_dy <= 0;
            pad1_height <= 70;
            pad2_height <= 70;
            
            game_over <= 0;
        end else begin
        //Conditions for the paddle moment
            case (state)
                START : begin
                        if (noob_switch == 1)
                            ball_speed <= 4;
                        else
                            ball_speed <= 8;
                            
                        if (ball_dx == 0) begin
                        if (ball_x >= (SCREEN_WIDTH - BORDER_WIDTH - RADIUS)) begin
                                ball_dx <= 1;
                                ball_x <= ball_x - ball_speed;
                            end else 
                                ball_x <= ball_x + ball_speed;
                        end else begin
                            if (ball_x <= BORDER_WIDTH + RADIUS) begin
                                ball_dx <= 0;
                                ball_x <= ball_x + ball_speed;
                            end else 
                                ball_x <= ball_x - ball_speed;
                        end
            
                        if (ball_dy == 0) begin
                            if (ball_y >= (SCREEN_HEIGHT - BORDER_WIDTH - RADIUS - 1)) begin
                                ball_dy <= 1;
                                ball_y <= ball_y - ball_speed;
                            end else 
                                ball_y <= ball_y + ball_speed;
                        end else begin
                            if (ball_y <= BORDER_WIDTH + RADIUS + 1) begin
                                ball_dy <= 0;
                                ball_y <= ball_y + ball_speed;
                            end else 
                                ball_y <= ball_y - ball_speed;
                        end
           
                        if(&(pad_1 & pad_2))
                            state <= WAIT;
                        end
                        
                RESET : begin
                            game_over <= 0;
                            pla1_score <= 0;
                            pla2_score <= 0;
                            state <= WAIT;
                        end
                        
                WAIT : begin
                        pad_1_x <= 2*BORDER_WIDTH;
                        pad_1_y <= 240 - (pad1_height/2);
                        pad_2_x <= SCREEN_WIDTH - (2*BORDER_WIDTH) - PADDLE_WIDTH;
                        pad_2_y <= 240 - (pad2_height/2);
                        ball_x  <= 320;
                        ball_y  <= 240;
                        pad1_height <= 70;
                        pad2_height <= 70;
                        start_screen <= 0;
                        pu_collected <= 1;
                        if (pad_1 == 2'b00 && pad_2 == 2'b00) begin
                            state <= IDLE;
                        end
                        end
                        
                IDLE : begin
                        ball_dx <= ball_dx_ran;
                        ball_dy <= ball_dy_ran;
                        if(noob_switch == 1) begin
                            ball_speed <= 5;
                        end else begin
                            ball_speed <= 8;
                        end
                        if (pad_1 || pad_2)
                            state <= PLAY;
                       end
                
                PLAY : begin
                            if(noob_switch == 1) begin
                                pad_speed <= 6;
                            end else begin
                                pad_speed <= 9;
                            end
                        
                            //Conditions for the Paddle Moment
                            if (cpu_switch == 0) begin
                                if(pad_1 == 2'b10) begin
                                    if(pad_1_y > BORDER_WIDTH - 1)
                                        pad_1_y <= pad_1_y - pad_speed;
                                end else if(pad_1 == 2'b01) begin
                                    if(pad_1_y < (SCREEN_HEIGHT - pad1_height - BORDER_WIDTH - 1))
                                        pad_1_y <= pad_1_y + pad_speed;
                                end
                            end else begin
                                //This if condition is for the Boss CPU or Beatable CPU
                                if (boss_cpu == 0) begin
                                    if (ball_dx == 1 && ball_x < 200) begin
                                        if(ball_y < (pad_1_y + (pad1_height/2) - (ball_speed - 0))) begin
                                                if(pad_1_y > BORDER_WIDTH - 1)
                                                    pad_1_y <= pad_1_y - (ball_speed - 0);
                                        end else if (ball_y > (pad_1_y + (pad1_height/2) + (ball_speed - 0))) begin
                                                if(pad_1_y < (SCREEN_HEIGHT - pad1_height - BORDER_WIDTH - 1))
                                                    pad_1_y <= pad_1_y + (ball_speed - 0);
                                        end
                                    end else begin
                                        if(pad_1_y + (pad1_height/2) > 244) begin
                                                    pad_1_y <= pad_1_y - (pad_speed - 2);
                                        end else if (pad_1_y + (pad1_height/2) < 236) begin
                                                    pad_1_y <= pad_1_y + (pad_speed - 2);
                                        end
                                    end
                                end else begin
                                    if (ball_dx == 1 && ball_x < 320) begin
                                        if(ball_y < (pad_1_y + (pad1_height/2) - (ball_speed - 0))) begin
                                                if(pad_1_y > BORDER_WIDTH - 1)
                                                    pad_1_y <= pad_1_y - (ball_speed - 0);
                                        end else if (ball_y > (pad_1_y + (pad1_height/2) + (ball_speed - 0))) begin
                                                if(pad_1_y < (SCREEN_HEIGHT - pad1_height - BORDER_WIDTH - 1))
                                                    pad_1_y <= pad_1_y + (ball_speed - 0);
                                        end
                                    end else begin
                                        if(pad_1_y + (pad1_height/2) > 244) begin
                                                    pad_1_y <= pad_1_y - 7;
                                        end else if (pad_1_y + (pad1_height/2) < 236) begin
                                                    pad_1_y <= pad_1_y + 7;
                                        end
                                    end
                                end
                            end
                
                            if(pad_2 == 2'b10) begin
                                if(pad_2_y > BORDER_WIDTH - 1)
                                    pad_2_y <= pad_2_y - pad_speed;
                            end else if(pad_2 == 2'b01) begin
                                if(pad_2_y < (SCREEN_HEIGHT - pad2_height - BORDER_WIDTH - 1))
                                    pad_2_y <= pad_2_y + pad_speed;
                            end
                
                            //Conditions for the ball moment
                            //x direction
                            if (ball_dx == 0) begin
                                if ((ball_x >= (pad_2_x - RADIUS)) && ((ball_y + RADIUS >= pad_2_y) && (ball_y <= (pad_2_y + pad2_height + RADIUS)))) begin
                                    ball_dx <= 1;
                                    ball_x <= ball_x - ball_speed;
                                    
                                    //Segmented paddle speed if statements
                                    if (noob_switch == 1) begin
                                        if (ball_y < (pad_2_y + (pad2_height >> 2))) begin
                                            ball_speed <= 8;
                                        end else if (ball_y < (pad_2_y + (pad2_height >> 2) + (pad2_height >> 3))) begin
                                            ball_speed <= 6;
                                        end else if (ball_y < (pad_2_y + pad2_height - (pad2_height >> 2) - (pad2_height >> 3))) begin
                                            ball_speed <= 5;
                                        end else if (ball_y < (pad_2_y + pad2_height - (pad2_height >> 2))) begin
                                            ball_speed <= 6;
                                        end else begin
                                            ball_speed <= 8;
                                        end
                                    end else begin
                                        if (ball_y < (pad_2_y + (pad2_height >> 2))) begin
                                            ball_speed <= 11;
                                        end else if (ball_y < (pad_2_y + (pad2_height >> 2) + (pad2_height >> 3))) begin
                                            ball_speed <= 9;
                                        end else if (ball_y < (pad_2_y + pad2_height - (pad2_height >> 2) - (pad2_height >> 3))) begin
                                            ball_speed <= 8;
                                        end else if (ball_y < (pad_2_y + pad2_height - (pad2_height >> 2))) begin
                                            ball_speed <= 9;
                                        end else begin
                                            ball_speed <= 11;
                                        end
                                    end
                                    
                                //reset condition
                                end else if ((ball_x >= (pad_2_x - RADIUS)) && ~((ball_y + RADIUS >= pad_2_y) && (ball_y <= (pad_2_y + pad2_height + RADIUS)))) begin
                                    cpu_or_player <= cpu_switch;
                                    state <= MISS;
                                    if (ball_x <= 320)
                                        pla2_score <= pla2_score + 1;
                                    else
                                        pla1_score <= pla1_score + 1;
                                end else 
                                    ball_x <= ball_x + ball_speed;
                            end else begin
                                if ((ball_x <= RADIUS + pad_1_x + PADDLE_WIDTH) && ((ball_y + RADIUS >= pad_1_y) && (ball_y <= (pad_1_y + pad1_height + RADIUS)))) begin
                                    ball_dx <= 0;
                                    ball_x <= ball_x + ball_speed;
                                    
                                    //Segmented paddle speed if statements
                                    if (noob_switch == 1) begin
                                        if (ball_y < (pad_1_y + (pad1_height >> 2))) begin
                                            ball_speed <= 8;
                                        end else if (ball_y < (pad_1_y + (pad1_height >> 2) + (pad1_height >> 3))) begin
                                            ball_speed <= 6;
                                        end else if (ball_y < (pad_1_y + pad1_height - (pad1_height >> 2) - (pad1_height >> 3))) begin
                                            ball_speed <= 5;
                                        end else if (ball_y < (pad_1_y + pad1_height - (pad1_height >> 2))) begin
                                            ball_speed <= 6;
                                        end else begin
                                            ball_speed <= 8;
                                        end
                                    end else begin
                                        if (ball_y < (pad_1_y + (pad1_height >> 2))) begin
                                            ball_speed <= 11;
                                        end else if (ball_y < (pad_1_y + (pad1_height >> 2) + (pad1_height >> 3))) begin
                                            ball_speed <= 9;
                                        end else if (ball_y < (pad_1_y + pad1_height - (pad1_height >> 2) - (pad1_height >> 3))) begin
                                            ball_speed <= 8;
                                        end else if (ball_y < (pad_1_y + pad1_height - (pad1_height >> 2))) begin
                                            ball_speed <= 9;
                                        end else begin
                                            ball_speed <= 11;
                                        end
                                    end
                                    
                                //reset condition
                                end else if ((ball_x <= RADIUS + pad_1_x + PADDLE_WIDTH) && ~((ball_y + RADIUS >= pad_1_y) && (ball_y <= (pad_1_y + pad1_height + RADIUS)))) begin
                                    cpu_or_player <= cpu_switch;
                                    state <= MISS;
                                    if (ball_x <= 320)
                                        pla2_score <= pla2_score + 1;
                                    else
                                        pla1_score <= pla1_score + 1;
                                end else 
                                    ball_x <= ball_x - ball_speed;
                            end
                            //y direction
                            if (ball_dy == 0) begin
                                if (ball_y >= (SCREEN_HEIGHT - RADIUS - BORDER_WIDTH - 1)) begin
                                    ball_dy <= 1;
                                    ball_y <= ball_y - ball_speed;
                                end else 
                                    ball_y <= ball_y + ball_speed;
                            end else begin
                                if (ball_y <= RADIUS + BORDER_WIDTH + 1) begin
                                    ball_dy <= 0;
                                    ball_y <= ball_y + ball_speed;
                                end else 
                                    ball_y <= ball_y - ball_speed;
                            end
                            
                            //Conditions for the powerup
                            pu_collected <= 0;
                            if(pu_active == 1) begin
                                if((ball_x + RADIUS >= pu_x) && (ball_x - RADIUS <= pu_x + POWERUP_SIZE) && (ball_y + RADIUS >= pu_y) && (ball_y - RADIUS <= pu_y + POWERUP_SIZE)) begin
                                    if(ball_dx == 0) begin
                                        pad1_height <= 140;
                                        if (pad_1_y > (SCREEN_HEIGHT - 140 - BORDER_WIDTH - 1))
                                            pad_1_y <= SCREEN_HEIGHT - 140 - BORDER_WIDTH - 1;
                                    end
                                    else begin
                                        pad2_height <= 140;
                                        if (pad_2_y > (SCREEN_HEIGHT - 140 - BORDER_WIDTH - 1))
                                            pad_2_y <= SCREEN_HEIGHT - 140 - BORDER_WIDTH - 1;
                                    end
                                    pu_collected <= 1;
                                    counter <= 480;
                                end
                            end
                            if(counter > 0) begin
                                counter <= counter - 1;
                                pu_collected <= 1;
                            end
                            if(counter == 1) begin
                                pad1_height <= 70;
                                pad2_height <= 70;
                            end
                       end   

                MISS : begin
                            if (pla1_score == 3 || pla2_score == 3) begin
                                game_over <= 1;
                                if(&(pad_1 & pad_2))
                                    state <= RESET;
                            end else
                                state <= WAIT;
                       end
                
                default: state <= START;
            endcase
        end
    end
    
endmodule