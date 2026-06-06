// Minimal testbench for the standalone magnitude approximation module.
module mla_tb();

logic signed [15:0] r,i;
logic [15:0] mag;
logic clk, rst_n;

initial begin
    clk = 0;
    #50
    forever #10 clk = ~clk;
end

mla dut#(
    DATA_WIDTH = 16
    )(
    .clk(clk),
    .rst_n(rst_n),
    .r(r),
    .i(i),
    .mag(mag)
    );

initial begin
    rst_n = 1;
    #100 rst_n = 0;
    r = 16'd3;
    i = 16'd4;
end

endmodule
