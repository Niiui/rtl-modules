module piecelin(clk, rst_n, en,
                x_in,
                x_in0, x_in1,
                y_in0, y_in1,
                y_out
                );
  // Piecewise linear interpolation
  parameter N = 16;  // Data width
  
  input         clk, rst_n, en;
  input  signed [N-1:0] x_in;
  input  signed [N-1:0] x_in0, x_in1;
  input  signed [N-1:0] y_in0, y_in1;
  output signed [N-1:0] y_out;

  wire        [  N-1:0] s;
  wire signed [2*N-1:0] del_numerator;
  wire signed [  N-1:0] y_p1, y_p11;

  DW01_absval #(.width(N))
    u_abs (
      .A(x_in - x_in0),
      .ABSVAL(s)
      );

  DW_mult_pipe #(.a_width(N),.b_width(N),.num_stages(2))
    u_mul ( 
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .tc(1),
    .a(s),
    .b(y_in1 - y_in0),
    .product(del_numerator)
    );

  DW_div_pipe #(.a_width(2*N),.b_width(N),.tc_mode(1),.num_stages(2))
    u_div (
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .a(del_numerator),
      .b(x_in1 - x_in0),
      .quotient(y_p1),
      .remainder(y_p11),
      .divide_by_0( )
      );

  assign y = y_in0 + y_p1;

endmodule
