module magnitude (clk, rst_n,
                  re, im, mag);
  parameter N = 16;
  input                clk, rst_n, en;
  input signed [N-1:0] re, im;
  output       [N-1:0] mag;

  wire [N-1:0] re_abs, im_abs;
  wire GT0;

  DW01_absval #(.width(N)) u_abs0 (.A(re), .ABSVAL(re_abs));

  DW01_absval #(.width(N)) u_abs1 (.A(im), .ABSVAL(im_abs));

  DW01_cmp2 #(.width(N))
    u_cmp0 (
      .A(re_abs),
      .B(im_abs),
      .LEQ(0),
      .TC(0),
      .LT_LE( ),
      .GE_GT(GT0)
    );

  wire [N-1:0] max, min;
  assign max = GT ? re_abs : im_abs;
  assign min = GT ? im_abs : re_abs;

  reg [N-1:0] a, b, c;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      a <= 0;
      b <= 0;
      c <= 0;
    end
    else begin
      a <= max;
      b <= max - (max>>5) + (min>>2) + (min>>5);
      c <= (max>>1) + (max>>2) + (max>>4) +
           (min>>1) + (min>>4) + (min>>5);
    end

  wire GT1, GT2, GT3;
  DW01_cmp2 #(.width(N))
    u_cmp1 (
      .A(a),
      .B(b),
      .LEQ(0),
      .TC(0),
      .LT_LE( ),
      .GE_GT(GT1)
    );
 
  DW01_cmp2 #(.width(N))
    u_cmp2 (
      .A(a),
      .B(c),
      .LEQ(0),
      .TC(0),
      .LT_LE( ),
      .GE_GT(GT2)
    );

  DW01_cmp2 #(.width(N))
    u_cmp3 (
      .A(b),
      .B(c),
      .LEQ(0),
      .TC(0),
      .LT_LE( ),
      .GE_GT(GT3)
    );

  assign mag = GT1 ? (GT2 ? a : b) : (GT3 ? b : c);

endmodule
