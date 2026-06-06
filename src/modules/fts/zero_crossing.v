module zero_crossing (clk, rst_n,
                      ld,
                      rdata_in,
                      sdata_in,
                      sdata_out,
                      vld
                      );
  parameter N = 16;  // Data width
  
  input                 clk, rst_n, ld;
  input  signed [N-1:0] rdata_in, sdata_in;
  output signed [N-1:0] sdata_out;
  output                vld;

  wire ld_pos;
  edge_detection #(.STAGE(1))
    u_ed_load (
      .clk(clk),
      .rst_n(rst_n),
      .dir(1'b1),
      .sig(ld),
      .sig_edge(ld_pos)
    );

  parameter IDLE = 2'b00;
  parameter ISZP = 2'b01;
  parameter ISZC = 2'b11;
  parameter DONE = 2'b10;
  parameter XXX  =  'bx;

  reg [1:0] state, next;

  wire is_zero_point, is_zero_cross;

  assign is_zero_point = n_rdata == 0;
  assign is_zero_cross = n_rdata[N-1] ^ rdata[N-1];

  assign rdata = rdata_in;
  assign sdata = sdata_in;

  wire signed [N-1:0] rdata, sdata;
  reg  signed [N-1:0] n_rdata, n_sdata;

  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      n_rdata <= 'bx;
      n_sdata <= 'bx;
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
      IDLE : if (is_zero_point)
               next = ISZP;
             else if (is_zero_cross)
               next = ISZC;
             else
               next = IDLE;
      ISZP : next = DONE;
      ISZC : if (cnt == 4'b0111)
               next = DONE;
             else
               next = ISZC;
      DONE :   next = IDLE;
      default: next = XXX;
    endcase
  end


  reg done, n_done;
  reg [3:0] cnt, n_cnt;
  reg ena, n_ena;
  reg signed [N-1:0] dout, n_dout;

  always @(*) begin
    n_done = 0;
    n_dout = 0;
    n_ena = 0;
    n_cnt = 0;
    case (state)
      IDLE : if (is_zero_point) ;
             else if (is_zero_cross) begin
               n_cnt = cnt + 1;
               n_ena = 1;
             end
             else ;
      ISZP : begin
               n_done = 1;
               n_dout = n_sdata;
               n_ena = 0;
             end
      ISZC : if (cnt == 4'b0111) begin
               n_ena = 0;
               n_dout = quotient[N-1:0];
               n_done = 1;
               n_cnt = 0;
             end
               n_ean = 1;
               n_cnt = cnt + 1;
             end
      DONE : begin
               n_data = 0;
               n_cnt = cnt;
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
    end
    else begin
      done <= n_done;
      dout <= n_dout;
      ena <= n_ena;
      cnt <= n_cnt;
    end

  reg ena_sync;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      ena_sync <= 0;
    end
    else begin
      ena_sync <= ena;
    end

  reg ena_latch;
  
  always @(*) begin
    if (!clk) begin
      ena_latch = ena_sync;
    end
  end

  assign gated_clk = clk & ena_latch;

  wire signed [2*N-1:0] prod1, prod2;
  wire signed [2*N-1:0] quotient;
  wire signed [  N-1:0] remainder;
  wire                  divide_by_0;

  DW_mult_pipe #(.a_width(N), .b_width(N),.num_stages(2))
    u_mul0 ( 
    .clk(gated_clk),
    .rst_n(rst_n),
    .en(1'b1),
    .tc(1'b1),
    .a(rdata),
    .b(n_sdata),
    .product(prod1)
    );

  DW_mult_pipe #(.a_width(N), .b_width(N),.num_stages(2))
    u_mul1 ( 
      .clk(gated_clk),
      .rst_n(rst_n),
      .en(1'b1),
      .tc(1'b1),
      .a(n_rdata),
      .b(sdata),
      .product(prod2)
    );

  DW_div_pipe #(.a_width(2*N),.b_width(N),.tc_mode(1),.num_stages(2))
    u_div0 (
      .clk(gated_clk),
      .rst_n(rst_n),
      .en(1'b1),
      .a(prod1 - prod2),
      .b(rdata - n_rdata),
      .quotient(quotient),
      .remainder(remainder),
      .divide_by_0(divide_by_0)
    );


endmodule
