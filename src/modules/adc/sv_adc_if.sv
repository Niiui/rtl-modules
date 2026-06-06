module sv_adc_if(
  // data interface
  output logic [15:0] data,
  output logic valid,
  // adc spi interface
  output logic din, cnv, sclk,
  input  logic dout,
  // system signals
  // enable is pulse signal
  // enable signal as Sample Speed (100k~1M)
  input  logic clk, rst_n, en); //clk = 200MHz


  parameter CLK_PERIOD = 5;
  parameter CNV_MAX = 710;
  localparam CNV_DONE = CNV_MAX / CLK_PERIOD - 1;

  //-------------------- SCLK Generator ----------
  //-------------------- START -------------------
  logic a, b, clk_div;
  always_ff @(posedge clk)
    if (!rst_n) {a, b} <= '0;
    else        {a, b} <= {~a & ~b, a};

  always_comb
    clk_div = (clk_div | a) && (clk | ~b);
  //-------------------- END ---------------------

  logic en_r, start_cnv;
  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n) {start_cnv, en_r} <= '0;
    else        {start_cnv, en_r} <= {en & !en_r, en};

  logic [7:0] cnt;
  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n)         cnt <= '0;
    else if (start_cnv) cnt <= '0;
    else if (cnv)       cnt <= cnt + 1'b1;

  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n)               cnv <= '0;
    else if (start_cnv)       cnv <= '1;
    else if (cnt == CNV_DONE) cnv <= '0;

  logic cnv_r, start_acq;
  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n) {start_acq, cnv_r} <= '0;
    else        {start_acq, cnv_r} <= {!cnv & cnv_r, cnv};

  logic [3:0] cnt2;
  always_ff @(negedge sclk)
    if (!rst_n)         cnt2 <= '0;
    else if (start_acq) cnt2 <= '0;
    else if (acq)       cnt2 <= cnt2 + 1'b1;

  logic acq;
  always_ff @(posedge sclk)
    if (!rst_n)             acq <= '0;
    else if (start_acq)     acq <= '1;
    else if (cnt2 == 15) acq <= '0;

  always_comb
    sclk = acq & clk_div;

  always_ff @(posedge sclk)
    if (!rst_n) data <= '0;
    else        data <= {data[14:0], dout};

  logic acq_r, end_acq;
  always_ff @(posedge clk, negedge rst_n)
    if (!rst_n) {end_acq, acq_r} <= '0;
    else        {end_acq, acq_r} <= {!acq & acq_r, acq};

  always_ff @(negedge sclk)
   if (!rst_n) valid <= '0;
   else if (cnt2 == 5'd16) valid <= '1;
    else if (start_cnv) valid <= '0;

endmodule : sv_adc_if
