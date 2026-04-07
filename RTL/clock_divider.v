`timescale 1ns / 1ps

// 50 MHz Clock Divider
//module clock_divider_50Mhz(output clock_50Mhz, input clock_100Mhz, reset);
//    reg clock_temp;
//    assign clock_50Mhz = clock_temp;
    
//    always @(posedge clock_100Mhz) begin
//        if(reset == 1) begin
//            clock_temp <= 0;
//        end
//        else begin
//            clock_temp <= ~clock_temp;
//        end
//    end
//endmodule

// 25 MHz Clock Divider
module clock_divider_25Mhz(output clock_25Mhz, input clock_100Mhz, reset);
    reg clock_temp;
    assign clock_25Mhz = clock_temp;
    reg [2:0] counter;

    always @(posedge clock_100Mhz) begin
        if(reset == 1) begin
            clock_temp <= 0;
            counter <= 0;
        end
        else begin
            if(counter == 1) begin 
                counter <= 0;
                clock_temp <= ~clock_temp;
            end
            else 
                counter <= counter + 1;
        end
    end
endmodule

// 120 Hz Clock Divider
module clock_divider_120hz(output clock_120hz, input clock_100Mhz, input reset);
    reg [31:0] counter;
    reg clock_temp;
    assign clock_120hz = clock_temp;
 
    always @(posedge clock_100Mhz) begin
        if(reset == 1) begin
            counter <= 0;
            clock_temp <= 0;
        end
        else begin
            if(counter == 416666) begin
                counter <= 0;
                clock_temp <= ~clock_temp;
            end
            else
                counter <= counter + 1;
        end
    end
endmodule

// 500 Hz Clock Divider
module clock_divider_500hz(output clock_500hz, input clock_100Mhz, input reset);
    reg [31:0] counter;
    reg clock_temp;
    assign clock_500hz = clock_temp;
 
    always @(posedge clock_100Mhz) begin
        if(reset == 1) begin
            counter <= 0;
            clock_temp <= 0;
        end
        else begin
            if(counter == 99999) begin
                counter <= 0;
                clock_temp <= ~clock_temp;
            end
            else
                counter <= counter + 1;
        end
    end
endmodule

// 60 Hz Clock Divider
module clock_divider_60hz(output clock_60hz, input clock_100Mhz, input reset);
    reg [31:0] counter;
    reg clock_temp;
    assign clock_60hz = clock_temp;
 
    always @(posedge clock_100Mhz) begin
        if(reset == 1) begin
            counter <= 0;
            clock_temp <= 0;
        end
        else begin
            // 100MHz / (60Hz * 2) - 1 = 833,333
            if(counter == 833333) begin
                counter <= 0;
                clock_temp <= ~clock_temp;
            end
            else
                counter <= counter + 1;
        end
    end
endmodule
