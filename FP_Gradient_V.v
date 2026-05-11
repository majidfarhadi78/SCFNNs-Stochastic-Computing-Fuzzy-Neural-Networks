`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/23/2025 09:13:24 PM
// Design Name: 
// Module Name: FP_Gradient_V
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


module FP_Gradient_V (input clk, input start, input [15:0] dv, input [15:0] y, input [15:0] target, input [15:0] w, input [15:0] a, input [15:0] b, input [15:0] x, output [15:0] out, output done);
    localparam [15:0] one = 16'h3c00;
    wire [11:0] ready;
    wire done_bs0;
    wire [15:0] sub0;
    FP_Subtract FS0 (clk, start, ready[0], y, start, ready[1], target, done_bs0, 1'b1, sub0);
    wire done_bs1;
    wire [15:0] sub1;
    FP_Subtract FS1 (clk, start, ready[2], one, start, ready[3], a, done_bs1, 1'b1, sub1);
    wire done_bs2;
    wire [15:0] sub2;
    FP_Subtract FS2 (clk, start, ready[4], one, start, ready[5], x, done_bs2, 1'b1, sub2);
    wire done_bm1;
    wire [15:0] mul1;
    wire start_bm1 = done_bs0 & done_bs1;
    FP_Multiply FM1 (clk, start_bm1, ready[6], sub0, start_bm1, ready[7], sub1, done_bm1, 1'b1, mul1);
    wire done_mul;
    reg done_mul_old;
    reg [15:0] input0_mul;
    reg [15:0] input1_mul;
    wire [15:0] output_mul;
    reg start_mul;
    wire start_done_mul = start_mul & ~done_mul;
    FP_Multiply FM0 (clk, start_done_mul, ready[8], input0_mul, start_done_mul, ready[9], input1_mul, done_mul, 1'b1, output_mul);
    reg [1:0] state;
    always @ (*) begin
        if (start && (state == 2'h0)) begin
            input0_mul = w;
            input1_mul = b;
            start_mul = 1'b1;
        end
        else if ((done_bs2 & done_mul) && (state == 2'h1)) begin
            input0_mul = output_mul;
            input1_mul = sub2;
            start_mul = 1'b1;
        end
        else if ((done_bm1 & done_mul) && (state == 2'h2)) begin
            input0_mul = output_mul;
            input1_mul = mul1;
            start_mul = 1'b1;
        end
        else if (done_mul && (state == 2'h3)) begin
            start_mul = 1'b0;
        end
    end
    always @ (posedge clk) begin
        if (!start) begin
            state <= 2'h0;
        end
        else begin
            done_mul_old <= done_mul;
            if (done_mul_old == 1'b0 && done_mul == 1'b1) begin
                state <= state + 1'b1;
            end
        end
    end
    wire start_add = (state == 2'h3);
    FP_Add FA (clk, start_add, ready[10], dv, start_add, ready[11], output_mul, done, 1'b1, out);
endmodule

