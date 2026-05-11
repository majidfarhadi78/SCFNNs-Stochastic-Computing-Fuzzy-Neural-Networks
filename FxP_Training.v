`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/23/2025 08:29:49 PM
// Design Name: 
// Module Name: FxP_Training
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


module FxP_Training #(localparam [4:0] lfxp = 5'h10) (input clk, input rst, input inx, input int, output reg done, output reg signed [(lfxp-1):0] outv, output reg signed [(lfxp-1):0] outw);
    localparam [1:0] c = 2'h3; //
    localparam [2:0] h = 2'h2 * c;
    localparam [8:0] N_train = 9'h070; //
    localparam [3:0] epoch = 4'h8;
    localparam signed [(lfxp-1):0] one = 16'h0100;
    localparam signed [(lfxp-1):0] zero = 16'h0000;
    localparam signed [(lfxp-1):0] alpha = 16'h0004;
    reg signed [(lfxp-1):0] v [0:(c-1)][0:(h-1)];
    reg signed [(lfxp-1):0] w [0:(h-1)][0:(c-1)];
    reg signed [(lfxp-1):0] dv [0:(c-1)][0:(h-1)];
    reg signed [(lfxp-1):0] dw [0:(h-1)][0:(c-1)];
    reg x [0:(N_train-1)][0:(c-1)];
    reg signed [(lfxp-1):0] z [0:(h-1)][0:c];
    reg signed [(lfxp-1):0] y [0:(c-1)][0:h];
    reg t [0:(N_train-1)][0:(c-1)];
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
    reg [3:0] e;
    reg start;
    reg delay;
    wire [3:0] random;
    LFSR4 L (clk, rst, 4'h1, random);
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
    function automatic signed [(lfxp-1):0] clip;
        input signed [(lfxp-1):0] cin;
        begin
            if (cin < zero) begin
                clip = zero;
            end
            else if (cin > one) begin
                clip = one;
            end
            else begin
                clip = cin;
            end
        end
    endfunction
    always @ (posedge clk) begin
        if (rst) begin
            i <= 9'h000;
            addxt <= 10'h000;
            addin <= 5'h00;
            addout <= 5'h00;
            m <= 2'h0;
		    p <= 3'h0;
		    e <= 4'h0;
            done <= 1'b0;
            start <= 1'b1;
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
            v[addin/h][addin%h] <= {8'h00, {2{random}}};
            w[addin/c][addin%c] <= {8'h00, {2{random}}};
        end
        else if (e < epoch) begin
            if (i < N_train) begin
                if (start) begin
                    start <= 1'b0;
                    tar <= 2'h0;
                    n <= 3'h0;
                    q <= 3'h0;
                    for (j = 3'h0; j < h; j = j + 1'b1) begin
                        for (k = 3'h0; k < (c+1'b1); k = k + 1'b1) begin
                            z[j][k] <= one;
                        end
                    end
                    for (j = 3'h0; j < c; j = j + 1'b1) begin
                        for (k = 3'h0; k < (h+1'b1); k = k + 1'b1) begin
                            y[j][k] <= zero;
                        end
                    end
                end
                else if (n < (c+1'b1)) begin
                    for (j = 3'h0; j < h; j = j + 1'b1) begin
                        if (n != m) begin
                            z[j][n] <= tnorm(z[j][n], snorm({7'h00, x[i][m], 8'h00}, v[m][j]));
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
                            y[j][q] <= snorm(y[j][q], tnorm(z[p][c], w[p][j]));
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
                    tar <= tar + 1'b1;
                    for (j = 3'h0; j < c; j = j + 1'b1) begin
                        for (k = 3'h0; k < h; k = k + 1'b1) begin
                            dv[j][k] <= add(dv[j][k], mul(mul(mul(w[k][tar], z[k][j]), sub(y[tar][h], {7'h00, t[i][tar], 8'h00})), mul(sub(one, y[tar][k]), sub(one, {7'h00, x[i][j], 8'h00}))));
                        end
                    end
                end
                else if (tar == c) begin
                    i <= i + 1'b1;
                    start <= 1'b1;
                    for (j = 3'h0; j < h; j = j + 1'b1) begin
                       for (k = 3'h0; k < c; k = k + 1'b1) begin
                           dw[j][k] <= add(dw[j][k], mul(mul(sub(y[k][h], {7'h00, t[i][k], 8'h00}), z[j][c]), sub(one, y[k][j])));
                       end
                    end
                end
            end
            else begin
                e <= e + 1'b1;
                i <= 9'h000;
                for (j = 3'h0; j < c; j = j + 1'b1) begin
                    for (k = 3'h0; k < h; k = k + 1'b1) begin
                        v[j][k] <= clip(sub(v[j][k], mul(alpha, dv[j][k])));
                        dv[j][k] <= zero;
                    end
                end
                for (j = 3'h0; j < h; j = j + 1'b1) begin
                   for (k = 3'h0; k < c; k = k + 1'b1) begin
                       w[j][k] <= clip(sub(w[j][k], mul(alpha, dw[j][k])));
                       dw[j][k] <= zero;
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

