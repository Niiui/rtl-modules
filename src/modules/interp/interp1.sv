`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/03 15:21:00
// Design Name: 
// Module Name: interp1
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

// Basic linear interpolation helper.
//      z = z1 - (z2 - z1)/(y2 - y1) * y1


module interp1(
  input logic clk, rst_n, en,
  input logic signed [15:0] y1,y2,
  input logic signed [15:0] z1,z2,
  output logic signed [15:0] z
  );

logic signed [31:0] dy,dz,dx,d;

  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) z <= '0;
    else if (en) begin
        dy <= y2 - y1;
        dz <= z2 - z1;
        dx <= dz * y1;
        d <= dx / dy;
        z <= z1 - d[15:0];
    end

endmodule
