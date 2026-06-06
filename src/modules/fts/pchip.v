module pchip(clk, rst_n, en, sel, load,
             x_in,
             x_in0, x_in1, x_in2, x_in3,
             y_in0, y_in1, y_in2, y_in3,
             y_out,
             done
             );
  // Piecewise cubic hermite interPolation polynomial
  // F-C method
  parameter N = 16;  // Data width
  parameter stages = 6;

  input                   clk, rst_n, en, load;
  input         [    2:0] sel;
  // sel : 001 begin point interpolation  x0 < x < x1
  //     : 010 middle point interpolation x1 < x < x2
  //     : 100 end point interpolation    x2 < x < x3
  input  signed [  N-1:0] x_in;
  input  signed [  N-1:0] x_in0, x_in1, x_in2, x_in3;
  input  signed [  N-1:0] y_in0, y_in1, y_in2, y_in3;
  output signed [4*N-1:0] y_out;
  output                  done;

  reg signed [N-1:0] xin;
  reg signed [N-1:0] x0, x1, x2, x3;
  reg signed [N-1:0] y0, y1, y2, y3;
  
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      xin <= 0;
      x0  <= 0;
      x1  <= 0;
      x2  <= 0;
      x3  <= 0;
      y0  <= 0;
      y1  <= 0;
      y2  <= 0;
      y3  <= 0;
    end
    else if (load) begin
        xin <= x_in;
        x0  <= x_in0;
        x1  <= x_in1;
        x2  <= x_in2;
        x3  <= x_in3;
        y0  <= y_in0;
        y1  <= y_in1;
        y2  <= y_in2;
        y3  <= y_in3;
    end

  wire        [  N-1:0] h_out0, h_out1, h_out2;
  wire signed [  N-1:0] del_out0, del_out1, del_out2;
  wire signed [  N-1:0] d_out0, d_out3;
  wire signed [2*N-1:0] d_out1, d_out2;

  pchip_diff #(.N(N))
    u_diff0 (
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .x_in0(x0),
      .y_in0(y0),
      .x_in1(x1),
      .y_in1(y1),
      .h_out0(h_out0),
      .del_out0(del_out0),
      //.del_out1( ),
      .divide_by_zero( )
    );

  pchip_diff #(.N(N))
    u_diff1 (
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .x_in0(x1),
      .y_in0(y1),
      .x_in1(x2),
      .y_in1(y2),
      .h_out0(h_out1),
      .del_out0(del_out1),
      //.del_out1( ),
      .divide_by_zero( )
    );

  pchip_diff #(.N(N))
    u_diff2 (
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .x_in0(x2),
      .y_in0(y2),
      .x_in1(x3),
      .y_in1(y3),
      .h_out0(h_out2),
      .del_out0(del_out2),
      //.del_out1( ),
      .divide_by_zero( )
    );

  pchip_end_slope #(.N(N),.direction(0))
    u_end_slope0 (
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .h_in0(h_out0),
      .del_in0(del_out0),
      .h_in1(h_out1),
      .del_in1(del_out1),
      .d_out1(d_out0),
      //.d_out2(),
      .divide_by_zero( )
    );

  pchip_slopes #(.N(N))
    u_slopes1 (
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .h_in0(h_out0),
      .del_in0(del_out0),
      .h_in1(h_out1),
      .del_in1(del_out1),
      .d_out1(d_out1),
      //.d_out2( ),
      .divide_by_zero( )
    );

  pchip_slopes #(.N(N))
    u_slopes2 (
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .h_in0(h_out1),
      .del_in0(del_out1),
      .h_in1(h_out2),
      .del_in1(del_out2),
      .d_out1(d_out2),
      //.d_out2( ),
      .divide_by_zero( )
    );

  pchip_end_slope #(.N(N),.direction(1))
    u_end_slope3 (
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .h_in0(h_out1),
      .del_in0(del_out1),
      .h_in1(h_out2),
      .del_in1(del_out2),
      .d_out1(d_out3),
      //.d_out2(),
      .divide_by_zero( )
    );

  wire signed [  N-1:0] x, y;
  wire        [  N-1:0] h;
  wire signed [  N-1:0] del;
  wire signed [2*N-1:0] d, dn;

  assign   x = sel[0] ? x0 :
               sel[1] ? x1 :
                        x2 ;
  assign   y = sel[0] ? y0 :
               sel[1] ? y1 :
                        y2 ;
  assign   h = sel[0] ? h_out0 :
               sel[1] ? h_out1 :
                        h_out2 ;
  assign del = sel[0] ? del_out0 :
               sel[1] ? del_out1 :
                        del_out2 ;
  assign   d = sel[0] ? {{N{d_out0[N-1]}},d_out0} :
               sel[1] ? d_out1 :
                        d_out2 ;
  assign  dn = sel[0] ? d_out1 :
               sel[1] ? d_out2 :
                        {{N{d_out3[N-1]}},d_out3} ;

  wire signed [4*N-1:0] yo;
  pchip_interpolate #(.N(N))
    u_interpolate (
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .x_in0(x),
      .y_in0(y),
      .x_in(x_in),
      .h_in(h),
      .del_in(del),
      .d_in0(d),
      .d_in1(dn),
      .y_out(yo)
      );

  reg signed [4*N-1:0] yo_reg;
  reg [$clog2(stages)-1:0] counter;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      counter <= 0;
    end
    else if(load) begin
      counter <= 0;
    end
    else if(counter == stages) begin
      counter <= counter;
    end
    else begin
      counter <= counter + 1;
    end

  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      yo_reg <= 0;
    end
    else if (done) begin
      yo_reg <= yo;
    end 

  assign done = counter == stages;
  assign y_out = yo_reg;

endmodule
