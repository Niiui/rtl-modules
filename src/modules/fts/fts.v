// Top-level FTS pipeline that wires filtering and signal reconstruction.
module fts(clk, rst_n);

  filter_top #(.N(16))
    u_filter (
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .sdata_in(sdata_in),
      .rdata_in(rdata_in),
      .sdata_out(sdata_out),
      .rdata_out(rdata_out),
      .valid(valid)
    );

  signal_reconstruction #(.N(16), .PERIOD_CNT(600), .INTERP_NUM(9))
    u_sr (
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .load(valid),
      .rdata_in(rdata_out),
      .sdata_in(sdata_out),
      .sdata_dump(sdata_dump), 
      .sdata_valid(sdata_valid),
      .sdata_out(sdata_out_sr)
    );


endmodule
