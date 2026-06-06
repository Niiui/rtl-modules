module magnitude2#(
    parameter DW = 16
)(
    output logic [DW:0] mag2,
    output logic valid,
    input  logic signed [DW-1:0] re, im,
    input  logic clk, rst_n, en
);
    logic [DW-1:0] mag;
    logic [DW-1:0] max, min, a, b, c;

    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n)  {max, min} <= 0;
        else if (en) {max, min} <= abs(re) > abs(im) ? {abs(re), abs(im)} :
                                                     {abs(im), abs(re)};

    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) {a, b, c, valid} <= 0;
        else begin
            a <= max;
            b <= max - (max>>5) + (min>>2) + (min>>5);
            c <= (max>>1) + (max>>2) + (max>>4) + 
                 (min>>1) + (min>>4) + (min>>5);
            valid <= 1'b1;
        end

    always_comb begin
        mag = a > b ? (a > c ? a : c) : (b > c ? b: c);
        mag2 = mag<<1;
    end

    function [DW-1:0] abs (input logic signed [DW-1:0] x);
        abs = x[DW-1] ? -x : x;
    endfunction : abs

endmodule : magnitude2
