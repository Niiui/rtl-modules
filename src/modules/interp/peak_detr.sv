module peak_detr #(
  parameter DATA_WIDTH  = 16
)(
  output logic signed [DATA_WIDTH-1:0] peak, max_peak,
  output logic valid,
  input  logic signed [DATA_WIDTH-1:0] data, threshold,
  input  logic clk, rst_n, en);

  logic signed [DATA_WIDTH-1:0] prev, curr, next;

  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n) begin
      {peak, max_peak, valid} <= '0;
      {prev, curr, next} <= '0;
    end
    else if (en) begin
    
      if (curr > prev && curr >= next && curr > threshold) begin    //curr > next
        peak <= curr;
        valid <= '1;
      end else
        valid <= '0;
      if (peak > max_peak)
        max_peak <= peak;
      {prev, curr, next} <= {curr, next, data};
    end

endmodule : peak_detr
