`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/09/19 10:58:06
// Design Name: 
// Module Name: lininterp_tb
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


module lininterp_tb();

logic clk,rst_n,en;
logic signed [15:0] data_i, data_o, data_o2;

 filter_da_16 u_filter_da_16
    (
    .clk(clk),
    .clk_enable(en),
    .reset(rst_n),
    .filter_in(data_i),
    .filter_out(data_o)
    );

interp_filter interp_filter(
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .data_i(data_o),
    .data_o(data_o2)
);

/*interp2_filter interp2_filter(
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .data_i(data_i),
    .data_o(data_o2)
);
*/
initial clk = 0;
always #(10) clk = ~clk;

logic signed [15:0] data_mem[1:26000];
integer k;

initial begin
    $readmemb("rData_bin.txt", data_mem);
	rst_n = 1'b0;
    en = 1'b0;
	#10 rst_n = 1'b1;
    for(k=1;k<26000;k=k+1) begin
	   repeat(16) @(posedge clk) begin
		  data_i  = data_mem[k];
		  en = 1'b1;
		end
		//#200;//@(posedge clk);
	end
    $finish();
end

endmodule
