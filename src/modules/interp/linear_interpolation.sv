// Linear interpolation
// Reference points : (0, y0), (1, y1)
//
//      L(x) = y0 * (1-x) + y1 * x  ( 0<= x <= 2^PRECISION-1 )
module linear_interpolation#(
    parameter DATA_WIDTH = 16,
    parameter PRECISION  = 4
)(
    output logic [DATA_WIDTH-1:0] y,
    input  logic [DATA_WIDTH-1:0] y0, y1,
    input  logic [PRECISION-1:0] x,
    input  logic clk, rst_n, en
);

    logic [DATA_WIDTH+PRECISION-1:0] y_0, y_1, y_2;

    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) y <= '0;
        else begin
            y_0 <= y0 * (1'b1 - x);
            y_1 <= y1 * x;
            y_2 <= y_0 + y_1;
            y   <= y_2[DATA_WIDTH+PRECISION-1:+DATA-WIDTH];
        end

endmodule : linear_interpolation
