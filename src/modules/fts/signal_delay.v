module signal_delay(clk, rst_n, en, din, dout);
  parameter N = 15;
  parameter STAGE = 1;
  input          clk, rst_n, en;
  input  [N-1:0] din;
  output [N-1:0] dout;

  //------------------error check------------------------
  initial begin
    if (STAGE < 0) begin
      begin
        $error("\033[1;31mERROR: STAGE(%0d) cannot be negative\033[0m", STAGE);
        $finish(1);
      end
    end
  end
  //------------------------------------------------------

  if (STAGE == 0) begin
    assign dout = din;
  end

  else begin
    reg [N-1:0] temp [STAGE-1:0];

    integer i;
    always @(posedge clk or negedge rst_n)
      if (!rst_n) begin
        for (i = 0; i < STAGE; i = i + 1)
          temp[i] <= 0;
      end
      else if (en) begin
        temp[0] <= din;
        for (i = 1; i < STAGE; i = i + 1)
          temp[i] <= temp[i-1];
      end

    assign dout = temp[STAGE-1];
  end

endmodule
