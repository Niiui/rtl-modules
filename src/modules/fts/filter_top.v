module filter_top(clk, rst_n, en,
                  sdata_in, rdata_in,
                  sdata_out, rdata_out,
                  valid);
  parameter N = 16;
  parameter CLK_FREQ_M = 200;   // MHz
  parameter ADC_kSPS = 250;     // MSPS
  localparam CNT_TOTAL = CLK_FREQ_M * 1000 / ADC_kSPS;
  localparam CNT_DONE  = CNT_TOTAL * 72 / 100;
  localparam CNT_WIDTH = $clog2(CNT_TOTAL);
  
  input                 clk, rst_n, en;
  input  signed [N-1:0] sdata_in, rdata_in;
  output signed [N-1:0] sdata_out, rdata_out;
  output                valid;

  wire signed [N-1:0] din0, din1;
  wire signed [N-1:0] dout0, dout1;

  assign din0 = sdata_in;
  assign din1 = rdata_in;

  filter_bg u_fir_sdata
    (
    .clk(clk),
    .clk_enable(en),
    .reset(rst_n),
    .filter_in(din0),
    .filter_out(dout0)
    );

  filter_bg u_fir_rdata
    (
    .clk(clk),
    .clk_enable(en),
    .reset(rst_n),
    .filter_in(din1),
    .filter_out(dout1)
    );

  reg [CNT_WIDTH-1:0] counter;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      counter <= 0;
    end
    else if(counter == CNT_TOTAL - 1) begin
      counter <= 0;
    end
    else begin
      counter <= counter + 1;
    end

  reg signed [N-1:0] dout0_reg, dout1_reg;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      dout0_reg <= 0;
      dout1_reg <= 0;
    end
    else if (counter > CNT_DONE) begin
      dout0_reg <= dout0;
      dout1_reg <= dout1;
    end 

  assign sdata_out = dout0_reg;
  assign rdata_out = dout1_reg;

  assign valid = counter > CNT_DONE;

endmodule
