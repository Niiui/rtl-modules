`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2023/11/07 15:10:01
// Design Name: 
// Module Name: adc_spi_ctrl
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


module adc_spi_ctrl(
	//system signals
	input				clk,	//system clk 100MHz
	input				rst_n,
	//user interface
	input				sclk,	//adc sclk 15MHz  F_SCLK < F_CLK/2 
	input				ena,
	output	reg[15:0]	data,
	output				data_ok_flag,
	//adc interface
	output				adc_din,
	output	reg			adc_conv,
	output				adc_sclk,
	input				adc_dout
    );

localparam	TCONV = 48;
localparam	TACQ = 16;

//DIN = HIGH
assign	adc_din = 1'b1;

//------------------------------------------------
//SCLK rising & falling edge detect
wire cnt_clk;
reg	r_cnt_clk;
wire p_cnt_clk_flag,n_cnt_clk_flag;
reg [15:0] data_tmp;

assign	cnt_clk = ena & sclk;

always@(posedge clk or negedge rst_n) begin
	if(!rst_n)
		r_cnt_clk <= 1'b0;
	else
		r_cnt_clk <= cnt_clk;
end

assign p_cnt_clk_flag = cnt_clk & !r_cnt_clk;
assign n_cnt_clk_flag = !cnt_clk & r_cnt_clk;
//SCLK = 15MHz
assign	adc_sclk = !adc_conv & cnt_clk;

//CONV cycle count
reg	[15:0]	cnt_conv;
always@(posedge clk or negedge rst_n) begin
	if(!rst_n)
		cnt_conv <= 'b0;
	else if(ena) begin
		if(n_cnt_clk_flag)
			cnt_conv <= cnt_conv + 1'b1;
		else if(cnt_conv == TCONV + TACQ + 1)
			cnt_conv <= 'b0;
		else
			cnt_conv <= cnt_conv;
	end
	else
		cnt_conv <= cnt_conv;
end

//CONV flip
always@(posedge clk or negedge rst_n) begin
	if(!rst_n)
		adc_conv <= 1'b0;
	else if(cnt_conv <= TCONV && ena)
		adc_conv <= 1'b1;
	else
		adc_conv <= 1'b0;
end

//ADC serial data input MSB first
wire	acq_flag;
assign	acq_flag = !adc_conv & n_cnt_clk_flag;

always@(posedge clk or negedge rst_n) begin
	if(!rst_n)
		data <= 'b0;
	else if(acq_flag)
		data <= {data[14:0], adc_dout};
	else
		data <= data;
end

//acq times
reg [4:0]cnt_acq;
always@(posedge clk or negedge rst_n) begin
	if(!rst_n)
		cnt_acq <= 'b0;
	else if(acq_flag) begin
		if(cnt_acq <= TACQ - 1)
			cnt_acq <= cnt_acq + 1'b1;
		else
			cnt_acq <= 'b1;
	end
	else
		cnt_acq <= cnt_acq;
end

assign	data_ok_flag = (cnt_acq==TACQ) ? 1'b1:1'b0;

endmodule
