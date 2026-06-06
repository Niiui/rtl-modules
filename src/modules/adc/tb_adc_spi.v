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


module tb_adc_spi();

reg	clk,rst_n,sclk,ena;
wire [15:0] data;
wire data_ok_flag;
wire adc_din,adc_conv,adc_sclk;
reg adc_dout;

adc_spi_ctrl inst1(
	.clk(clk),
	.rst_n(rst_n),
	.sclk(sclk),
	.ena(ena),
	.data(data),
	.data_ok_flag(data_ok_flag),
	.adc_din(adc_din),
	.adc_conv(adc_conv),
	.adc_sclk(adc_sclk),
	.adc_dout(adc_dout)
);

parameter CYCLE_100MHz = 10;
parameter CYCLE_66MHz = 15;
parameter CYCLE_50MHz = 20;
parameter CYCLE_40MHz = 25;
parameter CYCLE_37MHz = 27;
parameter CYCLE_33MHz = 30;
parameter CYCLE_30MHz = 33;
parameter CYCLE_25MHz = 40;
parameter CYCLE_20MHz = 50;
parameter CYCLE_15MHz = 66;
parameter CYCLE_10MHz = 100;

initial clk = 1;
always #(CYCLE_100MHz/2) clk = ~clk;

initial sclk = 1;
always #(CYCLE_37MHz/2) sclk = ~sclk;

integer k1;
initial begin
	rst_n = 1'b0;
	ena = 1'b0;
	adc_dout = 1'b1;
	#10 ena = 1'b1;
	#10 rst_n = 1'b1;
	
	
	for(k1=1;k1<16;k1=k1+1) begin
		@(posedge adc_sclk);
		adc_dout = ~adc_dout;
	end
	
	# 200
	$finish();
end



endmodule
