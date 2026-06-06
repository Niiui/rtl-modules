// ADC acquisition top-level with SPI timing, conversion control, and sample valid generation.
module adc(
  // data interface
  // Two's Complement , 2C
  output logic signed [15:0] data,
  output logic valid,
  // adc spi interface
  output logic din, cnv, sclk,
  input  logic dout,
  // system signals
  // enable is pulse signal
  // enable signal as Sample Speed (100k~1M)
  input  logic clk, rst_n, en); //clk = 200MHz

  //-------------------- PARAMETER ---------------
  parameter CLK_PERIOD = 5;
  parameter CNV_MAX = 710;
  localparam CNV_DONE = CNV_MAX / CLK_PERIOD - 1;
  localparam ACQ_DONE = 16 - 1;
  //-------------------- CLK_DIV -----------------
  logic a, b, clk_div;
  always_ff @(posedge clk)
    if (!rst_n) {a, b} <= '0;
    else        {a, b} <= {~a & ~b, a};

  always_comb begin
    clk_div = '0;
    clk_div = (clk_div | a) && (clk | ~b);
  end
  //-------------------- CNV ---------------------
  logic en_r, start_cnv;
  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n) {start_cnv, en_r} <= '0;
    else        {start_cnv, en_r} <= {en & !en_r, en};

  logic [7:0] cnt;
  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n)         cnt <= '0;
    else if (start_cnv) cnt <= '0;
    else if (cnv)       cnt <= cnt + '1;

  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n)               cnv <= '0;
    else if (start_cnv)       cnv <= '1;
    else if (cnt == CNV_DONE) cnv <= '0;
  //-------------------- ACQ ---------------------
  logic cnv_r, start_acq;
  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n) {start_acq, cnv_r} <= '0;
    else        {start_acq, cnv_r} <= {!cnv & cnv_r, cnv};

  logic [4:0] cnt2;
  logic acq;
  always_ff @(negedge clk_div)
    if (!rst_n)         cnt2 <= '0;
    else if (start_acq) cnt2 <= '0;
    else if (acq)       cnt2 <= cnt2 + '1;

  always_ff @(negedge clk_div)
    if (!rst_n)                acq <= '0;
    else if (start_acq)        acq <= '1;
    else if (cnt2 == ACQ_DONE) acq <= '0;
  //-------------------- VALID -------------------
  logic acq_r, end_acq;
  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n) {end_acq, acq_r} <= '0;
    else        {end_acq, acq_r} <= {!acq & acq_r, acq};

  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n)         valid <= '0;
    else if (end_acq)   valid <= '1;
    else if (start_cnv) valid <= '0;
  //-------------------- SCLK & DIN --------------
  always_comb begin
    sclk = acq & clk_div;
    din = '1;
  end
  //-------------------- DATA --------------------
  always_ff @(negedge sclk)
    if (!rst_n) data <= '0;
    else        data <= {data[14:0], dout};

endmodule : adc
