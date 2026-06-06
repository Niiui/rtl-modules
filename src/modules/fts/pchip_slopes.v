module pchip_slopes(clk, rst_n, en,
                    h_in0, del_in0, h_in1, del_in1,
                    d_out1, d_out2,
                    divide_by_zero);
  parameter N = 16;

  input                   clk, rst_n, en;
  input         [  N-1:0] h_in0, h_in1;
  input  signed [  N-1:0] del_in0, del_in1;
  output signed [2*N-1:0] d_out1,d_out2;
  output                  divide_by_zero;

  wire [N-1:0] w1, w2, w;
  assign w1 = (h_in1<<1) + h_in0;
  assign w2 = h_in1 + (h_in0<<1);
  assign w = w1 + w2;

  wire signed [2*N-1:0] numerator_p1;
  wire signed [3*N-1:0] numerator_p2;
  wire signed [2*N-1:0] denominator_p1, denominator_p2;

  DW_mult_pipe #(.a_width(N), .b_width(N),.num_stages(2))
    u_mul0 ( 
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .tc(1),
    .a(w),
    .b(del_in0),
    .product(numerator_p1)
    );
  
  DW_mult_pipe #(.a_width(2*N), .b_width(N),.num_stages(2))
    u_mul1 ( 
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .tc(1),
    .a(numerator_p1),
    .b(del_in1),
    .product(numerator_p2)
    );

  DW_mult_pipe #(.a_width(N), .b_width(N),.num_stages(2))
    u_mul2 ( 
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .tc(1),
    .a(w1),
    .b(del_in1),
    .product(denominator_p1)
    );

  DW_mult_pipe #(.a_width(N), .b_width(N),.num_stages(2))
    u_mul3 ( 
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .tc(1),
    .a(w2),
    .b(del_in0),
    .product(denominator_p2)
    );

  DW_div_pipe #(.a_width(3*N),.b_width(2*N),.tc_mode(1),.num_stages(2))
    u_div (
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .a(numerator_p2),
      .b(denominator_p1 + denominator_p2),
      .quotient(d_out1),
      .remainder(d_out2),
      .divide_by_0(divide_by_zero)
      );

endmodule
