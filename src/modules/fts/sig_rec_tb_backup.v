`timescale 1ns / 1ps

module sig_rec_tb();

logic clk ,rst_n, valid, en;
logic signed [31:0] dout;
logic signed [31:0] dout2;
logic valid2;
logic filter_valid;
logic signed [15:0] sdata[1:26000];
logic signed [15:0] rdata[1:26000];

logic sig_ready;

logic signed [15:0] sdata_in, rdata_in;
logic signed [15:0] sdata_out, rdata_out;

  filter_bg u_fir_sdata
    (
    .clk(clk),
    .clk_enable(en),
    .reset(rst_n),
    .filter_in(sdata_in),
    .filter_out(sdata_out)
    );

  filter_bg u_fir_rdata
    (
    .clk(clk),
    .clk_enable(en),
    .reset(rst_n),
    .filter_in(rdata_in),
    .filter_out(rdata_out)
    );

sig_rec uut (
        .clk(clk),
        .rst_n(rst_n),
        .ref_(rdata_out),
        .smp(sdata_out),
        .sig_ready(sig_ready),
        .dout(dout),
        .valid(valid)
    );

logic signed [15:0] sdata_out2, rdata_out2;
  filter_top #(.N(16),.CLK_FREQ_M(100),.ADC_kSPS(250))
    u_filter (
      .clk(clk),
      .en(en),
      .rst_n(rst_n),
      .sdata_in(sdata_in),
      .rdata_in(rdata_in),
      .sdata_out(sdata_out2),
      .rdata_out(rdata_out2),
      .valid(filter_valid)
    );

logic zero_flag;
logic signed [15:0] sdo0, sdo1, rdo0, rdo1;
zero_crossing_detection #(.N(16))
  u_zd (
    .clk(clk),
    .rst_n(rst_n),
    .en(en),
    .load(filter_valid),
    .sdata_in(sdata_out2),
    .rdata_in(rdata_out2),
    .rdata_out0(rdo0),
    .rdata_out1(rdo1),
    .sdata_out0(sdo0),
    .sdata_out1(sdo1),
    .zero_flag(zero_flag)
    );


sig_rec uut2 (
        .clk(clk),
        .rst_n(rst_n),
        .ref_(rdata_out2),
        .smp(sdata_out2),
        .sig_ready(sig_ready),
        .dout(dout2),
        .valid(valid2)
    );

logic done;
logic signed [15:0] sdata_out_usr;
  signal_reconstruction #(.N(16))
    u_sr (
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .load(filter_valid),
      .rdata_in(rdata_out2),
      .sdata_in(sdata_out2),
      .sdata_out(sdata_out_usr),
      .done(done)
    );


  logic        [ 9:0] cnt, position;
  logic signed [15:0] max;
  logic signed [15:0] sdata_out_epp;
  logic dump;
  logic wfull, rempty;
  equal_phase_points #(.N(16))
    u_epp (
    .clk(clk),
    .rst_n(rst_n),
    .en(sig_ready),
    .load(done),
    .sdata_in(sdata_out_usr),
    .dump(dump),
    .sdata_out(sdata_out_epp),
    .wfull(wfull),
    .rempty(rempty),
    .cnt(cnt),
    .max(max),
    .position(position)
    );

initial begin
    clk = 0;
    forever #5 clk = ~clk;
end


//integer k1;
//initial begin
//    // 复位
//    rst_n = 0;sig_ready=0;en = 0;dump=0;
//    $readmemb("sData_bin.mem", sdata);
//    $readmemb("rData_bin.mem", rdata);
//    $display("success!");
//    #20;
//    rst_n = 1;sig_ready=1;
//    for(k1=1;k1<26000;k1=k1+1) begin
//      repeat(400) @(posedge clk) begin   //800    4000ns    250kSPS
//      //@(posedge adc_clk) begin
//        rdata_in  = rdata[k1];
//        sdata_in  = sdata[k1];
//        en = 1;
//        //sig_ready = 1;
//      end
//    end
//    #14 sig_ready=0;
//    @(posedge clk)  en = 0; sig_ready = 0;
    
//    $stop;
//end

initial begin
  rst_n = 1;
  sig_ready = 0;
  en = 0;
  dump =0;
  $readmemb("sData_bin.mem", sdata);
  $readmemb("rData_bin.mem", rdata);
  $display("success!");
  #20
  rst_n = 0;
  #100
  rst_n = 1;
end

logic [15:0] count;          // 主计数器，用于索引数据
logic [15:0] clk_counter;    // 时钟周期计数器，用于计数 400 个时钟周期

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        // 复位逻辑
        en <= 1'b1;
        sig_ready <= 1'b1;
        dump <= 1'b0;
        count <= 0;
        clk_counter <= 0;     // 初始化时钟周期计数器
    end
    else begin
        if (clk_counter == 399) begin  // 每 400 个时钟周期更新一次
            clk_counter <= 0;         // 重置时钟周期计数器

            if (count < 16'd26000) begin
                rdata_in <= rdata[count];
                sdata_in <= sdata[count];
                count <= count + 1'b1; // 更新主计数器
            end
            else begin
                rdata_in <= 0;
                sdata_in <= 0;
                en <= 0;
                sig_ready <= 0;
                count <= count;            // 重置主计数器
//                $stop;
//                #1000
//                $finish;
            end
        end
        else begin
            clk_counter <= clk_counter + 1'b1; // 递增时钟周期计数器
        end
    end
end

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      dump <= 1'b0;
    end
    else if (rempty && !en) begin
      dump <= ~dump;
    end
end


endmodule
