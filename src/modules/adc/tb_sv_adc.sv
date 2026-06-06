`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2023/11/08 09:00:11
// Design Name: 
// Module Name: tb_adc_spi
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


module tb_sv_adc();

reg	clk,rst_n,ena;
wire [15:0] data;
wire valid;
wire adc_din,adc_conv,adc_sclk;
reg adc_dout;

adc_if inst1(
	.clk(clk),
	.rst_n(rst_n),
	.en(ena),
	.data(data),
	.valid(valid),
	.din(adc_din),
	.cnv(adc_conv),
	.sclk(adc_sclk),
	.dout(adc_dout)
);

parameter CYCLE_200MHz = 5;

initial clk = 1;
always #2.5 clk = ~clk;

integer k1;
initial begin
	rst_n = 1'b0;
	adc_dout = 1'b1;
	ena = 1'b0;
	#5 rst_n = 1'b1;
	#200
	@(posedge clk) ena = 1'b1;
	#7.5 ena = 1'b0;
	
	
	for(k1=1;k1<16;k1=k1+1) begin
		@(posedge adc_sclk);
		adc_dout = ~adc_dout;
	end
	
	# 200
	@(posedge clk) ena = 1'b1;
	@(posedge clk) ena = 1'b0;
	$finish();
end



endmodule
