`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/23/2025 08:11:33 PM
// Design Name: 
// Module Name: SC_Training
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


module SC_Training #(localparam [4:0] lsc = 5'h10) (input clk, input rst, input inx, input int, output reg done, output reg [(lsc-1):0] outv, output reg [(lsc-1):0] outw);
    localparam [1:0] c = 2'h3; //
    localparam [1:0] h = c;
    localparam [8:0] N_train = 9'h070; //
    wire [3:0] random;
    LFSR4 L (clk, rst, 4'h1, random);
    reg [(lsc-1):0] v [0:(c-1)][0:(h-1)];
    reg [(lsc-1):0] w [0:(h-1)][0:(c-1)];
    reg x [0:(N_train-1)][0:(c-1)];
    reg [(lsc-1):0] z [0:(h-1)][0:c];
    reg [(lsc-1):0] y [0:(c-1)][0:h];
    reg t [0:(N_train-1)][0:(c-1)];
    reg [3:0] lena;
    reg [2:0] j;
    reg [2:0] k;
    reg [8:0] i;
	reg [9:0] addxt;
	reg [4:0] addin;
	reg [4:0] addout;
    reg [1:0] m;
    reg [2:0] n;
    reg [2:0] p;
    reg [2:0] q;
    reg [1:0] tar;
    reg sel;
    reg [(lsc-1):0] alpha;
    reg start;
    reg delay;
    always @ (posedge clk) begin
        if (rst) begin
            lena <= 0;
            alpha <= {lsc{1'b0}};
        end
        else begin
            lena <= lena + 1'b1;
            alpha[lena] <= 2'h2 > random;
        end
    end
    always @ (posedge clk) begin
        if (rst) begin
            i <= 9'h000;
            addxt <= 10'h000;
            addin <= 5'h00;
            addout <= 5'h00;
            m <= 2'h0;
		    p <= 3'h0;
            sel <= 1'b0;
            done <= 1'b0;
            start <= 1'b1;
            delay <= 1'b1;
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
            v[addin/h][addin%h] <= {4{random}};
            w[addin/c][addin%c] <= {4{random}};
        end
        else if (i < N_train) begin
            if (start) begin
                start <= 1'b0;
                tar <= 2'h0;
                n <= 3'h0;
                q <= 3'h0;
                for (j = 3'h0; j < h; j = j + 1'b1) begin
                    for (k = 3'h0; k < (c+1'b1); k = k + 1'b1) begin
                        z[j][k] <= {lsc{1'b1}};
                    end
                end
                for (j = 3'h0; j < c; j = j + 1'b1) begin
                    for (k = 3'h0; k < (h+1'b1); k = k + 1'b1) begin
                        y[j][k] <= {lsc{1'b0}};
                    end
                end
            end
            else if (n < (c+1'b1)) begin
                for (j = 3'h0; j < h; j = j + 1'b1) begin
                    if (n != m) begin
                        z[j][n] <= z[j][n] & ({lsc{x[i][m]}} | v[m][j]);
                    end
                end
                if (m == (c-1'b1)) begin
                    m <= 2'h0;
                    n <= n + 1'b1;
                end
                else begin
                    m <= m + 1'b1;
                end
            end
            else if (q < (h+1'b1)) begin 
                for (j = 3'h0; j < c; j = j + 1'b1) begin
                    if (q != p) begin
                        y[j][q] <= y[j][q] | (z[p][c] & w[p][j]);
                    end
                end
                if (p == (h-1'b1)) begin
                    p <= 3'h0;
                    q <= q + 1'b1;
                end
                else begin
                    p <= p + 1'b1;
                end
            end
            else if (tar < c) begin
                sel <= ~sel;
                if (sel) begin
                    tar <= tar + 1'b1;
                end
                if (!sel) begin
                    for (j = 3'h0; j < c; j = j + 1'b1) begin
                        for (k = 3'h0; k < h; k = k + 1'b1) begin
                            v[j][k] <= v[j][k] & ~(alpha & (y[tar][h] & ((w[k][tar] & ~y[tar][k]) & (z[k][j] & ~{lsc{x[i][j]}}))));
                        end
                    end
                end
                else begin
                    for (j = 3'h0; j < c; j = j + 1'b1) begin
                        for (k = 3'h0; k < h; k = k + 1'b1) begin
                            v[j][k] <= v[j][k] | (alpha & ({lsc{t[i][tar]}} & ((w[k][tar] & ~y[tar][k]) & (z[k][j] & ~{lsc{x[i][j]}}))));
                        end
                    end
                end
            end
            else if (tar == c) begin
                sel <= ~sel;
                if (sel) begin
                    i <= i + 1'b1;
                    start <= 1'b1;
                end
                if (!sel) begin
                    for (j = 3'h0; j < h; j = j + 1'b1) begin
                       for (k = 3'h0; k < c; k = k + 1'b1) begin
                           w[j][k] <= w[j][k] & ~(alpha & (y[k][h] & (z[j][c] & ~y[k][j])));
                       end
                    end
                end
                else begin
                    for (j = 3'h0; j < h; j = j + 1'b1) begin
                       for (k = 3'h0; k < c; k = k + 1'b1) begin
                           w[j][k] <= w[j][k] | (alpha & ({lsc{t[i][k]}} & (z[j][c] & ~y[k][j])));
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
endmodule

