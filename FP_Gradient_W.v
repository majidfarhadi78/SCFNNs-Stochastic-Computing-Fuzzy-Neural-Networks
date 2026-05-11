`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/23/2025 09:14:16 PM
// Design Name: 
// Module Name: FP_Gradient_W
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


module FP_Gradient_W (input clk, input start, input [15:0] dw, input [15:0] y, input [15:0] target, input [15:0] z, input [15:0] a, output [15:0] out, output done);
    localparam [15:0] one = 16'h3c00;
    wire [7:0] ready;
    wire done_bs0;
    wire done_bs1;
    wire [15:0] sub0;
    wire [15:0] sub1;
    FP_Subtract FS0 (clk, start, ready[0], y, start, ready[1], target, done_bs0, 1'b1, sub0);
    FP_Subtract FS1 (clk, start, ready[2], one, start, ready[3], a, done_bs1, 1'b1, sub1);
    wire done_bs = done_bs0 & done_bs1;
    wire done_mul;
    reg done_mul_old;
    reg [15:0] input0_mul;
    reg [15:0] input1_mul;
    wire [15:0] output_mul;
    reg [1:0] state;
    reg start_mul;
    wire start_done_mul = start_mul & ~done_mul;
    FP_Multiply FM (clk, start_done_mul, ready[4], input0_mul, start_done_mul, ready[5], input1_mul, done_mul, 1'b1, output_mul);
    always @ (*) begin
        if (done_bs && (state == 2'h0)) begin
            input0_mul = sub0;
            input1_mul = sub1;
            start_mul = 1'b1;
        end
        else if (done_mul && (state == 2'h1)) begin
            input0_mul = output_mul;
            input1_mul = z;
            start_mul = 1'b1;
        end
        else if (done_mul && (state == 2'h2))begin
            start_mul = 1'b0;
        end
    end
    always @ (posedge clk) begin
        if (!done_bs) begin
            state <= 2'h0;
        end
        else begin
            done_mul_old <= done_mul;
            if (done_mul_old == 1'b0 && done_mul == 1'b1) begin
                state <= state + 1'b1;
            end
         end
    end
    wire start_add = (state == 2'h2);
    FP_Add FA (clk, start_add, ready[6], dw, start_add, ready[7], output_mul, done, 1'b1, out);
endmodule

