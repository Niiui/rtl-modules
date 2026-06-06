module clk_3_tb;
  reg clk,rst;
  wire clk_3;
  
  clk_3 DUT (clk,rst,clk_3); 
  
  always #5 clk=!clk;
  
  initial
    begin
      clk=0;
      rst=0;
      #20 rst=1;
      #200 $finish();
    end
  initial
    begin
      $dumpfile("dump.vcd");
      $dumpvars();
    end
endmodule