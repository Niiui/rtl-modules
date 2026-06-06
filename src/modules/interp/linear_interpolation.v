module linear_interpolation(DO,x_in0,x_in1,y_in0,y_in1,N,clk,rst_n,clk_en,sel);
  parameter DW = 16;  // Data width
  parameter P = 5;    // Precision

  output reg signed [DW-1:0] DO;
  input wire signed [DW-1:0] DI0, DI1;
  input wire [P-1:0] N;
  input wire clk, rst_n, clk_en;
  input wire sel; // 1 : output x point 0 : output y point

  reg signed [DW-1:0] diff; // Difference between DI0 and DI1
  reg signed [DW+P-1:0] scaled_diff;  // Scaled difference
  reg signed [DW+P-1:0] result; // Intermediate result

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      DO <= '0;
      diff <= '0;
      scaled_diff <= '0;
      result <= '0;
    end
    else if (clk_en) begin
      // Calculate the difference between DI0 and DI1
      diff <= DI1 - DI0;
      
      // Scale the difference by N / 2^P
      scaled_diff <= diff *  N;
      
      // Add DI0 to the scaled difference to get the final result
      result <= DI0 * (1<<P) + scaled_diff;
      
      // Right shift by P to get the final interpolated value
      DO <= result >>> P;
    end
  end

endmodule
