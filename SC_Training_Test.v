`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/26/2025 03:22:58 PM
// Design Name: 
// Module Name: SC_Training_Test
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


module SC_Training_Test();
    localparam [4:0] lsc = 5'h10;
    localparam [1:0] c = 2'h3; //
    localparam [1:0] h = c;
    localparam [8:0] N_train = 9'h070; //
    reg clk;
    reg rst;
    reg inx;
    reg int;
    wire done;
    wire [(lsc-1):0] outv;
    wire [(lsc-1):0] outw;
    SC_Training ST (clk, rst, inx, int, done, outv, outw);
    reg x [0:(N_train-1)][0:(c-1)];
    reg t [0:(N_train-1)][0:(c-1)];
    reg [(lsc-1):0] v [0:(c-1)][0:(h-1)];
    reg [(lsc-1):0] w [0:(h-1)][0:(c-1)];
    integer vf, wf, yf;
	reg [9:0] addxt;
	reg [4:0] addvw;
	reg [8:0] i;
	reg start;
    reg [2:0] j;
    reg [1:0] m;
    reg [2:0] p;
    reg [(lsc-1):0] z [0:(h-1)];
    reg [(lsc-1):0] y [0:(c-1)];
    reg [4:0] y_bin [0:(c-1)];
    reg [4:0] leny;
    reg [1:0] count;
    reg [1:0] o;
    initial begin
        $readmemb("xt.txt", x);
        $readmemb("t.txt", t);
        vf = $fopen("vsc.txt");
        wf = $fopen("wsc.txt");
        yf = $fopen("ytsc.txt");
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
                   if (y_bin[count] < y_bin[o]) begin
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

