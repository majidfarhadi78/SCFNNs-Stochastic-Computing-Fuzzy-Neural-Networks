`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/23/2025 08:54:25 PM
// Design Name: 
// Module Name: FP_Compare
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


module FP_Compare (input clk, input start, input [15:0] a, input [15:0] b, output c, output done);
    wire [1:0] ready;
    wire [6:0] less;
    FP_Less_Than FLT (clk, start, ready[0], a, start, ready[1], b, done, 1'b1, {less, c});
endmodule
