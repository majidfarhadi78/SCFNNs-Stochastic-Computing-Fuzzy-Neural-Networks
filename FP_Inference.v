`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/23/2025 08:35:52 PM
// Design Name: 
// Module Name: FP_Inference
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


module FP_Inference (input clk, input rst, input [15:0] inv, input [15:0] inw, input inx, output reg done, output reg [1:0] out);
    localparam [1:0] c = 2'h3; //
    localparam [2:0] h = 2'h2 * c;
    localparam [7:0] N_test = 8'h26; //
    localparam [15:0] zero = 16'h0000;
    localparam [15:0] one = 16'h3c00;
    reg [15:0] v [0:(c-1)][0:(h-1)];
    reg [15:0] w [0:(h-1)][0:(c-1)];
    reg x [0:(N_test-1)][0:(c-1)];
	wire [15:0] xv [0:(c-1)][0:(h-1)];
	wire done_xv [0:(c-1)][0:(h-1)];
	reg [15:0] z [0:(h-1)];
	wire done_z [0:(h-1)];
	wire [15:0] zw [0:(h-1)][0:(c-1)];
	wire done_zw [0:(h-1)][0:(c-1)];
	reg [15:0] y [0:(c-1)];
	reg [1:0] count [0:(N_test-1)];
	wire done_y [0:(c-1)];
    reg done_bs0;
	reg done_bs0_old;
	reg done_bt0;
	reg done_bt0_old;
	reg done_bt1;
	reg done_bt1_old;
	reg done_bs1;
	reg done_bs1_old;
	wire done_comp;
	reg done_comp_old;
	reg start;
	reg start_bs0;
	reg start_bt0;
	reg start_bt1;
	reg start_bs1;
	reg start_comp;
	wire [15:0] output_bt0 [0:(h-1)];
	wire [15:0] output_bs1 [0:(c-1)];
	reg [15:0] input0_comp;
	reg [7:0] i;
	reg [4:0] addvw;
	reg [8:0] addx;
	reg [7:0] addy;
	reg [1:0] m;
	reg [2:0] p;
	reg [1:0] o;
	reg [2:0] j;
	reg [2:0] k;
	reg delay;
    always @ (*) begin
	    done_bs0 = 1'b1;
		done_bt0 = 1'b1;
		for (j = 3'h0; j < h; j = j + 1'b1) begin
		    for (k = 3'h0; k < c; k = k + 1'b1) begin
			    done_bs0 = done_bs0 & done_xv[k][j];
			end
			done_bt0 = done_bt0 & done_z[j];
		end
		done_bt1 = 1'b1;
		done_bs1 = 1'b1;
		for (j = 3'h0; j < c; j = j + 1'b1) begin
			for (k = 3'h0; k < h; k = k + 1'b1) begin
				done_bt1 = done_bt1 & done_zw[k][j];
			end
			done_bs1 = done_bs1 & done_y[j];
		end
	end
	always @ (posedge clk) begin
	   if (rst) begin
	       i <= 8'h00;
	       addx <= 9'h000;
	       addy <= 8'h00;
	       addvw <= 5'h00;
		   start <= 1'b1;
           start_bs0 <= 1'b0;
		   start_bt0 <= 1'b0;
		   start_bt1 <= 1'b0;
		   start_bs1 <= 1'b0;
		   done <= 1'b0;
		   delay <= 1'b1;
		   m <= 2'h0;
           p <= 3'h0;
           o <= 2'h0;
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
                start_bs0 <= 1'b1;
		        for (j = 3'h0; j < h; j = j + 1'b1) begin
                    z[j] <= one;
                end
                for (j = 3'h0; j < c; j = j + 1'b1) begin
                    y[j] <= zero;
                end
                input0_comp <= zero;
                count[i] <= 2'h0;
            end
            else begin
                done_bs0_old <= done_bs0;
                if (done_bs0_old == 1'b0 && done_bs0 == 1'b1) begin
                    start_bs0 <= 1'b0;
                    start_bt0 <= 1'b1;
                end
                done_bt0_old <= done_bt0;
                if (done_bt0_old == 1'b0 && done_bt0 == 1'b1) begin
                    for (j = 3'h0; j < h; j = j + 1'b1) begin
                        z[j] <= output_bt0[j];
                    end
                    if (m < c - 1'b1) begin
                        m <= m + 1'b1;
                    end
                    else begin
                        m <= 2'h0;
                        start_bt0 <= 1'b0;
                        start_bt1 <= 1'b1;
                    end
                end
                done_bt1_old <= done_bt1;
                if (done_bt1_old == 1'b0 && done_bt1 == 1'b1) begin
                    start_bt1 <= 1'b0;
                    start_bs1 <= 1'b1;
                end
                done_bs1_old <= done_bs1;
                if (done_bs1_old == 1'b0 && done_bs1 == 1'b1) begin
                    for (j = 3'h0; j < c; j = j + 1'b1) begin
                        y[j] <= output_bs1[j];
                    end
                    if (p < h - 1'b1) begin
                        p <= p + 1'b1;
                    end
                    else begin
                        p <= 3'h0;
                        start_bs1 <= 1'b0;
                        start_comp <= 1'b1;
                    end
                end
                done_comp_old <= done_comp;
                if (done_comp_old == 1'b0 && done_comp == 1'b1) begin
                    if (comp) begin
                        input0_comp <= y[o];
                        count[i] <= o;
                    end
                    if (o < c - 1'b1) begin
                        o <= o + 1'b1;
                    end
                    else begin
                        o <= 2'h0;
                        start_comp <= 1'b0;
                        start <= 1'b1;
                        i <= i + 1'b1;
                    end
                end
            end
        end
        else if (addy < N_test) begin
            done <= 1'b1;
            addy <= addy + 1'b1;
            out <= count[addy];
        end
	end
	genvar jj, kk;
	generate
	    for (jj = 3'h0; jj < h; jj = jj + 1'b1) begin
		    for (kk = 3'h0; kk < c; kk = kk + 1'b1) begin
			    FP_Snorm FS0 (clk, start_bs0, {2'h0, {4{x[i][kk]}}, 10'h000}, v[kk][jj], xv[kk][jj], done_xv[kk][jj]);
            end
		    FP_Tnorm FT0 (clk, start_bt0 & ~done_bt0, z[jj], xv[m][jj], output_bt0[jj], done_z[jj]);
	    end
        for (jj = 3'h0; jj < c; jj = jj + 1'b1) begin
            for (kk = 3'h0; kk < h; kk = kk + 1'b1) begin
                FP_Tnorm FT1 (clk, start_bt1, z[kk], w[kk][jj], zw[kk][jj], done_zw[kk][jj]);
            end
            FP_Snorm FS1 (clk, start_bs1 & ~done_bs1, y[jj], zw[p][jj], output_bs1[jj], done_y[jj]);
        end
    endgenerate
    FP_Compare FC (clk, start_comp & ~done_comp, input0_comp, y[o], comp, done_comp);
endmodule

