`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/23/2025 08:51:39 PM
// Design Name: 
// Module Name: FP_Tnorm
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


module FP_Tnorm (input clk, input start, input [15:0] a, input [15:0] b, output [15:0] c, output done);
    wire [1:0] ready;
    FP_Multiply FM (clk, start, ready[0], a, start, ready[1], b, done, 1'b1, c);
endmodule

