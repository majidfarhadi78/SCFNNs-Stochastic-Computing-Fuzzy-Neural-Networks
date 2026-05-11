`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/26/2025 03:27:08 PM
// Design Name: 
// Module Name: FxP_Training_Test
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


module FxP_Training_Test();
    localparam [4:0] lfxp = 5'h10;
    localparam [1:0] c = 2'h3; //
    localparam [2:0] h = 2'h2 * c;
    localparam [8:0] N_train = 9'h070; //
    localparam signed [(lfxp-1):0] one = 16'h0100;
    localparam signed [(lfxp-1):0] zero = 16'h0000;
    reg clk;
    reg rst;
    reg inx;
    reg int;
    wire done;
    wire signed [(lfxp-1):0] outv;
    wire signed [(lfxp-1):0] outw;
    FxP_Training FT (clk, rst, inx, int, done, outv, outw);
    reg x [0:(N_train-1)][0:(c-1)];
    reg t [0:(N_train-1)][0:(c-1)];
    reg signed [(lfxp-1):0] v [0:(c-1)][0:(h-1)];
    reg signed [(lfxp-1):0] w [0:(h-1)][0:(c-1)];
    integer vf, wf, yf;
	reg [9:0] addxt;
	reg [4:0] addvw;
	reg [8:0] i;
	reg start;
    reg [2:0] j;
    reg [1:0] m;
    reg [2:0] p;
    reg signed [(lfxp-1):0] z [0:(h-1)];
    reg signed [(lfxp-1):0] y [0:(c-1)];
    reg [1:0] count;
    reg [1:0] o;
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
    initial begin
        $readmemb("xt.txt", x);
        $readmemb("t.txt", t);
        vf = $fopen("vfxp.txt");
        wf = $fopen("wfxp.txt");
        yf = $fopen("ytfxp.txt");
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
            addxt <= 10'h000;
            addvw <= 5'h00;
            i <= 9'h000;
            start <= 1'b1;
        end
        else if (addxt < c * N_train) begin
            addxt <= addxt + 1'b1;
            inx <= x[addxt/c][addxt%c];
            int <= t[addxt/c][addxt%c];
        end
        else if (done) begin
            if (addvw < c * h) begin
                addvw <= addvw + 1'b1;
                v[addvw/h][addvw%h] <= outv;
                w[addvw/c][addvw%c] <= outw;
                $fdisplay(vf, "%b", outv);
                $fdisplay(wf, "%b", outw);
            end
            else if (i < N_train) begin
               if (start) begin
                   start <= 1'b0;
                   count <= 2'h0;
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
                   if (y[count] < y[o]) begin
                       count <= o;
                   end
               end
               else begin
                   i <= i + 1'b1;
                   start <= 1'b1;
                   $fdisplay(yf, "%d", count);
               end
           end
       end
    end
endmodule

