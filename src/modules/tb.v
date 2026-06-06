`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2023/11/02 15:06:31
// Design Name: 
// Module Name: tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module tb();

reg clk, rst, clk_enable,clk_enable2;
reg signed [15:0] din,din2,din3;
wire signed [15:0] dout,dout2,dout3;
wire signed [15:0] peak,max_peak,zero;
wire valid,valid2;
reg en;

  filter_da_16 u_filter_da_16
    (
    .clk(clk),
    .clk_enable(clk_enable),
    .reset(rst),
    .filter_in(din),
    .filter_out(dout)
    );

  filter_da_16 u2_filter_da_16
    (
    .clk(clk),
    .clk_enable(clk_enable),
    .reset(rst),
    .filter_in(din2),
    .filter_out(dout2)
    );

  filter_da_16 u3_filter_da_16
    (
    .clk(clk),
    .clk_enable(clk_enable2),
    .reset(rst),
    .filter_in(din3),
    .filter_out(dout3)
    );

peak_detr peak_detr_instance(
    .peak(peak),
    .max_peak(max_peak),
    .valid(valid),
    .threshold(16'd4096),
    .data(dout),
    .clk(clk),
    .rst_n(rst),
    .en(en)
);

zero_detr zero_detr_instance(
  .zero(zero),
  .valid(valid2),
  .data(dout),
  .data_i(dout2),
  .clk(clk),
  .rst_n(rst),
  .en(en)
);

wire s_axis_config_tready,s_axis_data_tready,m_axis_data_tvalid,m_axis_data_tlast;
wire event_frame_started,event_tlast_unexpected,event_tlast_missing,event_status_channel_halt;
wire event_data_in_channel_halt,event_data_out_channel_halt;
reg signed [31:0] s_axis_data_tdata;
reg s_axis_data_tvalid,s_axis_data_tlast,m_axis_data_tready;
wire signed [31:0] m_axis_data_tdata;

fft1024 your_instance_name (
  .aclk(clk),                                                // input wire aclk
  .aresetn(rst),                                          // input wire aresetn
  .s_axis_config_tdata(8'b1),                  // input wire [23 : 0] s_axis_config_tdata
  .s_axis_config_tvalid(1'b1),                // input wire s_axis_config_tvalid
  .s_axis_config_tready(s_axis_config_tready),                // output wire s_axis_config_tready
  .s_axis_data_tdata(s_axis_data_tdata),                      // input wire [31 : 0] s_axis_data_tdata
  .s_axis_data_tvalid(s_axis_data_tvalid),                    // input wire s_axis_data_tvalid
  .s_axis_data_tready(s_axis_data_tready),                    // output wire s_axis_data_tready
  .s_axis_data_tlast(s_axis_data_tlast),                      // input wire s_axis_data_tlast
  .m_axis_data_tdata(m_axis_data_tdata),                      // output wire [31 : 0] m_axis_data_tdata
  .m_axis_data_tvalid(m_axis_data_tvalid),                    // output wire m_axis_data_tvalid
  .m_axis_data_tready(m_axis_data_tready),                    // input wire m_axis_data_tready
  .m_axis_data_tlast(m_axis_data_tlast),                      // output wire m_axis_data_tlast
  .event_frame_started(event_frame_started),                  // output wire event_frame_started
  .event_tlast_unexpected(event_tlast_unexpected),            // output wire event_tlast_unexpected
  .event_tlast_missing(event_tlast_missing),                  // output wire event_tlast_missing
  .event_status_channel_halt(event_status_channel_halt),      // output wire event_status_channel_halt
  .event_data_in_channel_halt(event_data_in_channel_halt),    // output wire event_data_in_channel_halt
  .event_data_out_channel_halt(event_data_out_channel_halt)  // output wire event_data_out_channel_halt
);



parameter CYCLE_200MHz = 5;
parameter INDEX = 15;

initial clk = 0;
always #(2.5) clk = ~clk;

reg signed [15:0] data_mem[1:26000];
reg signed [15:0] data_mem2[1:26000];
reg signed [15:0] data_mem3[0:1023];

//reg[4:0] n;
initial begin
//	$display("data success");
//	for (n = 0; n <= 100; n = n + 1)
//		$display("%h", data_mem[n]);
end

integer k1,k2;
initial begin
	rst = 1'b0;
	din = 'b0;
	din2 = 'b0;
	din3 = 'b0;
	en = 'b0;
	clk_enable = 'b0;
	clk_enable2 = 'b0;
	m_axis_data_tready = 1'b1;
	
	$readmemb("rData_bin.txt", data_mem);
	$readmemb("sData_bin.txt", data_mem2);
	$readmemb("sData2_bin.txt", data_mem3);
	$display("success!");


	#20 rst = 1'b1;
	for(k1=1;k1<26000;k1=k1+1) begin
	   repeat(20) @(posedge clk) en = 1'b0;//800    4000ns    250kSPS
		@(posedge clk) begin
		  clk_enable = 1'b1;
		  din  = data_mem[k1];
		  din2 = data_mem2[k1];
		  en = 1'b1;
		end
		//#200;//@(posedge clk);
	end
	for(k2=1;k2<1024;k2=k2+1) begin
	   repeat(15) @(posedge clk)
	   clk_enable2 = 1'b1;
	   din3 = data_mem3[k2];
	end
    $finish();
end

reg [9:0] count;
reg data_finish_flag;

reg signed [15:0] fft_i_out,fft_r_out;
reg signed [31:0] fft_abs;

always@(posedge clk or negedge rst) begin
    if(!rst) begin
        s_axis_data_tvalid <= 'b0;
        s_axis_data_tdata <= 'b0;
        s_axis_data_tlast <= 'b0;
        data_finish_flag <= 'b0;
        count <= 'b0;
        //rst <= 'b1;
    end
    else if (s_axis_data_tready) begin
        if (count == 10'd1023) begin
            s_axis_data_tvalid <= 1'b1;
            s_axis_data_tlast <= 1'b1;
            s_axis_data_tdata <= {16'd0, data_mem3[count]};
            count <= 'b0;
            data_finish_flag <= 1'b1;
        end
        else begin
            s_axis_data_tvalid <= 1'b1;
            s_axis_data_tlast <= 1'b0;
            s_axis_data_tdata <= {16'd0, data_mem3[count]};
            count <= count + 1'b1;
        end
    end
    else begin
        s_axis_data_tvalid <= 1'b0;
        s_axis_data_tlast <= 1'b0;
        s_axis_data_tdata <= s_axis_data_tdata;
    end
end

always@(posedge clk)
    if (m_axis_data_tvalid) begin
        fft_r_out <= m_axis_data_tdata[15:0];
        fft_i_out <= m_axis_data_tdata[31:16];
    end

always @(posedge clk)
    fft_abs <= $signed(fft_r_out) * $signed(fft_r_out) + $signed(fft_i_out) * $signed(fft_i_out);

endmodule
