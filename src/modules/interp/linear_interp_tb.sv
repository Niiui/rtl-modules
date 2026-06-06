`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/03 15:26:03
// Design Name: 
// Module Name: interp1_tb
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

parameter DATA_WIDTH = 4;
parameter PRECISION  = 2;

module linear_interp_tb();

logic clk,rst_n,en;
logic [PRECISION-1:0] x;
logic signed [DATA_WIDTH-1:0] y0,y1;
logic signed [DATA_WIDTH+PRECISION-1:0] y;

linear_interpolation#(
    .DATA_WIDTH(DATA_WIDTH),
    .PRECISION(PRECISION)
    )
    linear_interpolation(
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .x(x),
    .y(y),
    .y0(y0),
    .y1(y1)
);

initial clk = 0;
always #(10) clk = ~clk;

logic [31:0] random_number;
integer i;

initial begin
	rst_n = 1'b0;
	en = 'b0;
	x = 2'd0;
	#10 rst_n = 1'b1;
	for(i=0;i<10;i++) begin
	   en = 1;
        repeat(2) @(posedge clk);
        begin
           random_number = $urandom;
           x = {random_number[20],random_number[10]};
           y0 = random_number[31:16];
           y1 = random_number[15:0];
        end
	end
end

endmodule
