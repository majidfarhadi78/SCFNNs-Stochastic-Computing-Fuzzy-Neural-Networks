`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/23/2025 08:55:12 PM
// Design Name: 
// Module Name: FP_Training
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


module FP_Training (input clk, input rst, input inx, input int, output reg done, output reg [15:0] outv, output reg [15:0] outw);
    localparam [1:0] c = 2'h3; //
    localparam [2:0] h = 2'h2 * c;
    localparam [8:0] N_train = 9'h070; //
    localparam [3:0] epoch = 4'h8;
    localparam [15:0] zero = 16'h0000;
    localparam [15:0] one = 16'h3c00;
    reg [15:0] v [0:(c-1)][0:(h-1)];
    wire [15:0] newv [0:(c-1)][0:(h-1)];
    reg [15:0] w [0:(h-1)][0:(c-1)];
    wire [15:0] neww [0:(h-1)][0:(c-1)];
    reg x [0:(N_train-1)][0:(c-1)];
	wire [15:0] xv [0:(c-1)][0:(h-1)];
	wire done_xv [0:(c-1)][0:(h-1)];
	reg [15:0] z [0:(h-1)][0:c];
	wire done_z [0:(h-1)];
	wire [15:0] zw [0:(h-1)][0:(c-1)];
	wire done_zw [0:(h-1)][0:(c-1)];
	reg [15:0] y [0:(c-1)][0:h];
	reg t [0:(N_train-1)][0:(c-1)];
	wire done_y [0:(c-1)];
    reg done_bs0;
	reg done_bs0_old;
	reg done_bt0;
	reg done_bt0_old;
	reg done_bt1;
	reg done_bt1_old;
	reg done_bs1;
	reg done_bs1_old;
	reg done_gw;
	reg done_gw_old;
	reg done_gv;
	reg done_gv_old;
	reg done_uw;
	reg done_uv;
	wire done_u = done_uw & done_uv;
	reg done_u_old;
	reg start;
	reg start_bs0;
	reg start_bt0;
	reg start_bt1;
	reg start_bs1;
	reg start_gw;
	reg start_gv;
	reg start_uw;
	reg start_uv;
    reg [15:0] dw [0:(h-1)][0:(c-1)];
	reg [15:0] dv [0:(c-1)][0:(h-1)];
	wire [15:0] gw_out [0:(h-1)][0:(c-1)];
	wire [15:0] gv_out [0:(c-1)][0:(h-1)];
	wire [15:0] output_bt0 [0:(h-1)];
	wire [15:0] output_bs1 [0:(c-1)];
	wire done_dw [0:(h-1)][0:(c-1)];
	wire done_dv [0:(c-1)][0:(h-1)];
	wire done_neww [0:(h-1)][0:(c-1)];
	wire done_newv [0:(c-1)][0:(h-1)];
	reg [8:0] i;
	reg [9:0] addxt;
	reg [4:0] addin;
	reg [4:0] addout;
	reg [1:0] m;
	reg [1:0] n;
	reg [2:0] p;
	reg [2:0] q;
	reg [1:0] tar;
	reg [2:0] j;
	reg [2:0] k;
	reg [3:0] e;
	wire [3:0] rand4 [0:1];
	reg delay;
    always @ (*) begin
	    done_bs0 = 1'b1;
		done_bt0 = 1'b1;
		done_gv = 1'b1;
		done_uv = 1'b1;
		for (j = 3'h0; j < h; j = j + 1'b1) begin
		    for (k = 3'h0; k < c; k = k + 1'b1) begin
			    done_bs0 = done_bs0 & done_xv[k][j];
				done_gv = done_gv & done_dv[k][j];
				done_uv = done_uv & done_newv[k][j];
			end
			done_bt0 = done_bt0 & done_z[j];
		end
		done_bt1 = 1'b1;
		done_bs1 = 1'b1;
		done_gw = 1'b1;
		done_uw = 1'b1;
		for (j = 3'h0; j < c; j = j + 1'b1) begin
			for (k = 3'h0; k < h; k = k + 1'b1) begin
				done_bt1 = done_bt1 & done_zw[k][j];
				done_gw = done_gw & done_dw[k][j];
				done_uw = done_uw & done_neww[k][j];
			end
			done_bs1 = done_bs1 & done_y[j];
		end
	end
	LFSR4 L40 (clk, rst, 4'h1, rand4[0]);
	LFSR4 L41 (clk, rst, 4'h2, rand4[1]);
	always @ (posedge clk) begin
	   if (rst) begin
	       i <= 9'h000;
	       addxt <= 10'h000;
	       addin <= 5'h00;
           addout <= 5'h00;
	       m <= 2'h0;
		   p <= 3'h0;
		   e <= 4'h0;
		   start <= 1'b1;
           start_bs0 <= 1'b0;
		   start_bt0 <= 1'b0;
		   start_bt1 <= 1'b0;
		   start_bs1 <= 1'b0;
		   start_gv <= 1'b0;
		   start_gw <= 1'b0;
		   start_uv <= 1'b0;
		   start_uw <= 1'b0;
		   done <= 1'b0;
		   delay <= 1'b1;
		   for (j = 3'h0; j < c; j = j + 1'b1) begin
               for (k = 3'h0; k < h; k = k + 1'b1) begin
                   dv[j][k] <= zero;
               end
           end
           for (j = 3'h0; j < h; j = j + 1'b1) begin
                for (k = 3'h0; k < c; k = k + 1'b1) begin
                    dw[j][k] <= zero;
                end
           end   
	   end
	   else if (delay) begin
	       delay <= 1'b0;
	   end
       else if (addxt < c * N_train) begin
           addxt <= addxt + 1'b1;
           x[addxt/c][addxt%c] <= inx;
           t[addxt/c][addxt%c] <= int;
       end
       else if (addin < c * h) begin
           addin <= addin + 1'b1;
           v[addin/h][addin%h] <= {2'h0, (rand4[0] | rand4[1]) - 1'b1, rand4[0], rand4[1], rand4[0][0], rand4[1][0]};
           w[addin/c][addin%c] <= {2'h0, (rand4[0] | rand4[1]) - 1'b1, rand4[0], rand4[1], rand4[0][0], rand4[1][0]};
       end
	   else if (e < epoch) begin
	       if (i < N_train) begin
	           if (start) begin
                   start <= 1'b0;
                   start_bs0 <= 1'b1;
                   n <= 2'h0;
                   q <= 3'h0;
                   tar <= 2'h0;
                   for (j = 3'h0; j < h; j = j + 1'b1) begin
                        for (k = 3'h0; k < c + 1'b1; k = k + 1'b1) begin
                            z[j][k] <= one;
                        end
                   end  
                   for (j = 3'h0; j < c; j = j + 1'b1) begin
                       for (k = 3'h0; k < h + 1'b1; k = k + 1'b1) begin
                           y[j][k] <= zero;
                       end
                   end
               end
               else begin
                   done_bs0_old <= done_bs0;
                   if (done_bs0_old == 1'b0 && done_bs0 == 1'b1) begin
                       start_bs0 <= 1'b0;
                       start_bt0 <= 1'b1;
                   end
                   done_bt0_old <= done_bt0;
                   if (done_bt0_old == 1'b0 && done_bt0 == 1'b1) begin
                       if (m != n) begin
                           for (j = 3'h0; j < h; j = j + 1'b1) begin
                               z[j][n] <= output_bt0[j];
                           end
                       end
                       if (m < c - 1'b1) begin
                           m <= m + 1'b1;
                       end
                       else begin
                           m <= 2'h0;
                           if (n < c) begin
                              n <= n + 1'b1;
                           end
                           else begin
                               n <= 2'h0;
                               start_bt0 <= 1'b0;
                               start_bt1 <= 1'b1;
                           end
                       end
                   end
                   done_bt1_old <= done_bt1;
                   if (done_bt1_old == 1'b0 && done_bt1 == 1'b1) begin
                       start_bt1 <= 1'b0;
                       start_bs1 <= 1'b1;
                   end
                   done_bs1_old <= done_bs1;
                   if (done_bs1_old == 1'b0 && done_bs1 == 1'b1) begin
                       if (p != q) begin
                           for (j = 3'h0; j < c; j = j + 1'b1) begin
                               y[j][q] <= output_bs1[j];
                           end
                       end
                       if (p < h - 1'b1) begin
                           p <= p + 1'b1;
                       end
                       else begin
                           p <= 3'h0;
                           if (q < h) begin
                              q <= q + 1'b1;
                           end
                           else begin
                               q <= 3'h0;
                               start_bs1 <= 1'b0;
                               start_gv <= 1'b1;
                           end
                       end
                   end
                   done_gv_old <= done_gv;
                   if (done_gv_old == 1'b0 && done_gv == 1'b1) begin
                       for (j = 3'h0; j < c; j = j + 1'b1) begin
                            for (k = 3'h0; k < h; k = k + 1'b1) begin
                                 dv[j][k] <= gv_out[j][k];
                            end
                       end
                       if (tar < c - 1'b1) begin
                           tar <= tar + 1'b1;
                       end
                       else begin
                           start_gv <= 1'b0;
                           start_gw <= 1'b1;
                       end
                   end
                   done_gw_old <= done_gw;
                   if (done_gw_old == 1'b0 && done_gw == 1'b1) begin
                       start_gw <= 1'b0;
                       i <= i + 1'b1;
                       start <= 1'b1;
                       for (j = 3'h0; j < h; j = j + 1'b1) begin
                            for (k = 3'h0; k < c; k = k + 1'b1) begin
                                 dw[j][k] <= gw_out[j][k];
                            end
                       end
                   end
               end
	       end
	       else begin
	           start_uw <= 1'b1;
               start_uv <= 1'b1;
               done_u_old <= done_u;
               if (done_u_old == 1'b0 && done_u == 1'b1) begin
                   i <= 9'h000;
                   start_uw <= 1'b0;
                   start_uv <= 1'b0;
                   e <= e + 1'b1;
                   for (j = 3'h0; j < c; j = j + 1'b1) begin
                       for (k = 3'h0; k < h; k = k + 1'b1) begin
                           v[j][k] <= newv[j][k];
                           dv[j][k] <= zero;
                       end
                   end
                   for (j = 3'h0; j < h; j = j + 1'b1) begin
                       for (k = 3'h0; k < c; k = k + 1'b1) begin
                           w[j][k] <= neww[j][k];
                           dw[j][k] <= zero;
                       end
                   end
               end
           end
	   end
	   else if (addout < c * h) begin
	       done <= 1'b1;
           addout <= addout + 1'b1;
           outv <= v[addout/h][addout%h];
           outw <= w[addout/c][addout%c];
       end
	end
	genvar jj, kk;
	generate
	    for (jj = 3'h0; jj < h; jj = jj + 1'b1) begin
		    for (kk = 3'h0; kk < c; kk = kk + 1'b1) begin
			    FP_Snorm FS0 (clk, start_bs0, {2'h0, {4{x[i][kk]}}, 10'h000}, v[kk][jj], xv[kk][jj], done_xv[kk][jj]);
			    FP_Gradient_W FGW (clk, start_gw, dw[jj][kk], y[kk][h], {2'h0, {4{t[i][kk]}}, 10'h000}, z[jj][c], y[kk][jj], gw_out[jj][kk], done_dw[jj][kk]);
			    FP_Update FUW (clk, start_uw, dw[jj][kk], w[jj][kk], neww[jj][kk], done_neww[jj][kk]);
            end
		    FP_Tnorm BT0 (clk, start_bt0 & ~done_bt0, z[jj][n], xv[m][jj], output_bt0[jj], done_z[jj]);
	    end
        for (jj = 3'h0; jj < c; jj = jj + 1'b1) begin
            for (kk = 3'h0; kk < h; kk = kk + 1'b1) begin
                FP_Tnorm FT1 (clk, start_bt1, z[kk][c], w[kk][jj], zw[kk][jj], done_zw[kk][jj]);
                FP_Gradient_V FGV (clk, start_gv & ~done_gv, dv[jj][kk], y[tar][h], {2'h0, {4{t[i][tar]}}, 10'h000}, w[kk][tar], y[tar][kk], z[kk][jj], {2'h0, {4{x[i][jj]}}, 10'h000}, gv_out[jj][kk], done_dv[jj][kk]);
                FP_Update FUV (clk, start_uv, dv[jj][kk], v[jj][kk], newv[jj][kk], done_newv[jj][kk]);
            end
            FP_Snorm FS1 (clk, start_bs1 & ~done_bs1, y[jj][q], zw[p][jj], output_bs1[jj], done_y[jj]);
        end
    endgenerate
endmodule

