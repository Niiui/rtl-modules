module adc_clk_gen(
  output logic clk_o, clk_o2,
  input  logic clk_i, rst_n);

  logic a,b,c;

  always_ff @(posedge clk_i, negedge rst_n)
    if (!rst_n) a <= '0;
    else        a <= ~(a|b); // ~(a|b); // ~a && ~b;

  always_ff @(posedge clk_i, negedge rst_n)
    if (!rst_n) b <= '0;
    else        b <= a;

  always_ff @(negedge clk_i, negedge rst_n)
    if (!rst_n) c <= '0;
    else        c <= a;
  // reference : https://www.mikrocontroller.net/attachment/177198/Clock_Dividers_Made_Easy.pdf
  // 3 LUT & 2 FF
  assign     clk_o = '0; 
  always_comb begin

    clk_o = (clk_o | a ) && (clk_i | ~b);
  end
  // reference : https://www.onsemi.com/pub/Collateral/AND8001-D.PDF#page=2
  // 2 LUT & 3 FF
  always_comb
    clk_o2 = a | c;

endmodule : adc_clk_gen
