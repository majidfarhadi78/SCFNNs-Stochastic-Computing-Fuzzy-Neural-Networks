`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/26/2025 03:24:34 PM
// Design Name: 
// Module Name: FxP_Inference_Test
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


module FxP_Inference_Test ();
    localparam [4:0] lfxp = 5'h10;
    localparam [1:0] c = 2'h2; //
    localparam [2:0] h = 2'h2 * c;
    localparam [7:0] N_test = 8'h8f; //
    reg clk;
    reg rst;
    reg [(lfxp-1):0] inv;
    reg [(lfxp-1):0] inw;
    reg inx;
    wire done;
    wire [1:0] out;
    FxP_Inference FI (clk, rst, inv, inw, inx, done, out);
    reg [(lfxp-1):0] v [0:(c-1)][0:(h-1)];
    reg [(lfxp-1):0] w [0:(h-1)][0:(c-1)];
    reg x [0:(N_test-1)][0:(c-1)];
    integer y;
    reg [4:0] addvw;
	reg [8:0] addx;
	reg [7:0] addy;
    initial begin
        $readmemb("vfxp.txt", v);
        $readmemb("wfxp.txt", w);
        $readmemb("xi.txt", x);
        y = $fopen("yifxp.txt");
        clk = 1'b0;
        rst = 1'b1;
        #10
        rst = 1'b0;
    end
    initial begin
        forever begin
            #1 clk = ~clk;
        end
    end
    always @ (posedge clk) begin
        if (rst) begin
            addvw <= 5'h00;
            addx <= 9'h000;
            addy <= 8'h00;
        end
        else if (addvw < c * h) begin
           addvw <= addvw + 1'b1;
           inv <= v[addvw/h][addvw%h];
           inw <= w[addvw/c][addvw%c];
       end
       else if (addx < c * N_test) begin
           addx <= addx + 1'b1;
           inx <= x[addx/c][addx%c];
       end
        else if (done && addy < N_test) begin
            addy <= addy + 1'b1;
            $fdisplay(y, "%d", out);
        end
    end
endmodule

