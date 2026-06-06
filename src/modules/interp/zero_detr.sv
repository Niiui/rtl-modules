module zero_detr #(
  parameter DATA_WIDTH  = 16
)(
  output logic signed [DATA_WIDTH-1:0] zero,
  output logic valid,
  input  logic signed [DATA_WIDTH-1:0] data, data_i,
  input  logic clk, rst_n, en);

  logic signed [DATA_WIDTH-1:0] prev, curr, prev2, curr2;

  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n) begin
      {prev, curr, prev2, curr2, zero, valid} <= '0;
    end
    else if (en) begin
      {prev, curr, prev2, curr2} <= {curr, data, curr2, data_i};
      if (prev[DATA_WIDTH-1] ^ curr[DATA_WIDTH-1]) begin
        valid <= '1;
        zero <= (abs(prev) > abs(curr)) ? curr2 : prev2;
      end
      else
        valid <= '0;
    end

  function [DATA_WIDTH-1:0] abs;
    input signed [DATA_WIDTH-1:0] value;
    begin
      abs = (value < 0) ? -value : value;
    end
  endfunction : abs

endmodule : zero_detr
