module zero_crossing2(clk, rst_n, en,
                      y_in0, y_in1, y_in2, y_in3,
                      y_out0, y_out1
                      );
  parameter N = 16;  // Data width
  
  input         clk, rst_n, en;
  input  signed [N-1:0] y_in0, y_in1, y_in2, y_in3;
  output signed [N-1:0] y_out0, y_out1;

  wire signed [2*N-1:0] p1, p2;

  DW_mult_pipe #(.a_width(N), .b_width(N),.num_stages(2))
    u_mul0 ( 
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .tc(1),
    .a(y_in0),
    .b(y_in3),
    .product(p1)
    );

  DW_mult_pipe #(.a_width(N), .b_width(N),.num_stages(2))
    u_mul1 ( 
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .tc(1),
    .a(y_in1),
    .b(y_in2),
    .product(p2)
    );

  DW_div_pipe #(.a_width(2*N),.b_width(N),.tc_mode(1),.num_stages(2))
    u_div0 (
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .a(p1 - p2),
      .b(y_in0 - y_in1),
      .quotient(y_out0),
      .remainder(y_out1),
      .divide_by_0( )
      );

endmodule
