// Magnitude linear approximation example.
// z = sqrt(x^2 + y^2)
module mla#(
    parameter DATA_WIDTH = 16
)(
    output logic [DATA_WIDTH-1:0] mag,  // magnitude
    input  logic signed [DATA_WIDTH-1:0] r, i, // real, imag
    input  logic clk, rst_n
);

    logic [DATA_WIDTH-1:0] max, min;  // max > min

    always_comb begin
        max = (abs(r) > abs(i)) ? abs(r) : abs(i);
        min = (abs(r) > abs(i)) ? abs(i) : abs(r);
        mag = (a > b) ? ((a > c) ? a : c) : ((b > c) ? b : c);
    end

    logic [DATA_WIDTH-1:0] a, b, c;
    logic [DATA_WIDTH-1:0] b1, b2, c11, c12, c21, c22;

    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            {a, b, c} <= 0;
            {b1, b2, c11, c12, c21, c22} <= 0;
        end
        else begin
            a <= max;
            b1 <= max - (max>>5);
            b2 <= (min>>2) + (min>>5);
            b <= b1 + b2;
            c11 <= (max>>1) + (max>>2);
            c12 <= c11 + (max>>4);
            c21 <= (min>>1) + (min>>4);
            c22 <= c21 + (min>>5);
            c <= c12 + c22;
        end

    function [DATA_WIDTH-1:0] abs (input signed [DATA_WIDTH-1:0] x);
        abs = (x < 0) ? -x : x;
    endfunction : abs

endmodule : mla
