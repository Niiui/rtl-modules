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


module interp1_tb();

logic signed [15:0] y1,y2,z1,z2,z,x,y;
logic signed clk,rst_n,en;

interp1 interp1(
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .y1(y1),
    .y2(y2),
    .z1(z1),
    .z2(z2),
    .z(z));

linear_interpolation linear_interpolation(
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .x(x),
    .y(y),
    .y0(y1),
    .y1(y2)
);

initial clk = 0;
always #(10) clk = ~clk;

logic [31:0] random_number1, random_number2;
integer i;

initial begin
	rst_n = 1'b0;
	en = 'b0;
	x = 4'd5;
	#10 rst_n = 1'b1;
	@(posedge clk) begin
	   en = 1;
	   random_number1 = $urandom;
	   random_number2 = $urandom;
	   y1 = random_number1[31:16];
	   y2 = random_number1[15:0];
       z1 = random_number2[31:16];
	   z2 = random_number2[15:0];
	   
	end
end

endmodule
