module signal_reconstruction (clk, rst_n, en, load, dump,
                              period_cnt,
                              rdata_in, sdata_in,
                              wfull,
                              rempty,
                              sdata_out
                              );
  parameter N = 16;   // Data width
  parameter AW = 10;  // Address width

  input                  clk, rst_n, en;
  input                  load;
  input                  dump;
  input         [AW-1:0] period_cnt;
  input  signed [ N-1:0] rdata_in, sdata_in; // interference signal input
  output signed [ N-1:0] sdata_out;          // interference signal output
  output                 wfull, rempty;
  
  wire signed [N-1:0] rdata_out0, rdata_out1;
  wire signed [N-1:0] sdata_out0, sdata_out1;
  wire zero_flag;

  zero_crossing_detection #(.N(N))
    u_zcd (
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .load(load),
      .sdata_in(sdata_in),
      .rdata_in(rdata_in),
      .rdata_out0(rdata_out0),
      .rdata_out1(rdata_out1),
      .sdata_out0(sdata_out0),
      .sdata_out1(sdata_out1),
      .zero_flag(zero_flag)
    );

  wire signed [N-1:0] y_out0, y_out1;
  zero_crossing2 #(.N(N))
    u_zc2 (
      .clk(clk),
      .rst_n(rst_n),
      .en(zero_flag),
      .y_in0(rdata_out0),
      .y_in1(rdata_out1),
      .y_in2(sdata_out0),
      .y_in3(sdata_out1),
      .y_out0(y_out0),  // quotient
      .y_out1(y_out1)   // remainder
    );

  wire zero_pos;
  edge_detection #(.STAGE(3))
    u_ed (
      .clk(clk),
      .rst_n(rst_n),
      .dir(1),
      .sig(zero_flag),
      .sig_edge(zero_pos)
    );

  wire signed [N-1:0] y_out0_d;
  signal_delay #(.N(N),.STAGE(1))
    u_sd (
      .clk(clk),
      .rst_n(rst_n),
      .en(zero_pos),
      .din(y_out0),
      .dout(y_out0_d)
    );

  wire        [AW-1:0] cnt, position;
  wire signed [ N-1:0] max;
  wire                 data_valid;

  equal_phase_points #(.N(N),.AW(AW))
    u_epp (
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .load(zero_pos),
    .sdata_in(y_out0_d),
    .dump(dump),
    .sdata_out(sdata_out),
    .wfull(wfull),
    .rempty(rempty),
    .cnt(cnt),
    .max(max),
    .position(position),
    .valid(data_valid)
    );

  reg [AW-1:0] cnt_left, cnt_right;
  wire [AW-1:0] cnt_valid;
  
  assign cnt_valid = data_valid ? (cnt>>1) + (cnt>>2) + (cnt>>3) : 0;

  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      cnt_left <= 0;
      cnt_right <= 0;
    end
    else if (cnt_valid > period_cnt) begin
      cnt_left <= position - (period_cnt>>1);
      cnt_right <= position + (period_cnt>>1) + 1'b1;
    end

  wire [AW-1:0] fifo_cnt;
  wire valid_data_output;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      fifo_cnt <= 0;
      valid_data_output <= 0;
    end
    else if (data_valid & !en) begin
      fifo_cnt <= fifo_cnt + 1'b1;
      if (fifo_cnt >= cnt_left)
        valid_data_output <= 1;
      else if (fifo_cnt > cnt_right)
        valid_data_output <= 0;
    end
    else if (rempty) begin
      fifo_cnt <= 0;
    end

endmodule
