module equal_phase_interpolation (wclk, wrst_n, load, sdata_in,
                                  rclk, rrst_n, valid, sdata_out);

  parameter PC = 800;
  localparam AW1 = $clog2(PC);
  localparam DW = 4;//$clog2(PN+1); // interp_points cnt width;
  localparam AW2 = $clog2((PC - 1) * 2 + 1);

  input                wclk;
  input                wrst_n;
  input                load;
  input  signed [31:0] sdata_in;
  input                rclk;
  input                rrst_n;
  output               valid;
  output signed [31:0] sdata_out;

  wire start;
  edge_detection #(.STAGES(3), .DIR(0)) ed0 (
    .clk(wclk), .rst_n(wrst_n), .sig(load), .sig_edge(start));

  // input FIFO
  wire               winc_i;
  wire signed [31:0] wdata_i;
  wire               wfull_i;
  wire signed [31:0] rdata_i;
  wire               rempty_i;

  // output FIFO
  wire               wfull_o;
  reg                rinc_o;
  wire signed [31:0] rdata_o;
  wire               rempty_o;

  parameter IDLE = 4'b0001;
  parameter READ = 4'b0010;
  parameter INTP = 4'b0100;
  parameter WRTE = 4'b1000;
  parameter XXX  =  'bx;

  reg [3:0] state, next;

  reg        [DW:0] cnt, n_cnt;
  reg               rinc_i, n_rinc_i;
  reg               winc_o, n_winc_o;
  reg signed [31:0] wdata_o, n_wdata_o;
  reg        [63:0] pd, n_pd;

  // pchip interface
  reg                pld, n_pld;
  reg         [ 2:0] epmode, n_epmode;
  reg  signed [31:0] y0, y1, y2, y3;
  reg  signed [31:0] n_y0, n_y1, n_y2, n_y3;
  wire signed [31:0] yo;

  wire               pvld;
  wire               pvld_sync;
  wire signed [31:0] yo_sync;

  // rclk domain
  wire rd_start;

  edge_detection #(.STAGES(3), .DIR(1)) ed1 (
    .clk(rclk), .rst_n(rrst_n), .sig(wfull_o), .sig_edge(rd_start));

  always @(posedge rclk or negedge rrst_n)
    if (!rrst_n)
      rinc_o <= 0;
    else begin
      if (rd_start) rinc_o <= 1;
      else if (rempty_o) rinc_o <= 0;
      else rinc_o <= rinc_o;
    end

  assign valid = rinc_o & !rempty_o;
  assign sdata_out = valid ? rdata_o : 'bx;

  always @(posedge wclk, negedge wrst_n)
    if (!wrst_n) state <= IDLE;
    else         state <= next;

  always @(*)begin
    next = XXX;
    case (state)
      IDLE  : if (start)
                next = READ;
              else
                next = IDLE;
      READ  : if (cnt == 4)
                next = INTP;
              else
                next = READ;
      INTP  : if (pvld_sync)
                next = WRTE;
              else
                next = INTP;
      WRTE  : if (cnt == 1)
                next = IDLE;
              else
                next = WRTE;
      default: next = XXX;
    endcase
  end

  always @(*) begin
    n_cnt = 0;
    n_rinc_i = 0;
    n_winc_o = 0;
    n_wdata_o = 0;
    n_pd = 0;
    n_pld = 0;
    n_epmode = 0;
    n_y0 = 0;
    n_y1 = 0;
    n_y2 = 0;
    n_y3 = 0;
    case (state)
      IDLE  : if (start) begin
                n_epmode = 3'b100;
              end
              else ;
      READ  : if (cnt == 4) begin
                n_cnt = 0;
                n_rinc_i = 0;
                n_winc_o = 0;
                n_wdata_o = 0;
                n_pd = {y0, 32'b0};
                n_pld = 1;
                //n_epmode = 3'b100;
                n_y0 = y0;
                n_y1 = y1;
                n_y2 = y2;
                n_y3 = y3;
              end
              else begin
                n_cnt = cnt + 1;
                n_rinc_i = 1;
                n_winc_o = 0;
                n_wdata_o = 0;
                n_pd = 0;
                n_pld = 0;
                //n_epmode = 3'b100;
                n_y0 = y1;
                n_y1 = y2;
                n_y2 = y3;
                n_y3 = rdata_i;
              end
      INTP  : if (pvld_sync) begin
                n_rinc_i = 0;
                n_pd = {n_pd[63:32], yo};
                n_epmode = 3'b010;
              end
              else begin
                n_cnt = cnt;
                n_rinc_i = rinc_i;
                n_winc_o = winc_o;
                n_wdata_o = wdata_o;
                n_pd = pd;
                n_pld = pld;
                n_epmode = epmode;
                n_y0 = y0;
                n_y1 = y1;
                n_y2 = y2;
                n_y3 = y3;
              end
      WRTE  : if (cnt == 1) begin
                n_cnt = 0;
                n_rinc_i = 0;
                n_winc_o = 1;
                n_wdata_o = pd[31:0];
                n_pd = pd;
                n_pld = pld;
                n_epmode = epmode;
                n_y0 = y0;
                n_y1 = y1;
                n_y2 = y2;
                n_y3 = y3;
              end
              else begin
                n_cnt = cnt + 1;
                n_rinc_i = 0;
                n_winc_o = 1;
                n_wdata_o = pd[63:32];
                n_pd = pd;
                n_pld = pld;
                n_epmode = epmode;
                n_y0 = y0;
                n_y1 = y1;
                n_y2 = y2;
                n_y3 = y3;
              end
      default:begin
                n_cnt = 'bx;
                n_rinc_i = 'bx;
                n_winc_o = 'bx;
                n_wdata_o = 'bx;
                n_pd = 'bx;
                n_pld = 'bx;
                n_epmode = 'bx;
                n_y0 = 'bx;
                n_y1 = 'bx;
                n_y2 = 'bx;
                n_y3 = 'bx;
              end
    endcase
  end

  always @(posedge wclk or negedge wrst_n)
    if (!wrst_n) begin
      cnt <= 0;
      rinc_i <= 0;
      winc_o <= 0;
      wdata_o <= 0;
      pd <= 0;
      pld <= 0;
      epmode <= 0;
      y0 <= 0;
      y1 <= 0;
      y2 <= 0;
      y3 <= 0;
    end
    else begin
      cnt <= n_cnt;
      rinc_i <= n_rinc_i;
      winc_o <= n_winc_o;
      wdata_o <= n_wdata_o;
      pd <= n_pd;
      pld <= n_pld;
      epmode <= n_epmode;
      y0 <= n_y0;
      y1 <= n_y1;
      y2 <= n_y2;
      y3 <= n_y3;
    end

  synchronizer #(.WIDTH(1), .STAGES(2)) sync0 (
    .i_clk(wclk), .i_rst_n(wrst_n), .i_data(load),
    .o_clk(wclk), .o_rst_n(wrst_n), .o_data(winc_i));

  synchronizer #(.WIDTH(32), .STAGES(2)) sync1 (
    .i_clk(wclk), .i_rst_n(wrst_n), .i_data(sdata_in),
    .o_clk(wclk), .o_rst_n(wrst_n), .o_data(wdata_i));

  fifo #(.DSIZE(32),.ASIZE(AW1))u_fifo_i(
    .wclk(wclk), .wrst_n(wrst_n), .winc(winc_i), .wdata(wdata_i), .wfull(wfull_i),
    .rclk(wclk), .rrst_n(wrst_n), .rinc(rinc_i), .rdata(rdata_i), .rempty(rempty_i)
  );

  fifo #(.DSIZE(32),.ASIZE(AW2)) u_fifo_o(
    .wclk(wclk), .wrst_n(wrst_n), .winc(winc_o), .wdata(wdata_o), .wfull(wfull_o),
    .rclk(rclk), .rrst_n(rrst_n), .rinc(rinc_o), .rdata(rdata_o), .rempty(rempty_o)
  );

  synchronizer #(.WIDTH(1), .STAGES(2)) sync2 (
    .i_clk(wclk), .i_rst_n(wrst_n), .i_data(pvld),
    .o_clk(wclk), .o_rst_n(wrst_n), .o_data(pvld_sync));

  synchronizer #(.WIDTH(32), .STAGES(2)) sync3 (
    .i_clk(wclk), .i_rst_n(wrst_n), .i_data(yo),
    .o_clk(wclk), .o_rst_n(wrst_n), .o_data(yo_sync));

  pchip #(.INTERP_NUM(1))
    u_pchip (
      .clk(wclk),
      .rst_n(wrst_n),
      .load(pld),
      .epmode(epmode),
      .y0(y0),
      .y1(y1),
      .y2(y2),
      .y3(y3),
      .valid(pvld),
      .yo(yo)
    );

endmodule
