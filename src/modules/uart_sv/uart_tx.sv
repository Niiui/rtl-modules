import uart_pkg::*;

module uart_tx(
  output logic txd, busy,
  input  data_t data,
  input  logic clk, rst_n, en);

  // logic declaration
  cnt_t cnt; 
  bit_t bit_cnt;
  data_t txd_data;
  logic n_bit, n_txd, n_busy;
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
      IDLE : if (en)    next = STRT;
      else              next = IDLE;
      STRT : if (start) next = DATA;
      else              next = STRT;
      DATA : if (done)  next = STOP;
      else              next = DATA;
      STOP : if (stop)  next = IDLE;
      else              next = STOP;
      default:          next = XXX;
    endcase
  end

  // FSM block 3
  always_comb begin
    {n_txd, n_busy} = {'1, '0};
    case (state)
      IDLE : if (en)    {n_txd, n_busy} = {         '0, '1};
      else ; // IDLE
      STRT : if (start) {n_txd, n_busy} = {txd_data[0], '1};
      else              {n_txd, n_busy} = {         '0, '1};
      DATA : if (done)  {       n_busy} = {             '1};
      else              {n_txd, n_busy} = {txd_data[0], '1};
      STOP : if (!stop) {       n_busy} = {             '1};
      else ; // STOP
      default:          {n_txd, n_busy} = 'x;
    endcase
  end

  // FSM block 4
  always_ff @(posedge clk, negedge rst_n)
  if (!rst_n) begin
    txd  <= '1;
    busy <= '0;
  end
  else begin
    txd  <= n_txd;
    busy <= n_busy;
  end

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

  // Data to transfer
  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n)                      txd_data <= '0;
    else if (en)                     txd_data <= data;
    else if (state == DATA && n_bit) txd_data <= {'0, txd_data[7:1]};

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
    if (!rst_n)                              done <= '0;
    else if (bit_cnt == DATA_BITS + 1 && n_bit) done <= '1;
    else                                     done <= '0;

  // Transfer stop
  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n)                     stop <= '0;
    else if(state == STOP && n_bit) stop <= '1;
    else                            stop <= '0;

endmodule : uart_tx
