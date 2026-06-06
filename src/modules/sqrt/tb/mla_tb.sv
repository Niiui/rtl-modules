module mla_tb();

logic signed [15:0] re,im;
logic [15:0] mag;
logic [16:0] mag2;
logic clk, rst_n, en, valid1, valid2;

initial begin
    clk = 0;
    #50
    forever #10 clk = ~clk;
end

magnitude1 magnitude1(
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .re(re),
    .im(im),
    .mag(mag),
    .valid(valid1)
    );

magnitude2 magnitude2(
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .re(re),
    .im(im),
    .mag2(mag2),
    .valid(valid2)
    );

logic [31:0] random_number;
integer i;

real real_re,real_im;
logic [15:0] sq;


initial begin
    rst_n = 1;
    en = 0;
    #5 rst_n = 0;
    #50 rst_n = 1;
    //@(posedge clk) begin
    @(posedge clk) en = 1;
    for (i = 0; i < 200; i++) begin
        random_number = $urandom;
        re = random_number[31:16];
        im = random_number[15:0];
        @(posedge clk)
        real_re = re;
        real_im = im;
        sq = $sqrt(real_re*real_re + real_im*real_im);
    end
    $finish;
end

endmodule
