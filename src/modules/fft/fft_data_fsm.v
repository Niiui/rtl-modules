module fft_data_fsm(clk, rst_n,
                    sdata_in, sdata_dump,
                    valid, ready, last, data);
  parameter N = 16;
  parameter PERIOD_CNT = 600;
  parameter INTERP_NUM = 9;
  localparam FFT_NUM = (PERIOD_CNT - 1) * (INTERP_NUM + 1) + 1;
  localparam AW = $clog2(FFT_NUM);

  input                   clk, rst_n;
  input  signed [  N-1:0] sdata_in;
  output                  sdata_dump;
  output        [2*N-1:0] data;
  output                  valid;
  input                   ready;
  output                  last;

  parameter IDLE = 2'b00;
  parameter WRTE = 2'b01;
  parameter WAIT = 2'b10;
  parameter LAST = 2'b11;
  parameter XXX  =  'bx;

  reg        [   1:0] state, next;
  reg        [AW-1:0] cnt, n_cnt;
  reg                 valid_r, n_valid;
  reg                 dump_r, n_dump;
  reg                 last_r, n_last;
  reg signed [ N-1:0] data_r, n_data;

  always @(posedge clk, negedge rst_n)
    if (!rst_n) state <= IDLE;
    else        state <= next;

  always @(*) begin
    next = XXX;
    case (state)
      IDLE : if (sdata_valid & ready)
               next = WRTE;
             else
               next = IDLE;
      WRTE : if (!ready)
               next = WAIT;
             else if (cnt == FFT_NUM - 1)
               next = LAST;
             else
               next = WRTE;
      WAIT : if (ready)
               next = WRTE;
             else
               next = WAIT;
      LAST :   next = IDLE;
      default: next = XXX;
    endcase
  end

  always @(*) begin
    n_valid = 0;
    n_dump = 0;
    n_last = 0;
    n_data = 0;
    case (state)
      IDLE : if (sdata_valid & ready) begin
               n_valid = 1;
               n_dump = 1;
               n_data = sdata_in;
             end
             else ;
      WRTE : begin
               n_valid = 1;
               n_data = sdata_in;
               if (!ready) begin
                 n_dump = 0;
                 n_last = 0;
               end
               else if (cnt == FFT_NUM - 1) begin
                 n_dump = 1;
                 n_last = 1;
               end
               else begin
                 n_dump = 1;
                 n_last = 0;
               end
             end
      WAIT : begin
               n_valid = 1;
               n_last = 0;
               n_data = sdata_in;
               if (ready) begin
                 n_dump = 1;
               end
               else begin
                 n_dump = 0;
               end
             end
      LAST : ;
      default: ;
    endcase
  end

  always @(posedge clk, negedge rst_n)
    if (!rst_n) begin
      dump_r <= 0;
      data_r <= 0;
      valid_r <= 0;
      last_r <= 0;
    end
    else begin
      dump_r <= n_dump;
      data_r <= n_data;
      valid_r <= n_valid;
      last_r <= n_last;
    end

  assign sdata_dump = dump_r;
  assign data = {{N{1'b0}}, data_r};
  assign valid = valid_r;
  assign last = last_r;

endmodule
