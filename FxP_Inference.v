`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/23/2025 08:26:55 PM
// Design Name: 
// Module Name: FxP_Inference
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


module FxP_Inference #(localparam [4:0] lfxp = 5'h10) (input clk, input rst, input signed [(lfxp-1):0] inv, input signed [(lfxp-1):0] inw, input inx, output reg done, output reg [1:0] out);
    localparam [1:0] c = 2'h3; //
    localparam [2:0] h = 2'h2 * c;
    localparam [7:0] N_test = 8'h26; //
    localparam signed [(lfxp-1):0] one = 16'h0100;
    localparam signed [(lfxp-1):0] zero = 16'h0000;
    reg signed [(lfxp-1):0] v [0:(c-1)][0:(h-1)];
    reg signed [(lfxp-1):0] w [0:(h-1)][0:(c-1)];
    reg x [0:(N_test-1)][0:(c-1)];
    reg signed [(lfxp-1):0] z [0:(h-1)];
    reg signed [(lfxp-1):0] y [0:(c-1)];
    reg [1:0] count [0:(N_test-1)];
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
    function automatic signed [(lfxp-1):0] mul;
        input signed [(lfxp-1):0] m1;
        input signed [(lfxp-1):0] m2;
        reg signed [((lfxp/2)-1):0] m3;
        reg signed [((lfxp/2)-1):0] m4;
        begin
            {m3, mul, m4} = m1 * m2;
        end
    endfunction
    function automatic signed [(lfxp-1):0] add;
        input signed [(lfxp-1):0] a1;
        input signed [(lfxp-1):0] a2;
        reg a3;
        begin
            {a3, add} = a1 + a2;
        end
    endfunction
    function automatic signed [(lfxp-1):0] sub;
        input signed [(lfxp-1):0] s1;
        input signed [(lfxp-1):0] s2;
        reg s3;
        begin
            {s3, sub} = s1 - s2;
        end
    endfunction
    function automatic signed [(lfxp-1):0] tnorm;
        input signed [(lfxp-1):0] tn1;
        input signed [(lfxp-1):0] tn2;
        begin
            tnorm = mul(tn1, tn2);
        end
    endfunction
    function automatic signed [(lfxp-1):0] snorm;
        input signed [(lfxp-1):0] sn1;
        input signed [(lfxp-1):0] sn2;
        begin
            snorm = sub(add(sn1, sn2), mul(sn1, sn2));
        end
    endfunction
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
                for (j = 3'h0; j < h; j = j + 1'b1) begin
                    z[j] <= one;
                end
                for (j = 3'h0; j < c; j = j + 1'b1) begin
                    y[j] <= zero;
                end
            end
            else if (m < c) begin
                m <= m + 1'b1;
                for (j = 3'h0; j < h; j = j + 1'b1) begin
                    z[j] <= tnorm(z[j], snorm({7'h00, x[i][m], 8'h00}, v[m][j]));
                end
            end
            else if (p < h) begin
                p <= p + 1'b1;
                for (j = 3'h0; j < c; j = j + 1'b1) begin
                    y[j] <= snorm(y[j], tnorm(z[p], w[p][j]));
                end
            end
            else if (o < c) begin
                o <= o + 1'b1;
                if (y[count[i]] < y[o]) begin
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

