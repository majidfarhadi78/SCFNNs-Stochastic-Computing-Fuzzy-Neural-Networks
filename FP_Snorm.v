`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/23/2025 08:50:33 PM
// Design Name: 
// Module Name: FP_Snorm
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


module FP_Snorm(input clk, input start, input [15:0] a, input [15:0] b, output [15:0] c, output done);
    wire [5:0] ready;
    wire [15:0] addition;
    wire [15:0] multiplication;
    wire done_add, done_mul;
    wire start_sub = done_add & done_mul;
    FP_Add FA (clk, start, ready[0], a, start, ready[1], b, done_add, 1'b1, addition);
    FP_Multiply FM (clk, start, ready[2], a, start, ready[3], b, done_mul, 1'b1, multiplication);
    FP_Subtract FS (clk, start_sub, ready[4], addition, start_sub, ready[5], multiplication, done, 1'b1, c);
endmodule

