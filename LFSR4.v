`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/23/2025 08:13:33 PM
// Design Name: 
// Module Name: LFSR4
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


module LFSR4 (input clk, input rst, input [3:0] init, output reg [3:0] out);
    always @ (posedge clk)
    begin
        if (rst)
        begin
            out <= init;
        end
        else
        begin
            out <= {out[2] ^ out[3], out[1], out[0], out[3]};
        end
    end
endmodule

