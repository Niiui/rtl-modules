`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2023/11/06 21:57:31
// Design Name: 
// Module Name: adc_if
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


module adc_if(
	//system signals
	input	sys_clk,
	input	sys_rst_n,
	//user interface
	input	[1:0]ena,	
	input	[1:0]adc_clk,
	output	[31:0] data,	//data[31:16] = sample_DATA data[15:0] = reference_DATA
	output  [1:0] flag,		//   flag[1] = sample_FLAG   flag[0] = reference_FLAG
	//sample ADC
	output	SPD_ADC_DIN,
	output	SPD_ADC_CONV,
	output	SPD_ADC_SCLK,
	input	SPD_ADC_DOUT,
	//reference ADC
	output	RPD_ADC_DIN,
	output	RPD_ADC_CONV,
	output	RPD_ADC_SCLK,
	input	RPD_ADC_DOUT
    );

//SAMPLE ADC INST
adc_spi_ctrl adc_inst1(
	.clk(sys_clk),
	.rst_n(sys_rst_n),
	.sclk(adc_clk),
	.ena(ena),
	.data(data[31:16]),
	.data_ok_flag(flag[1]),
	.adc_din(SPD_ADC_DIN),
	.adc_conv(SPD_ADC_CONV),
	.adc_sclk(SPD_ADC_SCLK),
	.adc_dout(SPD_ADC_DOUT)
);

//REFERENCE ADC INST
adc_spi_ctrl adc_inst2(
	.clk(sys_clk),
	.rst_n(sys_rst_n),
	.sclk(adc_clk),
	.ena(ena),
	.data(data[15:0]),
	.data_ok_flag(flag[0]),
	.adc_din(RPD_ADC_DIN),
	.adc_conv(RPD_ADC_CONV),
	.adc_sclk(RPD_ADC_SCLK),
	.adc_dout(RPD_ADC_DOUT)
);


endmodule
