module zero_crossing_detection (clk, rst_n, en, load,
                                rdata_in, sdata_in,
                                rdata_out0, rdata_out1,
                                sdata_out0, sdata_out1
                                );
  parameter N = 16;  // Data width

  input                 clk, rst_n, en;
  input                 load;
  input  signed [N-1:0] rdata_in, sdata_in;
  output signed [N-1:0] rdata_out0, sdata_out0;
  output signed [N-1:0] rdata_out1, sdata_out1;
  
  reg load_d;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) load_d <= 0;
    else        load_d <= load;

  wire load_pos;
  assign load_pos = load & ~load_d;

  reg signed [N-1:0] rdata_reg [1:0];
  reg signed [N-1:0] sdata_reg [1:0];

  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      rdata_reg[0] <= '0;
      rdata_reg[1] <= '0;
    end
    else if (load_pos) begin
      rdata_reg[0] <= rdata_in;
      rdata_reg[1] <= rdata_reg[0];
    end

  reg signed [DW-1:0] SI_d [1:0];
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      sdata_reg[0] <= '0;
      sdata_reg[1] <= '0;
    end
    else if (load_pos) begin
      sdata_reg[0] <= sdata_in;
      sdata_reg[1] <= sdata_reg[0];
    end

  wire zero_flag;
  assign zero_flag = (rdata_reg[1][N-1] ^ rdata_reg[0][N-1]);

  assign rdata_out0 = zero_flag ? rdata_reg[1] : 0;
  assign rdata_out1 = zero_flag ? rdata_reg[0] : 0;
  assign sdata_out0 = zero_flag ? sdata_reg[1] : 0;
  assign sdata_out1 = zero_flag ? sdata_reg[0] : 0;

endmodule
