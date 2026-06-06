module interp_filter#(
    parameter DW = 16
)(
    output logic signed [DW-1:0] data_o,
    input  logic signed [DW-1:0] data_i,
    input  logic clk, rst_n, en
    );

    logic signed [DW-1:0] y1, y2;
    logic signed [DW:0] y;

    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) {y1, y2, y} <= '0;
        else if (en) begin
            {y1, y2} <= {y2, data_i};
            y <= y1 + ((y2 - y1)>>>2);
        end

    always_comb
        data_o = $signed(y[DW-1:0]);

endmodule : interp_filter