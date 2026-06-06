`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2023/11/07 16:22:52
// Design Name: 
// Module Name: precise_divider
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


module  precise_divider  
#(  
    //DEVIDE_CNT = 42.94967296 * fo  
//  parameter       DEVIDE_CNT = 32'd175921860  //256000bps * 16  
//  parameter       DEVIDE_CNT = 32'd87960930   //128000bps * 16  
//  parameter       DEVIDE_CNT = 32'd79164837   //115200bps * 16  
//    parameter       DEVIDE_CNT = 32'd6597070    //9600bps * 16
//    parameter		DEVIDE_CNT = 32'd2863311531	//66.6MHz
    parameter		DEVIDE_CNT = 32'd2147483648	//50MHz
)  
(  
    //global clock  
    input           clk,
    input           rst_n,
 
    //user interface  
    output          divide_clk,
    output          divide_clken
);  
 
//------------------------------------------------------  
//RTL1: Precise fractional frequency for uart bps clock   
reg [31:0]  cnt;  
always@(posedge clk or negedge rst_n)  
begin  
 if(!rst_n)  
        cnt <= 0;  
 else 
        cnt <= cnt + DEVIDE_CNT;       
end  
 
//------------------------------------------------------  
//RTL2: Equal division of the Frequency division clock  
reg cnt_equal;  
always@(posedge clk or negedge rst_n)  
begin  
 if(!rst_n)  
        cnt_equal <= 0;  
 else if(cnt < 32'h7FFF_FFFF)  
        cnt_equal <= 0;  
 else 
        cnt_equal <= 1;  
end  
 
//------------------------------------------------------  
//RTL3: Generate enable clock for clock  
reg cnt_equal_r;  
always@(posedge clk or negedge rst_n)  
begin  
 if(!rst_n)  
        cnt_equal_r <= 0;  
 else 
        cnt_equal_r <= cnt_equal;  
end  
assign  divide_clken = (~cnt_equal_r & cnt_equal) ? 1'b1 : 1'b0;   
assign  divide_clk = cnt_equal_r;  
 
 
endmodule  