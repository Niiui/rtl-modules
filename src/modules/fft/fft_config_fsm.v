module fft_config_fsm(clk, rst_n, ready, valid, data);

  parameter  N = 16;

  input          clk, rst_n;
  output [N-1:0] data;
  output         valid;
  input          ready;

  reg [N-1:0] data_r;
  reg         valid_r;

  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      data_r <= 0;
      valid_r <= 0;
    end
    else begin
      if (ready) begin
        data_r <= 16'b00000_10_10_10_10_10_1;
        valid_r <= 1;
      end
      else begin
        data_r <= 16'b0;
        valid_r <= 1;
      end
    end

  assign data  = data_r;
  assign valid = valid_r;

endmodule
