module pchip_interpolate(clk, rst_n, en,
                         x_in,
                         x_in0, y_in0,
                         h_in, del_in,
                         d_in0, d_in1,
                         y_out);

  parameter N = 16;
  input                   clk, rst_n, en;
  input  signed [N-1  :0] x_in;
  input  signed [N-1  :0] x_in0, y_in0;
  input         [N-1  :0] h_in;
  input  signed [N-1  :0] del_in;
  input  signed [N-1  :0] d_in0, d_in1;
  output signed [4*N-1:0] y_out;

  wire        [  N-1:0] s1;
  wire        [2*N-1:0] s2;
  wire        [3*N-1:0] s3;
  wire        [2*N-1:0] h2;

  //assign s1 = x_in - x_in0;

  DW01_absval #(.width(N))
    u_abs (
      .A(x_in - x_in0),
      .ABSVAL(s1)
      );

  DW_mult_pipe #(.a_width(N), .b_width(N),.num_stages(2))
    u_mul0 ( 
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .tc(1),
    .a(s1),
    .b(s1),
    .product(s2)
    );

  DW_mult_pipe #(.a_width(N), .b_width(2*N),.num_stages(2))
    u_mul1 ( 
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .tc(1),
    .a(s1),
    .b(s2),
    .product(s3)
    );

  DW_mult_pipe #(.a_width(N), .b_width(N),.num_stages(2))
    u_mul2 ( 
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .tc(0),
    .a(h_in),
    .b(h_in),
    .product(h2)
    );

  wire signed [N-1:0] c_numerator, b_numerator;

  assign c_numerator = (del_in<<<1) + del_in - (d_in0<<<1) - d_in1;
  assign b_numerator = d_in0 - (del_in<<<1) + d_in1;

  wire signed [N-1:0] c1, c2;
  wire signed [N-1:0] b1, b2;
  DW_div_pipe #(.a_width(N),.b_width(N),.tc_mode(1),.num_stages(2))
    u_div0 (
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .a(c_numerator),
      .b(h_in),
      .quotient(c1),
      .remainder(c2),
      .divide_by_0( )
      );

  DW_div_pipe #(.a_width(N),.b_width(2*N),.tc_mode(1),.num_stages(2))
    u_div1 (
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .a(b_numerator),
      .b(h2),
      .quotient(b1),
      .remainder(b2),
      .divide_by_0( )
      );

  wire signed [2*N-1:0] y_p1;
  DW_mult_pipe #(.a_width(N), .b_width(N),.num_stages(2))
    u_mul3 ( 
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .tc(1),
    .a(s1),
    .b(d_in0),
    .product(y_p1)
    );

  wire signed [3*N-1:0] y_p2;
  DW_mult_pipe #(.a_width(2*N), .b_width(N),.num_stages(2))
    u_mul4 ( 
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .tc(1),
    .a(s2),
    .b(c1),
    .product(y_p2)
    );

  wire signed [4*N-1:0] y_p3;
  DW_mult_pipe #(.a_width(3*N), .b_width(N),.num_stages(2))
    u_mul5 ( 
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .tc(1),
    .a(s3),
    .b(b1),
    .product(y_p3)
    );

  //
  wire signed [3*N-1:0] y_p22_numerator;
  DW_mult_pipe #(.a_width(2*N), .b_width(N),.num_stages(2))
    u_mul6 ( 
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .tc(1),
    .a(s2),
    .b(c2),
    .product(y_p22_numerator)
    );

  wire signed [4*N-1:0] y_p33_numerator;
  DW_mult_pipe #(.a_width(3*N), .b_width(N),.num_stages(2))
    u_mul7 ( 
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .tc(1),
    .a(s3),
    .b(b2),
    .product(y_p33_numerator)
    );

  wire signed [N-1:0] y_p22;
  DW_div_pipe #(.a_width(3*N),.b_width(N),.tc_mode(1),.num_stages(2))
    u_div2 (
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .a(y_p22_numerator),
      .b(h_in),
      .quotient(y_p22),
      .remainder( ),
      .divide_by_0( )
      );

  wire signed [2*N-1:0] y_p33;
  DW_div_pipe #(.a_width(4*N),.b_width(2*N),.tc_mode(1),.num_stages(2))
    u_div3 (
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .a(y_p33_numerator),
      .b(h2),
      .quotient(y_p33),
      .remainder( ),
      .divide_by_0( )
      );

  assign y_out = y_in0 + y_p1 + y_p2 + y_p3 + y_p22 + y_p33;

endmodule
