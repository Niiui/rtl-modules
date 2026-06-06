// Linear interpolation
// Reference points : (0, y0), (1, y1)
//
//      L(x) = y0 * (1-x) + y1 * x  ( 0<= x <= 2^PRECISION-1 )

module linear_interpolation#(
    parameter DATA_WIDTH = 4,
    parameter PRECISION  = 2
)(
    output logic signed [DATA_WIDTH+PRECISION-1:0] y,
    input  logic signed [DATA_WIDTH-1:0] y0, y1,
    input  logic [PRECISION-1:0] x,
    input  logic clk, rst_n, en
);

    logic signed [DATA_WIDTH+PRECISION-1:0] y_;

    always_comb begin
        y_ = y0 * ('1 - x) + y0 + y1 * x;
        y = y_>>>PRECISION;
    end


endmodule : linear_interpolation