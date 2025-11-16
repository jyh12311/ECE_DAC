`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/11/16 09:52:50
// Design Name: 
// Module Name: Text_LCD
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module calc_lev(level, lev_hunds, lev_tens, lev_ones);
    input [7:0] level;
    output reg [3:0] lev_hunds; 
    output reg [3:0] lev_tens;
    output reg [3:0] lev_ones;
    integer a;
    always @(*) begin
        lev_hunds = level/100;
        a = level %100;
        lev_tens = a/10;
        lev_ones = a%10;  
    end
    
endmodule

module calc_voltage(level, v_int, v_01, v_02);
    input [7:0] level;
    output reg [3:0] v_int;
    output reg [3:0] v_01;
    output reg [3:0] v_02;
    
    integer v100;
    integer frac;
    
    always @(*) begin
        v100 = (500*level)/255;
        v_int = v100 /100;
        frac = v100 % 100;
        v_01 = frac/10;
        v_02 = frac%10;    
    end
endmodule

module Text_Lcd(rst, clk, LCD_E, LCD_RS, LCD_RW, LCD_DATA, level);
    input rst, clk;
    input [7:0] level;
    output LCD_E;
    output reg  LCD_RS, LCD_RW;
    output reg [7:0] LCD_DATA;
    //output reg [7:0] LED_out;
    
    reg [2:0] state;
    parameter DELAY = 3'b000,
               FUNCTION_SET = 3'b001,
               ENTRY_MODE   = 3'b010,
               DISP_ONOFF   = 3'b011,
               LINE1        = 3'b100,
               LINE2        = 3'b101,
               DELAY_T      = 3'b110,
               CLEAR_DISP   = 3'b111;
    integer cnt;
    
    wire [3:0] v_int, v_01, v_02;
    calc_voltage(level, v_int, v_01, v_02);
    wire [7:0] ch_int  = 8'h30 + v_int;   // '0' + 정수 부분
    wire [7:0] ch_01   = 8'h30 + v_01;    // '0' + 소수 첫째 자리
    wire [7:0] ch_02  = 8'h30 + v_02;   // '0' + 소수 둘째 자리
    
    wire [3:0] lev_hunds, lev_tens, lev_ones;
    calc_lev(level, lev_hunds, lev_tens, lev_ones);
    wire [7:0] l_hunds  = 8'h30 + lev_hunds;   // '0' + 정수 부분
    wire [7:0] l_tens   = 8'h30 + lev_tens;    // '0' + 소수 첫째 자리
    wire [7:0] l_ones   = 8'h30 + lev_ones;   // '0' + 소수 둘째 자리
    
    always @(posedge clk or negedge rst) begin
        if(!rst)
            state = DELAY;
        else begin
            case(state)
                DELAY: begin
                    //LED_out = 8'b1000_0000;
                    if(cnt == 70) state = FUNCTION_SET ;
                end
                FUNCTION_SET: begin
                    //LED_out = 8'b0100_0000;
                    if(cnt == 30) state = DISP_ONOFF;
                end
                DISP_ONOFF: begin
                    //LED_out = 8'b0010_0000;
                    if(cnt == 30) state = ENTRY_MODE;
                end
                ENTRY_MODE: begin
                    //LED_out = 8'b0001_0000;
                    if(cnt== 30) state = LINE1;
                end
                LINE1: begin
                    //LED_out = 8'b0000_1000;
                    if(cnt == 20) state = LINE2;
                end
                LINE2: begin
                    //LED_out = 8'b0000_0100;
                    if(cnt == 20) state = DELAY_T;
                end
                DELAY_T: begin
                    //LED_out = 8'b0000_0010;
                    if(cnt == 5) state = CLEAR_DISP;
                end
                CLEAR_DISP: begin
                    //LED_out = 8'b0000_0001;
                    if(cnt == 5) state = LINE1;
                end
                default : state = DELAY;              
            endcase
        end
    end
    
    always @(posedge clk or negedge rst) begin
        if(!rst)
            cnt = 0;
        else begin
            case(state)
                DELAY: 
                    if(cnt >= 70) cnt = 0;
                    else cnt = cnt + 1;
                 FUNCTION_SET :
                    if(cnt >= 30) cnt = 0;
                    else cnt = cnt + 1;   
                 DISP_ONOFF:
                     if(cnt >= 30) cnt = 0;
                      else cnt = cnt + 1;   
                 ENTRY_MODE:
                    if(cnt >= 30) cnt = 0;
                    else cnt = cnt + 1;   
                 LINE1:
                    if(cnt >= 20) cnt = 0;
                    else cnt = cnt + 1;   
                 LINE2:
                    if(cnt >= 20) cnt = 0;
                    else cnt = cnt + 1;   
                 DELAY_T:
                    if(cnt >= 5) cnt = 0;
                    else cnt = cnt + 1;   
                 CLEAR_DISP:
                    if(cnt >= 5) cnt = 0;
                    else cnt = cnt + 1;   
                 default: state = DELAY;  
            endcase
        end
    end
    
    always @(posedge clk or negedge rst) begin
        if(!rst)
            {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_1_0000_0000;
        else begin
            case(state)
                FUNCTION_SET:
                    {LCD_RS, LCD_RW, LCD_DATA} = 10'b0_0_0011_1000;
                DISP_ONOFF:
                    {LCD_RS, LCD_RW, LCD_DATA} = 10'b0_0_0000_1100;
                ENTRY_MODE:
                    {LCD_RS, LCD_RW, LCD_DATA} = 10'b0_0_0000_0110;
                LINE1:
                    begin
                        case(cnt)
                            00: {LCD_RS, LCD_RW, LCD_DATA} = 10'b0_0_1000_0000;
                            01: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0010_0000;
                            02: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0010_0000;
                            03: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0100_1100; // 'L'
                            04: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0110_0101; // 'e'
                            05: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0111_0110; // 'v'
                            06: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0110_0101; // 'e'
                            07: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0110_1100; // 'l'
                            08: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0011_1010; // ':'
                            09: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0010_0000; // ' ' (space;
                            10: {LCD_RS, LCD_RW, LCD_DATA} = {1, 0, l_hunds};
                            11: {LCD_RS, LCD_RW, LCD_DATA} = {1, 0, l_tens};
                            12: {LCD_RS, LCD_RW, LCD_DATA} = {1, 0, l_ones};
                            13: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0010_0000;
                            14: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0010_0000;
                            15: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0010_0000;
                            16: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0010_0000;
                            default: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0010_0000;
                        endcase
                    end
                LINE2:
                    begin
                        case(cnt)
                            00: {LCD_RS, LCD_RW, LCD_DATA} = 10'b0_0_1100_0000;
                            01: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0101_0110; // 'V'
                            02: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0110_1111; // 'o'
                            03: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0110_1100; // 'l'
                            04: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0111_0100; // 't'
                            05: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0110_0001; // 'a'
                            06: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0110_0111; // 'g'
                            07: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0110_0101; // 'e'
                            08: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0011_1010; // ':'
                            09: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0010_0000; // ' ' (space)
                            10: {LCD_RS, LCD_RW, LCD_DATA} = {1, 0, ch_int};
                            11: {LCD_RS, LCD_RW, LCD_DATA} = {1, 0, ch_01};
                            12: {LCD_RS, LCD_RW, LCD_DATA} = {1, 0, ch_02};
                            13: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0101_0110; // 'V'
                            14: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0010_0000; // space
                            15: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0010_0000; // space
                            16: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0010_0000; // space
                            default: {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_0_0010_0000;
                        endcase
                    end                
                DELAY_T:
                    {LCD_RS, LCD_RW, LCD_DATA} = 10'b0_0_0000_0010;
                CLEAR_DISP:
                   {LCD_RS, LCD_RW, LCD_DATA} = 10'b0_0_0000_0001; 
                default: 
                    {LCD_RS, LCD_RW, LCD_DATA} = 10'b1_1_0000_0000;
                
            endcase
        end
    end
    
    assign LCD_E = clk;
endmodule
