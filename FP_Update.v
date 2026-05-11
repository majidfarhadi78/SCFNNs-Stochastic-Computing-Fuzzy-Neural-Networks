`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/23/2025 09:15:00 PM
// Design Name: 
// Module Name: FP_Update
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


module FP_Update (input clk, input start, input [15:0] d, input [15:0] old, output reg [15:0] new, output done);
    localparam [15:0] alpha = 16'h2400;
    localparam [15:0] zero = 16'h0000;
    localparam [15:0] one = 16'h3c00;
    wire [7:0] ready;
    wire done_bm;
    wire [15:0] mul;
    FP_Multiply FM (clk, start, ready[0], alpha, start, ready[1], d, done_bm, 1'b1, mul);
    wire done_bs;
    wire [15:0] sub;
    FP_Subtract FS (clk, done_bm, ready[2], old, done_bm, ready[3], mul, done_bs, 1'b1, sub);
    wire done_lt;
    wire done_gt;
    wire [7:0] less;
    wire [7:0] greater;
    FP_Less_Than FLT (clk, done_bs, ready[4], sub, done_bs, ready[5], zero, done_lt, 1'b1, less);
    FP_Greater_Than FGT (clk, done_bs, ready[6], sub, done_bs, ready[7], one, done_gt, 1'b1, greater);
    assign done = done_lt & done_gt;
    always @ (*)
    begin
        if (less[0])
        begin
            new = zero;
        end
        else if (greater[0])
        begin
            new = one;
        end
        else
        begin
            new = sub;
        end
    end
endmodule
