package uart_pkg;

  typedef enum logic [1:0] {IDLE = 2'b00,
                            STRT = 2'b01,
                            DATA = 2'b11,
                            STOP = 2'b10,
                            XXX  = 'x   } state_e;

  localparam CLK_FREQ  = 50_000_000;

  localparam BAUD_RATE = 115_200;

  localparam DATA_BITS = 8;
  localparam STOP_BIT  = 1;
  
  localparam CYC_PER_BIT = CLK_FREQ / BAUD_RATE;
  localparam CNT_REG_LEN = $clog2(CYC_PER_BIT);
  localparam BIT_REG_LEN = $clog2(DATA_BITS);

  typedef logic [CNT_REG_LEN-1:0] cnt_t;
  typedef logic [BIT_REG_LEN:0] bit_t;
  typedef logic [DATA_BITS-1:0]   data_t;

endpackage : uart_pkg
