module pchip_diff(clk, rst_n, en, x_in0, y_in0, x_in1, y_in1,
                  h_out0, del_out0, del_out1, divide_by_zero);
  parameter N = 16;
  input                 clk, rst_n, en;
  input  signed [N-1:0] x_in0, x_in1;
  input  signed [N-1:0] y_in0, y_in1;
  output        [N-1:0] h_out0;
  output signed [N-1:0] del_out0, del_out1;
  output                divide_by_zero;

  wire [N-1:0] h_abs;
  reg [N-1:0] h;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      h <= 0;
    end
    else if (en) begin
      h <= h_abs;
    end

  DW01_absval #(.width(N))
    u_abs (
      .A(x_in1 - x_in0),
      .ABSVAL(h_abs)
      );

  assign h_out0 = h;

//DW_div #(.a_width(N),.b_width(N),.tc_mode(1),.rem_mode(1))
//  u_div (
//    .a(dy),
//    .b(dx),
//    .quotient(del_out0),
//    .remainder(del_out1),
//    .divide_by_0(divide_by_zero)
//    );

//DW_div_rem #(.a_width(N),.b_width(N),.tc_mode(1))
//  u_div2 (
//    .a(dy),
//    .b(dx),
//    .tc(1),
//    .quotient(del_out0),
//    .divide_by_0(divide_by_zero),
//    .remainder(del_out1)
//    );

  DW_div_pipe #(.a_width(N),.b_width(N),.tc_mode(1))
    u_div(
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .a(y_in1 - y_in0),
      .b(x_in1 - x_in0),
      .quotient(del_out0),
      .remainder(del_out1),
      .divide_by_0(divide_by_zero)
      );

endmodule
