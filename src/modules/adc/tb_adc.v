`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2023/11/08 22:17:46
// Design Name: 
// Module Name: tb_adc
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


module tb_adc();

reg clk,rst_n;
wire divide_clk,divide_clken;

precise_divider   
#(  
    //DEVIDE_CNT = 42.94967296 * fo  
    .DEVIDE_CNT (32'd2863311531)	//66.6MHz
    //.DEVIDE_CNT (32'd858993459)	//20MHz
)
u_precise_divider  
(  
    //global  
    .clk                (clk),      //100MHz clock  
    .rst_n              (rst_n),    //global reset  

    //user interface  
    .divide_clk         (divide_clk),  
    .divide_clken       (divide_clken)  
);

reg [1:0]ena;
wire din1,din2;
wire conv1,conv2;
wire sclk1,sclk2;
reg dout1,dout2;
wire [31:0] data;
wire [1:0] flag;

adc_if inst2
(
	.sys_clk(clk),
	.sys_rst_n(rst_n),
	.ena(ena),
	.adc_clk({divide_clk,divide_clk}),
	.data(data),
	.flag(flag),
	.SPD_ADC_DIN(din1),
	.SPD_ADC_CONV(conv1),
	.SPD_ADC_SCLK(sclk1),
	.SPD_ADC_DOUT(dout1),
	.RPD_ADC_DIN(din2),
	.RPD_ADC_CONV(conv2),
	.RPD_ADC_SCLK(sclk2),
	.RPD_ADC_DOUT(dout2)
);

initial clk = 0;
always #(10/2) clk = ~clk;

integer k1=0;
initial begin
	rst_n = 1'b0;
	ena = 2'b00;
	dout1 = 1'b1;
	dout2 = 1'b1;
	#10 ena = 2'b10;
	#10 rst_n = 1'b1;
	#780 ena = 2'b11;
	
	
	for(k1=1;k1<16;k1=k1+1) begin
		@(posedge sclk1);
			dout1 = ~dout1;
	end
	for(k1=1;k1<16;k1=k1+1) begin
		@(posedge sclk2);
			dout2 = ~dout2;
	end
	$finish();
end


endmodule
