// FIFO style #1 top-level module
// Reference from :
// http://www.sunburst-design.com/papers/CummingsSNUG2002SJ_FIFO1.pdf 

module fifo1 #(
    parameter DATA_SIZE = 8,       // Memory data word width
    parameter ADDR_SIZE = 4        // Number of mem address bits
)(
    output logic [DATA_SIZE-1:0] rdata,
    output logic wfull, rempty,
    input  logic [DATA_SIZE-1:0] wdata,
    input  logic winc, wclk, wrst_n,
    input  logic rinc, rclk, rrst_n
);

    logic rempty_val;
    logic [ADDR_SIZE:0] rbin, rgraynext, rbinnext;
    logic wfull_val;
    logic [ADDR_SIZE:0] wbin, wgraynext, wbinnext;
    logic [ADDR_SIZE-1:0] waddr, raddr;
    logic [ADDR_SIZE:0]   wptr, rq1_wptr, rq2_wptr;
    logic [ADDR_SIZE:0]   rptr, wq1_rptr, wq2_rptr;

    // FIFO memory buffer
    localparam DEPTH = 1 << ADDR_SIZE;
    logic [DATA_SIZE-1:0] mem [0:DEPTH-1];

    always_comb
        rdata = mem[raddr];

    always_ff @(posedge wclk)
        if (wclken && !wfull) mem[waddr] <= wdata;

    // Read-domain to write-domain synchronizer
    always_ff @(posedge wclk or negedge wrst_n)
        if (!wrst_n) {wq2_rptr, wq1_rptr} <= 0;
        else         {wq2_rptr, wq1_rptr} <= {wq1_rptr, rptr};

    // Write-domain to read-domain synchronizer
    always_ff @(posedge rclk or negedge rrst_n)
        if (!rrst_n) {rq2_wptr, rq1_wptr} <= 0;
        else         {rq2_wptr, rq1_wptr} <= {rq1_wptr, wptr}; 

    // Read pointer & empty generation logic

    // GRAYSTYLE2 pointer
    always_ff @(posedge rclk or negedge rrst_n)
        if (!rrst_n) {rbin, rptr} <= 0;
        else         {rbin, rptr} <= {rbinnext, rgraynext};

    always_comb begin
        // Memory read-address pointer (okay to use binary to address memory)
        raddr = rbin[ADDRSIZE-1:0];
        rbinnext = rbin + (rinc & ~rempty);
        rgraynext = (rbinnext>>1) ^ rbinnext;
        // FIFO empty when the next rptr == synchronized wptr or on reset
        rempty_val = (rgraynext == rq2_wptr);
    end

    always_ff @(posedge rclk or negedge rrst_n)
        if (!rrst_n) rempty <= 1'b1;
        else         rempty <= rempty_val;

    // Write pointer & full generation logic
    // GRAYSTYLE2 pointer
    always_ff @(posedge wclk or negedge wrst_n)
        if (!wrst_n) {wbin, wptr} <= 0;
        else         {wbin, wptr} <= {wbinnext, wgraynext};

    always_comb begin
        // Memory write-address pointer (okay to use binary to address memory)
        waddr = wbin[ADDRSIZE-1:0];
        wbinnext = wbin + (winc & ~wfull);
        wgraynext = (wbinnext>>1) ^ wbinnext;
        wfull_val = (wgraynext == {~wq2_rptr[ADDR_SIZE-:1],
                                    wq2_rptr[ADDR_SIZE-2:0]});
    end

    always_ff @(posedge wclk or negedge wrst_n)
        if (!wrst_n) wfull <= 1'b0;
        else         wfull <= wfull_val;

endmodule
