module adc_clk_gen_tb;
  reg clk,rst;
  wire clk_o,clk_o2;
  adc_clk_gen DUT (.clk_o(clk_o),
                   .clk_o2(clk_o2),
                    .clk_i(clk),
                    .rst_n(rst)); 
  
  always #5 clk=!clk;
  
  initial
    begin
      clk=0;
      rst=1;
      //#12 rst=1;
      @(posedge clk) rst = 0;
      #100
      @(posedge clk) rst = 1;
      
      #80 rst = 0;
      #100 rst = 1;
      #20 rst = 0;
      #100 rst =1;
      $finish();
    end
endmodule