`timescale 1ns / 1ps
module uart_tb();

logic clk,rst_n,en;
logic [7:0] data;
logic busy;
logic txd;

uart_tx inst1(.*);

initial clk = 0;
always #(20/2) clk = ~clk;

initial begin
    rst_n = 1'b1;
	en = 1'b0;
    #20 rst_n = 1'b0;
	#180 rst_n = 1'b1;
	#200
	@(posedge clk) data = 8'hAE;
	@(posedge clk) en = 1'b1;
	#40
	@(posedge clk) en = 1'b0;
	#100000
	@(posedge clk) en = 1'b1;
	@(posedge clk) en = 1'b0;
	#100000
	$finish();
end

endmodule