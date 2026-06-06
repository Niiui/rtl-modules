import uart_pkg::*;

module uart_rx(
  output data_t data,
  output logic valid,
  input  logic rxd, clk, rst_n, en);

  // logic declaration
  cnt_t cnt; 
  bit_t bit_cnt;
  logic n_rxd, n2_rxd, reg_rxd, n_bit, n_valid, n_sample;
  logic start, done, stop;

  // FSM block 1
  state_e state, next;
  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n) state <= IDLE;
    else        state <= next;

  // FSM block 2
  always_comb begin
    next = XXX;
    case (state)
      IDLE : if (!reg_rxd) next = STRT;
      else               next = IDLE;
      STRT : if (start)  next = DATA;
      else               next = STRT;
      DATA : if (done)   next = STOP;
      else               next = DATA;
      STOP : if (stop)   next = IDLE;
      else               next = STOP;
      default:           next = XXX;
    endcase
  end

  // FSM block 3
  always_comb begin
    n_valid = '0;
    case (state)
      IDLE : if (reg_rxd) n_valid = '1;
      else ; // IDLE
      STRT : ;  // no change
      DATA : ;  // no change
      STOP : if (stop) n_valid = '1;
      else ; // STOP
      default:         n_valid = 'x;
    endcase
  end

  // FSM block 4
  always_ff @(posedge clk, negedge rst_n)
  if (!rst_n) valid <= '0;
  else        valid <= n_valid;

  // Sample point
  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n)                      n_sample <= '0;
    else if (cnt == CYC_PER_BIT / 2) n_sample <= reg_rxd;

  // Sample data
  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n)                      data <= '0;
    else if (state == DATA && n_bit) data <= {n_sample, data[DATA_BITS-1:1]};

  // Baud cycle count
  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n)                      cnt <= '0;
    else if (cnt == CYC_PER_BIT - 1) cnt <= '0;
    else if (next != IDLE)           cnt <= cnt + 1'b1;

  // Baud bit count
  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n)                      n_bit <= '0;
    else if (cnt == CYC_PER_BIT - 2) n_bit <= '1;
    else                             n_bit <= '0;

  // Receive data delay 2 cycle
  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n)  {n_rxd, n2_rxd, reg_rxd} <= '1;
    else if (en) {n_rxd, n2_rxd, reg_rxd} <= {rxd, n_rxd, n_rxd | n2_rxd};

  // Data count
  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n)                      bit_cnt <= '0;
    else if (next == IDLE)           bit_cnt <= '0;
    else if (cnt == CYC_PER_BIT - 2) bit_cnt <= (state == STOP) ? '0 : bit_cnt + 1'b1;

  // Start data transfer
  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n)                      start <= '0;
    else if (state == STRT && n_bit) start <= '1;
    else                             start <= '0;

  // Data transfer done
  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n)                                 done <= '0;
    else if (bit_cnt == DATA_BITS + 1 && n_bit) done <= '1;
    else                                        done <= '0;

  // Transfer stop
  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n)                     stop <= '0;
    else if(state == STOP && n_bit) stop <= '1;
    else                            stop <= '0;

endmodule : uart_rx
