`timescale 1ns / 1ps
module uart_rx_tb();

logic clk,rst_n,en;
logic [7:0] data;
logic valid;
logic rxd;

uart_rx inst1(.*);

initial clk = 0;
always #(20/2) clk = ~clk;

initial begin
    rst_n = 1'b1;
	en = 1'b0;
    #20 rst_n = 1'b0;
	#180 rst_n = 1'b1;
	#200
	@(posedge clk) rxd = 1'b1;

	@(posedge clk) en = 1'b1;
	#8680 rxd = 1'b0;
	# 5 rxd = 1'b1;
	# 5 rxd = 1'b0;
	# 5 rxd = 1'b1;
	#8680 rxd = 1'b1;
	#8680 rxd = 1'b0;
	#8680 rxd = 1'b1;
	#8680 rxd = 1'b0;
	#8680 rxd = 1'b1;
	#8680 rxd = 1'b1;
	#8680 rxd = 1'b0;
	#8680 rxd = 1'b1;
	#8680 rxd = 1'b1;
	#40000
	$finish();
end



endmodule
