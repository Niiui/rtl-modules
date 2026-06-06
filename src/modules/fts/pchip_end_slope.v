module pchip_end_slope(clk, rst_n, en,
                       h_in0, del_in0, h_in1, del_in1,
                       d_out1, d_out2,
                       divide_by_zero);
  parameter N = 16;
  parameter direction = 0;  // 0 : beginpoint 1 : endpoint
  input                 clk, rst_n, en;
  input         [N-1:0] h_in0, h_in1;
  input  signed [N-1:0] del_in0, del_in1;
  output signed [N-1:0] d_out1, d_out2;
  output                divide_by_zero;

  wire [N-1:0] h1, h2, h3;
  // h1 = h_0 or h_1;
  // h2 = h_0 + h_1;
  // h3 = 2h_0 + h_1 or h_0 + 2h_1;
  assign h1 = direction ?      h_in1 :      h_in0;
  assign h2 = direction ? h1 + h_in0 : h1 + h_in1;
  assign h3 = direction ? h2 + h_in1 : h2 + h_in0;

  wire signed [N-1:0] del1, del3;
  assign del1 = direction ? del_in0 : del_in1;
  assign del3 = direction ? del_in1 : del_in0;

  wire signed [2*N-1:0] numerator_p1, numerator_p2;
  DW_mult_pipe #(.a_width(N), .b_width(N),.num_stages(2))
    u_mul0 ( 
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .tc(1),
    .a(h3),
    .b(del3),
    .product(numerator_p1)
    );
  
  DW_mult_pipe #(.a_width(N), .b_width(N),.num_stages(2))
    u_mul1 ( 
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .tc(1),
    .a(h1),
    .b(del1),
    .product(numerator_p2)
    );

  wire signed [N-1:0] d1, d2;
  DW_div_pipe #(.a_width(2*N),.b_width(N),.tc_mode(1),.num_stages(2))
    u_div (
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .a(numerator_p1 - numerator_p2),
      .b(h2),
      .quotient(d1),
      .remainder(d2),
      .divide_by_0(divide_by_zero)
      );

  wire [N-1:0] d1_abs, del3_abs3;
  DW01_absval #(.width(N))
    u_abs0 (
      .A(d1),
      .ABSVAL(d1_abs)
      );

  DW01_absval #(.width(N))
    u_abs1 (
      .A((del3<<<1)+del3),
      .ABSVAL(del3_abs3)
      );

  wire GT;
  DW01_cmp2 #(.width(N))
    u_cmp (
      .A(d1_abs),
      .B(del3_abs3),
      .LEQ(0),
      .TC(0),
      .LT_LE( ),
      .GE_GT(GT)
      );

  reg [N-1:0] dout;
  always @(d1, del3, del1) begin
    if (d1[N-1]^del3[N-1]) begin
      dout = 0;
    end
    else if ((del3[N-1]^del1[N-1]) && GT) begin
      dout = (del3<<<1)+del3;
    end
    else begin
      dout = d1;
    end
  end

  assign d_out1 = dout;
  assign d_out2 = d2;  

endmodule
