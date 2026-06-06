module zero_points (clk, rst_n, ld, vld,
                    rdata_in,
                    sdata_in,
                    sdata_out
                    );
  parameter N = 16;  // Data width
  
  input                 clk, rst_n, ld;
  input  signed [N-1:0] rdata_in, sdata_in;
  output signed [N-1:0] sdata_out;
  output                vld;

  parameter IDLE = 2'b00;
  parameter ISZP = 2'b01;
  parameter ISZC = 2'b11;
  parameter DONE = 2'b10;
  parameter XXX  =  'bx;

  reg [1:0] state, next;

  wire is_zero_point, is_zero_cross;
  wire ld_pos, zp_pos, zc_pos;

  wire signed [N-1:0] rdata, sdata;
  reg  signed [N-1:0] n_rdata, n_sdata;
 // reg  signed [N-1:0] n2_rdata, n2_sdata;

  reg                done, n_done;
  reg        [  2:0] cnt, n_cnt;
  reg                ena, n_ena;
  reg signed [N-1:0] dout, n_dout;

  reg ena_sync, ena_latch;

  reg signed [  N-1:0] a0, b0, b1;
  reg signed [  N-1:0] n_a0, n_b0, n_b1;
  wire signed [2*N-1:0] a1, n_a1;
  wire signed [2*N-1:0] quotient;
  wire signed [  N-1:0] remainder;
  wire                  divide_by_0;

  assign rdata = rdata_in;
  assign sdata = sdata_in;

  assign sdata_out = dout;
  assign vld = done;

  assign is_zero_point = |rdata ^ |n_rdata;
  assign is_zero_cross =  (rdata[N-1] ^ n_rdata[N-1]);

  edge_detection #(.STAGE(1)) u_ed_ld (
    .clk(clk), .rst_n(rst_n), .dir(1'b1), .sig(ld), .sig_edge(ld_pos));

  edge_detection #(.STAGE(1)) u_ed_zp (
    .clk(clk), .rst_n(rst_n), .dir(1'b1), .sig(is_zero_point), .sig_edge(zp_pos));

  edge_detection #(.STAGE(1)) u_ed_zc (
    .clk(clk), .rst_n(rst_n), .dir(1'b1), .sig(is_zero_cross), .sig_edge(zc_pos));

  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      n_rdata <= 0;
      n_sdata <= 0;
    end
    else if (ld_pos) begin
      n_rdata <= rdata;
      n_sdata <= sdata;
    end

  always @(posedge clk, negedge rst_n)
    if (!rst_n) state <= IDLE;
    else        state <= next;

  always @(*) begin
    next = XXX;
    case (state)
      IDLE : if (zp_pos)
               next = ISZP;
             else if (zc_pos)
               next = ISZC;
             else
               next = IDLE;
      ISZP : next = DONE;
      ISZC : if (cnt == 3)
               next = DONE;
             else
               next = ISZC;
      DONE :   next = IDLE;
      default: next = XXX;
    endcase
  end


  always @(*) begin
    n_done = 0;
    n_dout = 0;
    n_ena = 0;
    n_cnt = 0;
    n_a0 = 0;
    n_a1 = 0;
    n_b0 = 0;
    n_b1 = 0;
    case (state)
      IDLE : begin
               //n_dout = dout;
               if (zp_pos) ;
               else if (zc_pos) begin
                 n_ena = 1;
                 n_cnt = cnt + 1;
               end
               else ;
             end
      ISZP : begin
               n_done = 1;
               n_dout = n_sdata;
               n_ena = 0;
             end
      ISZC : begin
               //n_dout = dout;
               if (cnt == 1) begin
                 n_a0 = rdata;
                 n_b0 = n_sdata;
               end
               if (cnt == 2) begin
                 n_a1 = prod0;
               end
               if (cnt == 3) begin
                 n_a0 = n_rdata;
                 n_b0 = sdata;
               end
               if (cnt == 4) begin
                 n_a1 = n_a1 - prod0;
                 n_b1 = rdata - n_rdata;
               end
               if (cnt == 6) begin
                 n_ena = 0;
                 n_dout = quotient[N-1:0];
                 n_done = 1;
                 n_cnt = 0;
               end
               else begin
                 n_ena = 1;
                 n_cnt = cnt + 1;
               end
             end
      DONE : begin
               n_dout = dout;
             end
      default: ;
    endcase
  end

  always @(posedge clk, negedge rst_n)
    if (!rst_n) begin
      done <= 0;
      dout <= 0;
      ena <= 0;
      cnt <= 0;
      a0 <= 0;
      a1 <= 0;
      b0 <= 0;
      b1 <= 0;
    end
    else begin
      done <= n_done;
      dout <= n_dout;
      ena <= n_ena;
      cnt <= n_cnt;
      a0 <= n_a0;
      a1 <= n_a1;
      b0 <= n_b0;
      b1 <= n_b1;
    end

  always @(posedge clk or negedge rst_n)
    if (!rst_n) ena_sync <= 0;
    else        ena_sync <= ena;

  always @(*) begin
    if (!clk) ena_latch = ena_sync;
  end

  assign gated_clk = clk & ena_latch;

  DW_mult_pipe #(.a_width(N), .b_width(N),.num_stages(2))
    u_mul0 ( 
    .clk(gated_clk),
    .rst_n(rst_n),
    .en(1'b1),
    .tc(1'b1),
    .a(a0),
    .b(b0),
    .product(prod0)
    );

  DW_div_pipe #(.a_width(2*N),.b_width(N),.tc_mode(1),.num_stages(2))
    u_div (
      .clk(gated_clk),
      .rst_n(rst_n),
      .en(1'b1),
      .a(a1),
      .b(b1),
      .quotient(quotient),
      .remainder(remainder),
      .divide_by_0(divide_by_0)
    );

endmodule
