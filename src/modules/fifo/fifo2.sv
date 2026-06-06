// FIFO style #2 top-level module
// Reference from:
// http://www.sunburst-design.com/papers/CummingsSNUG2002SJ_FIFO2.pdf
module fifo2 #(
    parameter DATA_SIZE = 8,
    parameter ADDR_SIZE = 4
)(
    output logic [DATA_SIZE-1:0] rdata,
    output logic wfull, rempty,
    input  logic [DATA_SIZE-1:0] wdata,
    input  logic winc, wclk, wrst_n,
    input  logic rinc, rclk, rrst_n
);

    localparam DEPTH = 1<<ADDR_SIZE;
    logic [ADDR_SIZE-1:0] wptr, rptr, waddr, raddr;

    // FIFO memory buffer
    logic [DATA_SIZE-1:0] mem [0:DEPTH-1];

    always_comb
        rdata = mem[raddr];

    always_ff @(posedge wclk)
        if (wclken) mem[waddr] <= wdata;

    // Asynchronous the full/empty comparison logic
    logic aempty_n, afull_n;
    logic direction;
    logic high = 1'b1;

    always_comb begin
        dirset_n = ~( (wptr[ADDR_SIZE-1]^rptr[ADDR_SIZE-2]) & ~(wptr[ADDR_SIZE-2]^rptr[ADDR_SIZE-1]));
        dirclr_n = ~(~(wptr[ADDR_SIZE-1]^rptr[ADDR_SIZE-2]) &  (wptr[ADDR_SIZE-2]^rptr[ADDR_SIZE-1])) | ~wrst_n);
        aempty_n = ~((wptr == rptr) && !direction);
        afull_n  = ~((wptr == rptr) &&  direction); 
    end

    always_ff @(posedge high or negedge dirset_n or negedge dirclr_n)
        if      (!dirclr_n) direction <= 1'b0;
        else if (!dirset_n) direction <= 1'b1;
        else                direction <= high;

    // Read pointer & empty generation logic
    logic [ADDR_SIZE-1:0] rbin, rgnext, rbnext;
    logic aempty_n, rempty, rempty2;

    always_ff @(posedge rclk or negedge rrst_n)
        if (!rrst_n) {rbin, rptr} <= 0;
        else         {rbin, rptr} <= {rbnext, rgnext};

    always_comb begin
        rbnext = !rempty ? rbin + rinc : rbin;
        rgnext = (rbnext>>1) ^ rbnext;
    end

    always_ff @(posedge rclk or negedge aempty_n)
        if (!aempty_n} {rempty, rempty2} <= 2'b11;
        else           {rempty, rempty2} <= {rempty2, ~aempty_n};

    // Write pointer & full generation logic
    logic [ADDR_SIZE-1:0] wbin, wgnext, wbnext;
    logic afull_n, wfull, wfull2;

    always_ff @(posedge wclk or negedge wrst_n)
        if (!wrst_n) {wbin, wptr} <= 0;
        else         {wbin, wptr} <= {wbnext, wgnext};

    always_comb begin
        wbnext = !wfull ? wbin + winc : wbin;
        wgnext = (wbnext>>1) ^ wbnext;
    end

    always_ff @(posedge wclk or negedge wrst_n or negedge afull_n)
        if      (!wrst_n ) {wfull, wfull2} <= 2'b00;
        else if (!afull_n) {wfull, wfull2} <= 2'b11;
        else               {wfull, wfull2} <= {wfull2, ~afull_n};

endmodule
