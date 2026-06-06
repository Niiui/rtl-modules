module magnitude1#(
    parameter DW = 16
)(
    output logic [DW-1:0] mag,
    input  logic signed [DW-1:0] r, i,
    input  logic clk, rst_n, en
);

    logic [DW-1:0] max, min;
    logic [DW-1:0] a, b, c;

    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n)  {max, min} <= 0;
        else if (en) {max, min} <= abs(r) > abs(i) ? {abs(r), abs(i)} :
                                                     {abs(i), abs(r)};

    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) {a, b, c} <= 0;
        else begin
            a <= max;
            b <= max - (max>>5) + (min>>2) + (min>>5);
            c <= (max>>1) + (max>>2) + (max>>4) + 
                 (min>>1) + (min>>4) + (min>>5);
        end

    always_comb
        mag = a > b ? (a > c ? a : c) : (b > c ? b: c);

    function [DW-1:0] abs (input logic signed [DW-1:0] x);
        abs = x[DW-1] ? -x : x;
    endfunction : abs

endmodule : magnitude1
