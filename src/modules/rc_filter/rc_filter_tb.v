`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2023/11/02 15:06:31
// Design Name: 
// Module Name: tb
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


module rc_filter_tb();

reg clk, rst;
reg [15:0] din;
wire [15:0] dc;
wire [15:0] dout;

rc_filter inst1
(
	.clk(clk),
	.rst(rst),
	.din(din),
	.dc(dc),
	.dout(dout)
);

parameter CYCLE_100MHz = 10;
parameter INDEX = 15;

initial clk = 0;
always #(CYCLE_100MHz/2) clk = ~clk;

reg [15:0] data_mem[1:26000];

//reg[4:0] n;
initial begin
	
//	$display("data success");
//	for (n = 0; n <= 100; n = n + 1)
//		$display("%h", data_mem[n]);
end		

integer k1;
initial begin
	rst = 1'b0;
	din = 'b0;
	$readmemh("hex_short.txt", data_mem);
	$display("success!");
	
	for(k1=1;k1<26000;k1=k1+1) begin
		@(negedge clk);
		din = data_mem[k1];
	end

end

endmodule
