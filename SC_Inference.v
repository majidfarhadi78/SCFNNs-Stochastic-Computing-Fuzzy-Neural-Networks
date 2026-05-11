`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/23/2025 07:56:55 PM
// Design Name: 
// Module Name: SC_Inference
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


module SC_Inference #(localparam [4:0] lsc = 5'h10) (input clk, input rst, input [(lsc-1):0] inv, input [(lsc-1):0] inw, input inx, output reg done, output reg [1:0] out);
    localparam [1:0] c = 2'h3; //
    localparam [1:0] h = c;
    localparam [7:0] N_test = 8'h26; //
    reg [(lsc-1):0] v [0:(c-1)][0:(h-1)];
    reg [(lsc-1):0] w [0:(h-1)][0:(c-1)];
    reg x [0:(N_test-1)][0:(c-1)];
    reg [(lsc-1):0] z [0:(h-1)];
    reg [(lsc-1):0] y [0:(c-1)];
    reg [4:0] y_bin [0:(c-1)];
    reg [1:0] count [0:(N_test-1)];
    reg [4:0] leny;
    reg [2:0] j;
    reg [7:0] i;
	reg [4:0] addvw;
	reg [8:0] addx;
	reg [7:0] addy;
    reg [1:0] m;
    reg [2:0] p;
    reg [1:0] o;
    reg start;
    reg delay;
    always @ (posedge clk) begin
        if (rst) begin
	        i <= 8'h00;
	        addx <= 9'h000;
	        addy <= 8'h00;
	        addvw <= 5'h00;
		    done <= 1'b0;
		    start <= 1'b1;
		    delay <= 1'b1;
        end
	    else if (delay) begin
	        delay <= 1'b0;
	    end
	    else if (addvw < c * h) begin
            addvw <= addvw + 1'b1;
            v[addvw/h][addvw%h] <= inv;
            w[addvw/c][addvw%c] <= inw;
        end
        else if (addx < c * N_test) begin
            addx <= addx + 1'b1;
            x[addx/c][addx%c] <= inx;
        end
        else if (i < N_test) begin
            if (start) begin
                start <= 1'b0;
                count[i] <= 2'h0;
                m <= 2'h0;
                p <= 3'h0;
                o <= 2'h1;
		        leny <= 5'h00;
		        for (j = 3'h0; j < h; j = j + 1'b1) begin
                    z[j] <= {lsc{1'b1}};
                end
                for (j = 3'h0; j < c; j = j + 1'b1) begin
                    y[j] <= {lsc{1'b0}};
                    y_bin[j] <= 5'h00;
                end
            end
            else if (m < c) begin
                m <= m + 1'b1;
                for (j = 3'h0; j < h; j = j + 1'b1) begin
                    z[j] <= z[j] & ({lsc{x[i][m]}} | v[m][j]);
                end
            end
            else if (p < h) begin
                p <= p + 1'b1;
                for (j = 3'h0; j < c; j = j + 1'b1) begin
                    y[j] <= y[j] | (z[p] & w[p][j]);
                end
            end
            else if (leny < lsc) begin
                leny <= leny + 1'b1;
                for (j = 3'h0; j < c; j = j + 1'b1) begin
                    y_bin[j] <= y_bin[j] + y[j][leny];
                end
            end
            else if (o < c) begin
                o <= o + 1'b1;
                if (y_bin[count[i]] < y_bin[o]) begin
                    count[i] <= o;
                end
            end
            else begin
                i <= i + 1'b1;
                start <= 1'b1;
            end
        end
        else if (addy < N_test) begin
            done <= 1'b1;
            addy <= addy + 1'b1;
            out <= count[addy];
       end
    end
endmodule

