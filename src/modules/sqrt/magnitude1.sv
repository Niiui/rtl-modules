// Standalone fixed-point magnitude approximation with a small pipelined structure.
module magnitude1#(
    parameter DW = 16
)(
    output logic [DW-1:0] mag,
    output logic valid,
    input  logic signed [DW-1:0] re, im,
    input  logic clk, rst_n, en
);

    logic [DW-1:0] max, min, a, b, c;

    // max = max(|re|, |im|);  min = min(|re|, |im|);
    always_ff @(posedge clk or negedge rst_n)
        if  (!rst_n) {max, min} <= '0;
        else if (en) {max, min} <= abs(re) > abs(im) ? {abs(re), abs(im)} :
                                                       {abs(im), abs(re)};

    // a = max;
    // b = 31/32 * max +  9/32 * min;
    // c = 13/16 * max + 19/32 * min;
    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) {a, b, c, valid} <= '0;
        else begin
            a <= max;
            b <= max - (max>>5) + (min>>2) + (min>>5);
            c <= (max>>1) + (max>>2) + (max>>4) + 
                 (min>>1) + (min>>4) + (min>>5);
            valid <= 1'b1;
        end

    // mag = max(a, b, c);
    always_comb
        mag = a > b ? (a > c ? a : c) : (b > c ? b: c);

    // abs of x
    function [DW-1:0] abs (input logic signed [DW-1:0] x);
        abs = x[DW-1] ? -x : x;
    endfunction : abs

endmodule : magnitude1
