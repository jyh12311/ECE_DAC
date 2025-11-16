`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/11/16 08:53:32
// Design Name: 
// Module Name: segment_array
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

module segment_array(clk, rst, dac_tmp, seg_data, seg_sel);
input clk, rst;
input [7:0] dac_tmp;
wire [11:0] dac_bcd;
reg [3:0] bcd;
output reg [7:0] seg_data;
output reg [7:0] seg_sel;

bin2bcd U1(clk, rst, dac_tmp, dac_bcd);


always @(posedge clk or negedge rst) begin
    if(!rst) seg_sel <= 8'b11111110;
    else seg_sel <= {seg_sel[6:0], seg_sel[7]};
end

always @(*) begin
    case(bcd)
        0 : seg_data <= 8'b11111100;
        1 : seg_data <= 8'b01100000;
        2 : seg_data <= 8'b11011010;
        3 : seg_data <= 8'b11110010;
        4 : seg_data <= 8'b01100110;
        5 : seg_data <= 8'b10110110;
        6 : seg_data <= 8'b10111110;
        7 : seg_data <= 8'b11100000;
        8 : seg_data <= 8'b11111110;
        9 : seg_data <= 8'b11110110;
        default : seg_data <= 8'b00000000;       
    endcase
end

always @(*) begin
    case(seg_sel)
        8'b11111110: bcd <= dac_bcd[3:0];
        8'b11111101: bcd <= dac_bcd[7:4];
        8'b11111011: bcd <= dac_bcd[11:8];
        8'b11110111 : bcd <= 4'b0000;
        8'b11101111 : bcd <= 4'b0000;
        8'b11011111 : bcd <= 4'b0000;
        8'b10111111 : bcd <= 4'b0000;
        8'b01111111 : bcd <= 4'b0000;
        default : bcd <= 4'b0000;        
    endcase 
end
endmodule
