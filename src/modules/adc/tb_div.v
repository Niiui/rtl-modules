`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2023/11/07 16:23:23
// Design Name: 
// Module Name: tb_div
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


module tb_div();

reg clk_ref,sys_rst_n;
wire 	divide_clk;
wire    divide_clken;
precise_divider   
#(  
    //DEVIDE_CNT = 42.94967296 * fo  
 
//  .DEVIDE_CNT (32'd175921860) //256000bps * 16      
//  .DEVIDE_CNT (32'd87960930)  //128000bps * 16  
//  .DEVIDE_CNT (32'd79164837)  //115200bps * 16  
//  .DEVIDE_CNT (32'd6597070)   //9600bps * 16
//  .DEVIDE_CNT (32'd2863311531)	//66.6MHz
//  .DEVIDE_CNT (32'd2147483648)	//50MHz
    .DEVIDE_CNT (32'd858993459)
)
u_precise_divider  
(  
    //global  
    .clk                (clk_ref),      //100MHz clock  
    .rst_n              (sys_rst_n),    //global reset  
 
    //user interface  
    .divide_clk         (divide_clk),  
    .divide_clken       (divide_clken)  
);

parameter CYCLE_100MHz = 10;

initial clk_ref = 0;
always #(CYCLE_100MHz/2) clk_ref = ~clk_ref;

initial begin
	sys_rst_n = 1'b0;
	# 20 sys_rst_n = 1'b1;
end


endmodule
