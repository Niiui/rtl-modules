module zero_point(DO, DI0, DI1, clk, rst_n, clk_en);
  parameter DW = 16;
  parameter P  = 5;
  output reg signed [P-1:0] DO;
  input wire signed [DW-1:0] DI0, DI1;
  input wire clk, rst_n, clk_en;

  reg signed [DW-1:0] numerator, denominator, result;

  assign in1 = 

  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      numerator <= 'b0;
      denominator <= 'b0;
      result <= 'b0;
    end
    else if (clk_en) begin
      numerator <= DI0[DW-1] ? DI1 : DI0;
      denominator <= DI0[DW-1] ? DI
    end

endmodule
