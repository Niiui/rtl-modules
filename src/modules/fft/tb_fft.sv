`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/07 14:23:12
// Design Name: 
// Module Name: tb_fft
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


module tb_fft();


// input signals
logic clk, rst_n;
logic s_axis_data_tvalid, s_axis_data_tlast;
logic signed [31:0] s_axis_data_tdata;
logic m_axis_data_tready;

// output signals
logic s_axis_config_tready;
logic s_axis_data_tready;
logic m_axis_data_tvalid, m_axis_data_tlast;
logic signed [31:0] m_axis_data_tdata;

// event signals
logic event_frame_started, event_tlast_unexpected;
logic event_tlast_missing, event_status_channel_halt;
logic event_data_in_channel_halt, event_data_out_channel_halt;

fft1024 u_fft1024 (
  .aclk(clk),                                                // input wire aclk
  .aresetn(rst_n),                                          // input wire aresetn
  .s_axis_config_tdata(8'b0),                  // input wire [7 : 0] s_axis_config_tdata
  .s_axis_config_tvalid(1'b0),                // input wire s_axis_config_tvalid
  .s_axis_config_tready(s_axis_config_tready),                // output wire s_axis_config_tready
  .s_axis_data_tdata(s_axis_data_tdata),                      // input wire [31 : 0] s_axis_data_tdata
  .s_axis_data_tvalid(s_axis_data_tvalid),                    // input wire s_axis_data_tvalid
  .s_axis_data_tready(s_axis_data_tready),                    // output wire s_axis_data_tready
  .s_axis_data_tlast(s_axis_data_tlast),                      // input wire s_axis_data_tlast
  .m_axis_data_tdata(m_axis_data_tdata),                      // output wire [63 : 0] m_axis_data_tdata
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

logic signed [15:0] fft_i_out,fft_r_out;
logic signed [15:0] mem[0:1023];
logic signed [31:0] fft_abs;
initial $readmemb("sData2_bin.txt", mem);
integer i;

initial begin
    clk = 0;
    # 150
    forever #50 clk = ~clk;
end

initial begin
    rst_n = 1;
    s_axis_data_tvalid = 0;
    s_axis_data_tdata = 32'h0;
    s_axis_data_tlast = 0;
    m_axis_data_tready = 1;
    # 145
    s_axis_data_tdata = 32'h0;
    begin
        for(i=0;i<1024;i=i+1) begin
            @(negedge clk)
            s_axis_data_tvalid <= 1;
            s_axis_data_tdata <= {16'h0,mem[i]};
        end
    end
    # 10;
    s_axis_data_tlast = 1;
    s_axis_data_tdata = 32'h0;
    s_axis_data_tvalid = 0;
    # 10
    s_axis_data_tlast = 0;
    # 4000 $finish();
end



    assign fft_r_out = m_axis_data_tdata[15:0];
    assign fft_i_out = m_axis_data_tdata[31:16];

always @(posedge clk)
    fft_abs <= $signed(fft_r_out) * $signed(fft_r_out) + $signed(fft_i_out) * $signed(fft_i_out);

endmodule
