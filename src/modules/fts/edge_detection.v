module edge_detection(clk, rst_n, dir, sig, sig_edge);
  parameter STAGE = 3;  // >= 2
  input     clk, rst_n;
  input     dir;        // 1 : posedge; 0 : negedge
  input     sig;
  output    sig_edge;

  //------------------error check------------------------
  initial begin
    if (STAGE < 2) begin
      begin
        $error("\033[1;31mERROR: STAGE(%0d) is less than 2\033[0m",
               DEPTH);
        $finish(1);
      end
    end
  end
  //------------------------------------------------------

  reg temp [STAGE-1:0];

  integer i;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      for (i = 0; i < STAGE; i = i + 1)
        temp[i] <= 0;
    end
    else begin
      temp[0] <= sig;
      //synthesis loop_limit 2000
      for (i = 1; i < STAGE; i = i + 1)
        temp[i] <= temp[i-1];
    end

  assign sig_edge = dir	? ~temp[STAGE-1] &  temp[STAGE-2] :
                           temp[STAGE-1] & ~temp[STAGE-2];

endmodule
