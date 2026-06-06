module lininterp#(
    parameter DATA_WIDTH = 4,
    parameter DIVIDE_CNT = 2
)(
    output logic [DATA_WIDTH-1:0] y,
    input  logic [DATA_WIDTH-1:0] y0, y1,
    input  logic [DIVIDE_CNT-1:0] x0, x1,
    input  logic clk, rst_n, en
    );

    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) y <= '0;
        else



    fifo2 #(.DATA_SIZE(16), ADDR_SIZE(1024))(
        .rdata(rdata),
        .wfull(wfull),
        .rempty(rempty),
        .wdata(wdata),
        .winc(winc),
        .wclk(wclk),
        .wrst_n(wrst_n),
        .rinc(rinc),
        .rclk(rclk),
        .rrst_n(rrst_n)
        )

endmodule : lininterp
