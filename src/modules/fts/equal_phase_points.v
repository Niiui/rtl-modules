module equal_phase_points(clk, rst_n,
                          wr, ld,
                          sdata_in,
                          rd, vld,
                          sdata_out
                          );  

  parameter N = 16;   // Data width
  parameter PERIOD_CNT = 600;
  localparam AW = $clog2(PERIOD_CNT);  // Address width

  input                  clk, rst_n;
  input                  wr;
  input                  ld;
  input  signed [ N-1:0] sdata_in;
  input                  rd;
  output                 vld;
  output signed [ N-1:0] sdata_out;

  wire        [AW-1:0] period_cnt = PERIOD_CNT;
  wire                 wfull, rempty;
  wire        [AW-1:0] cnt, position;
  wire signed [ N-1:0] max;
  reg         [AW-1:0] cnt_reg, position_reg;
  reg  signed [ N-1:0] max_reg;

  wire wr_pos, wr_neg;
  wire GE;

  edge_detection #(.STAGE(1))
    u_ed_wr_pos (
      .clk(clk),
      .rst_n(rst_n),
      .dir(1'b1),
      .sig(wr),
      .sig_edge(wr_pos)
    );

  edge_detection #(.STAGE(1))
    u_ed_wr_neg (
      .clk(clk),
      .rst_n(rst_n),
      .dir(1'b0),
      .sig(wr),
      .sig_edge(wr_neg)
    );

  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      cnt <= 0;
      position <= 0;
      max <= 0;
    end
    else if (wr_pos) begin
      cnt <= 0;
      position <= 0;
      max <= 0;
    end
    else if (ld) begin
      cnt <= cnt + 1;
      if (sdata_in > max) begin
        max <= sdata_in;
        position <= cnt;
      end
    end


  parameter IDLE = 2'b00;
  parameter WRTE = 2'b01;
  parameter WAIT = 2'b11;
  parameter READ = 2'b10;
  parameter XXX  =  'bx;

  reg [1:0] state, next;

  always @(posedge clk, negedge rst_n)
    if (!rst_n) state <= IDLE;
    else        state <= next;

  always @(*) begin
    next = XXX;
    case (state)
      IDLE : if (wr_pos)
               next = WRTE;
             else
               next = IDLE;
      WRTE : if (wfull)
               next = WAIT;
             else if (wr_neg)
               next = WAIT;
             else
               next = WRTE;
      WAIT : if (rd_pos)
               next = READ;
             else
               next = WAIT;
      READ : if (rempty)
               next = IDLE;
             else
               next = READ;
      default: next = XXX;
    endcase
  end

  always @(*) begin
    n_done = 0;
    n_dout = 0;
    n_ena = 0;
    n_cnt = 0;
    case (state)
      IDLE : ;
      WRTE : if (wfull)
               next = WAIT;
             else if (wr_neg)
               next = WAIT;
             else
               next = WRTE;
      WAIT : if (rd_pos)
               next = READ;
             else
               next = WAIT;
      READ : begin
               n_dout = 0;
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

  

  DW01_cmp2 #(.width(AW))
    u_cmp0 (
      .A(cnt - (cnt>>4)),   // 0.9375(>>4) or 0.875(>>3)
      .B(period_cnt),       // period_cnt
      .LEQ(0),
      .TC(0),
      .LT_LE( ),
      .GE_GT(GE)
      );


  assign valid = GE & !rempty;

  wire valid_d;
  signal_delay #(.N(1),.STAGE(2))
    u_sd3 (
      .clk(clk),
      .rst_n(rst_n),
      .en(1),
      .din(valid),
      .dout(valid_d)
    );

  wire dump;
  assign dump = valid_d & valid;



  always @(posedge clk or negedge rst_n)
    if (!rst_n) wr_sync <= 0;
    else        wr_sync <= wr;

  always @(*) begin
    if (!clk) wr_latch = wr_sync;
  end

  assign wclk = clk & wr_latch;

  always @(posedge clk or negedge rst_n)
    if (!rst_n) rd_sync <= 0;
    else        rd_sync <= rd;

  always @(*) begin
    if (!clk) rd_latch = wr_sync;
  end

  assign rclk = clk & rd_latch;


  fifo1 #(.DSIZE(N),.ASIZE(AW))
    u_fifo0(
      .winc(ld),
      .wclk(wclk),
      .wrst_n(rst_n),
      .rinc(rd),
      .rclk(rclk),
      .rrst_n(rst_n),
      .wfull(wfull),
      .rempty(rempty),
      .wdata(sdata_in),
      .rdata(sdata_out_fifo0)
    );

  wire GE_L, GE_R;
  DW01_cmp2 #(.width(AW))
    u_cmp1 (
      .A(position - (position>>4)), // 0.9375 * max_position
      .B(period_cnt>>1),
      .LEQ(0),
      .TC(0),
      .LT_LE( ),
      .GE_GT(GE_L)
      );

  DW01_cmp2 #(.width(AW))
    u_cmp2 (
      .A(cnt - position), // 0.875 * max_position
      .B(period_cnt>>1),
      .LEQ(0),
      .TC(0),
      .LT_LE( ),
      .GE_GT(GE_R)
      );

  wire [2*AW-1:0] numerator;
  DW_mult_pipe #(.a_width(AW), .b_width(AW),.num_stages(2))
    u_mul ( 
    .clk(clk),
    .rst_n(rst_n),
    .en(valid),
    .tc(0),
    .a(position),
    .b(period_cnt),
    .product(numerator)
    );

  wire [AW-1:0] balance;
  DW_div_pipe #(.a_width(2*AW),.b_width(AW),.tc_mode(0),.num_stages(2))
    u_div (
      .clk(clk),
      .rst_n(rst_n),
      .en(valid),
      .a(numerator),
      .b(cnt),
      .quotient(balance),
      .remainder( ),
      .divide_by_0( )
      );

  wire [AW-1:0] cnt_left, cnt_right;

  assign cnt_left = (GE_L & GE_R) ? position - (period_cnt>>1) : position - balance;
  assign cnt_right = cnt_left + period_cnt;

  reg [AW-1:0] fifo_cnt;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      fifo_cnt <= 0;
    end
    else begin
      if (dump) begin
        fifo_cnt <= fifo_cnt + 1'b1;
      end
      else begin
        fifo_cnt <= 0;
      end
    end


endmodule
