`timescale 1ns / 1ps
// Wrapper around the Xilinx 1024-point FFT IP.
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/08 09:42:21
// Design Name: 
// Module Name: fft_1024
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


module fft_1024(
  // config
  input  logic [7:0] s_axis_config_tdata,
  input  logic s_axis_config_tvalid,
  output logic s_axis_config_tready,
  // slave
  input  logic [31:0] s_axis_data_tdata,
  input  logic s_axis_data_tvalid,
  output logic s_axis_data_tready,
  input  logic s_axis_data_tlast,
  // master
  output logic signed [31:0] m_axis_data_tdata,
  output logic [7:0] m_axis_data_tuser,
  output logic m_axis_data_tvalid,
  input  logic m_axis_data_tready,
  output logic m_axis_data_tlast,
  // system
  input  logic aclk, aclken, aresetn);

  // status
  logic [7:0] m_axis_status_tdata;
  logic m_axis_status_tvalid;
  logic m_axis_status_tready;

  // event
  logic event_frame_started;
  logic event_tlast_unexpected;
  logic event_tlast_missing;
  logic event_status_channel_halt;
  logic event_data_in_channel_halt;
  logic event_data_out_channel_halt;

xfft_0 u_xfft_0 (
  .aclk(aclk),                                                // input wire aclk
  .aclken(aclken),                                            // input wire aclken
  .aresetn(aresetn),                                          // input wire aresetn
  .s_axis_config_tdata(s_axis_config_tdata),                  // input wire [7 : 0] s_axis_config_tdata
  .s_axis_config_tvalid(s_axis_config_tvalid),                // input wire s_axis_config_tvalid
  .s_axis_config_tready(s_axis_config_tready),                // output wire s_axis_config_tready
  .s_axis_data_tdata(s_axis_data_tdata),                      // input wire [31 : 0] s_axis_data_tdata
  .s_axis_data_tvalid(s_axis_data_tvalid),                    // input wire s_axis_data_tvalid
  .s_axis_data_tready(s_axis_data_tready),                    // output wire s_axis_data_tready
  .s_axis_data_tlast(s_axis_data_tlast),                      // input wire s_axis_data_tlast
  .m_axis_data_tdata(m_axis_data_tdata),                      // output wire [31 : 0] m_axis_data_tdata
  .m_axis_data_tuser(m_axis_data_tuser),                      // output wire [7 : 0] m_axis_data_tuser
  .m_axis_data_tvalid(m_axis_data_tvalid),                    // output wire m_axis_data_tvalid
  .m_axis_data_tready(m_axis_data_tready),                    // input wire m_axis_data_tready
  .m_axis_data_tlast(m_axis_data_tlast),                      // output wire m_axis_data_tlast
  .m_axis_status_tdata(m_axis_status_tdata),                  // output wire [7 : 0] m_axis_status_tdata
  .m_axis_status_tvalid(m_axis_status_tvalid),                // output wire m_axis_status_tvalid
  .m_axis_status_tready(m_axis_status_tready),                // input wire m_axis_status_tready
  .event_frame_started(event_frame_started),                  // output wire event_frame_started
  .event_tlast_unexpected(event_tlast_unexpected),            // output wire event_tlast_unexpected
  .event_tlast_missing(event_tlast_missing),                  // output wire event_tlast_missing
  .event_status_channel_halt(event_status_channel_halt),      // output wire event_status_channel_halt
  .event_data_in_channel_halt(event_data_in_channel_halt),    // output wire event_data_in_channel_halt
  .event_data_out_channel_halt(event_data_out_channel_halt)  // output wire event_data_out_channel_halt
);

endmodule
