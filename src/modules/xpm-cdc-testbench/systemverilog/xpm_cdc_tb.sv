// d52cbaca0ef8cf4fd3d6354deb5066970fb6511d02d18d15835e6014ed847fb0
//----------------------------------------------------------------------------
// Testbench: xpm_cdc_tb.sv
//----------------------------------------------------------------------------
//
// (c) Copyright 2016 Xilinx, Inc. All rights reserved.
//
// This file contains confidential and proprietary information
// of Xilinx, Inc. and is protected under U.S. and
// international copyright and other intellectual property
// laws.
//
// DISCLAIMER
// This disclaimer is not a license and does not grant any
// rights to the materials distributed herewith. Except as
// otherwise provided in a valid license issued to you by
// Xilinx, and to the maximum extent permitted by applicable
// law: (1) THESE MATERIALS ARE MADE AVAILABLE "AS IS" AND
// WITH ALL FAULTS, AND XILINX HEREBY DISCLAIMS ALL WARRANTIES
// AND CONDITIONS, EXPRESS, IMPLIED, OR STATUTORY, INCLUDING
// BUT NOT LIMITED TO WARRANTIES OF MERCHANTABILITY, NON-
// INFRINGEMENT, OR FITNESS FOR ANY PARTICULAR PURPOSE; and
// (2) Xilinx shall not be liable (whether in contract or tort,
// including negligence, or under any other theory of
// liability) for any loss or damage of any kind or nature
// related to, arising under or in connection with these
// materials, including for any direct, or any indirect,
// special, incidental, or consequential loss or damage
// (including loss of data, profits, goodwill, or any type of
// loss or damage suffered as a result of any action brought
// by a third party) even if such damage or loss was
// reasonably foreseeable or Xilinx had been advised of the
// possibility of the same.
//
// CRITICAL APPLICATIONS
// Xilinx products are not designed or intended to be fail-
// safe, or for use in any application requiring fail-safe
// performance, such as life-support or safety devices or
// systems, Class III medical devices, nuclear facilities,
// applications related to the deployment of airbags, or any
// other applications that could lead to death, personal
// injury, or severe property or environmental damage
// (individually and collectively, "Critical
// Applications"). Customer assumes the sole risk and
// liability of any use of Xilinx products in Critical
// Applications, subject only to applicable laws and
// regulations governing limitations on product liability.
//
// THIS COPYRIGHT NOTICE AND DISCLAIMER MUST BE RETAINED AS
// PART OF THIS FILE AT ALL TIMES.
// ***************************************************************************
//
// Filename: xpm_cdc_tb.sv
//
// Description:
//   This is the demo testbench top file for the xpm_cdc modules.
//

`timescale 1ps/1ps

module xpm_cdc_tb();

  ///////////////////////////////////////////////////////////////////////////
  // Define local constants.
  ///////////////////////////////////////////////////////////////////////////

  localparam TCQ = 1;
  parameter SrcClkPeriod   = 3000;
  parameter DestClkPeriod  = 1333;

  parameter SIM_ASSERT_CHK            = 1;

// cdc_single parameters
  parameter S_DEST_SYNC_FF            = 4;
  parameter S_SRC_INPUT_REG           = 1;

// cdc_gray parameters
  parameter GY_DEST_SYNC_FF           = 4;
  parameter GY_REG_OUTPUT             = 0;
  parameter GY_SIM_LOSSLESS_GRAY_CHK  = 0;
  parameter GY_WIDTH                  = 2;

// cdc_handshake parameters
  parameter HS_DEST_EXT_HSK           = 1;
  parameter HS_DEST_SYNC_FF           = 4;
  parameter HS_SRC_SYNC_FF            = 4;
  parameter HS_WIDTH                  = 1;

// cdc_pulse parameters
  parameter PL_DEST_SYNC_FF           = 4;
  parameter PL_REG_OUTPUT             = 0;
  parameter PL_RST_USED               = 1;

// cdc_array_single parameters
  parameter AS_DEST_SYNC_FF           = 4;
  parameter AS_SRC_INPUT_REG          = 1;
  parameter AS_WIDTH                  = 2;

// cdc_srst parameters
  parameter SR_DEST_SYNC_FF           = 4;
  parameter SR_INIT                   = 1;

// cdc_arst parameters
  parameter AR_DEST_SYNC_FF           = 4;
  parameter AR_RST_ACTIVE_HIGH        = 0;

  ///////////////////////////////////////////////////////////////////////////
  // Declare signals.
  ///////////////////////////////////////////////////////////////////////////


//Master clock
  reg                   src_clk;
  reg                   dest_clk;

// cdc_single ports
  reg                   s_src_in;
  wire                  s_dest_out;

// cdc_array_single ports
  reg  [AS_WIDTH-1:0]   as_src_in;
  wire [AS_WIDTH-1:0]   as_dest_out;

// cdc_gray ports
  reg  [GY_WIDTH-1:0]   gy_src_in_bin;
  wire [GY_WIDTH-1:0]   gy_dest_out_bin;

// cdc_handshake ports
  reg  [HS_WIDTH-1:0]   hs_src_in;
  reg                   hs_src_send;
  wire                  hs_src_rcv;
  wire [HS_WIDTH-1:0]   hs_dest_out;
  wire                  hs_dest_req;
  wire                  hs_dest_ack;

// cdc_pulse ports
  reg                   pl_src_pulse;
  reg                   pl_src_rst;
  reg                   pl_dest_rst;
  wire                  pl_dest_pulse;

// cdc_srst ports
  reg                   sr_src_rst;
  wire                  sr_dest_rst;

// cdc_arst ports
  reg                   ar_src_arst;
  wire                  ar_dest_arst;


// Generate clock
  initial
    begin
      src_clk    = 1'b0;
      dest_clk   = 1'b0;
    end

  always
    begin: srcclk_gen
      forever #(SrcClkPeriod/2) src_clk = !src_clk;
    end

  always
    begin: destclk_gen
      forever #(DestClkPeriod/2) dest_clk = !dest_clk;
    end


 assign hs_dest_ack = hs_dest_req;

 // Generate other stimulus
  initial
    begin
      s_src_in     = 1'b0;
      as_src_in    = 2'd0;
      hs_src_in    = 2'd0;
      hs_src_send  = 1'b0;
      pl_src_rst   = 1'b0;
      pl_dest_rst  = 1'b0;
      pl_src_pulse = 1'b0;

//****************************************************************************
// XPM_CDC_SINGLE
//****************************************************************************
      #(SrcClkPeriod*20);
      //  High Pulse
      @ (posedge src_clk);
      s_src_in = 1'b1;
      #(SrcClkPeriod*2);
      @ (posedge src_clk);
      s_src_in = 1'b0;
      #(SrcClkPeriod*6);

      #(SrcClkPeriod*20);

//****************************************************************************
// XPM_CDC_ARRAY_SINGLE
//****************************************************************************
      @ (posedge src_clk);
      //  Fails High Pulse
      as_src_in = 2'd3;
      #(SrcClkPeriod*2);
      @ (posedge src_clk);
      as_src_in = 2'd0;
      #(SrcClkPeriod*2);
      @ (posedge src_clk);
      as_src_in = 2'd2;
      #(SrcClkPeriod*2);
      @ (posedge src_clk);
      as_src_in = 2'd1;

      #(SrcClkPeriod*20);

//****************************************************************************
// XPM_CDC_GRAY
//****************************************************************************

      @ (posedge src_clk);
      gy_src_in_bin = 2'd0;
      #(SrcClkPeriod*2);
      @ (posedge src_clk);
      gy_src_in_bin = 2'd1;
      #(SrcClkPeriod*2);
      @ (posedge src_clk);
      gy_src_in_bin = 2'd2;
      #(SrcClkPeriod*2);
      @ (posedge src_clk);
      gy_src_in_bin = 2'd3;
      #(SrcClkPeriod*2);

      @ (posedge src_clk);
      gy_src_in_bin = 2'd2;
      #(SrcClkPeriod*2);
      @ (posedge src_clk);
      gy_src_in_bin = 2'd1;
      #(SrcClkPeriod*2);
      @ (posedge src_clk);
      gy_src_in_bin = 2'd0;
      #(SrcClkPeriod*2);

      #(SrcClkPeriod*20);

//****************************************************************************
// XPM_CDC_HANDSHAKE
//****************************************************************************

      @ (posedge src_clk);
      hs_src_in = 2'd1;
      hs_src_send = 1'b1;
      @ (posedge hs_src_rcv);
      hs_src_send = 1'b0;
      @ (negedge hs_src_rcv);
      hs_src_in = 2'd2;
      hs_src_send = 1'b1;
      @ (posedge hs_src_rcv);
      hs_src_send = 1'b0;

      #(SrcClkPeriod*20);

//****************************************************************************
// XPM_CDC_PULSE
//****************************************************************************

      // reset requirement Both resets must be asserted simultaneously for at least:
      //  ( (DEST_SYNC_FF+2)*dest_clk_period) + (2*src_clk_period).
      @ (posedge src_clk);
      pl_src_rst = 1'b1;

      @ (posedge dest_clk);
      pl_dest_rst = 1'b1;

      #( ( (PL_DEST_SYNC_FF+2)*DestClkPeriod ) + (2*SrcClkPeriod) );
      @ (posedge src_clk);
      pl_src_rst = 1'b0;

      @ (posedge dest_clk);
      pl_dest_rst = 1'b0;

      @ (posedge src_clk);
      pl_src_pulse = 1'b1;
      #(SrcClkPeriod*2);
      @ (posedge src_clk);
      pl_src_pulse = 1'b0;

      #(SrcClkPeriod*20);

//****************************************************************************
// XPM_CDC_SYNC_RST
//****************************************************************************
      sr_src_rst = 1'b0;
      @ (posedge src_clk);
      sr_src_rst = 1'b1;
      @ (posedge dest_clk);
      #(DestClkPeriod*2);
      @ (posedge src_clk);
      sr_src_rst = 1'b0;
      @ (posedge dest_clk);
      #(DestClkPeriod*2);

      #(SrcClkPeriod*20);

//****************************************************************************
// XPM_CDC_ASYNC_RST
//****************************************************************************
      ar_src_arst = AR_RST_ACTIVE_HIGH;
      #(AR_DEST_SYNC_FF * DestClkPeriod)
      ar_src_arst = !(AR_RST_ACTIVE_HIGH);

//****************************************************************************
// END
//****************************************************************************
      #(SrcClkPeriod*20);
      $stop;
    end



xpm_cdc_modules #(
//Param Declarations
  .SIM_ASSERT_CHK           (SIM_ASSERT_CHK),

// cdc_single parameters
  .S_DEST_SYNC_FF           (S_DEST_SYNC_FF),
  .S_SRC_INPUT_REG          (S_SRC_INPUT_REG),

// cdc_gray parameters
  .GY_DEST_SYNC_FF          (GY_DEST_SYNC_FF),
  .GY_REG_OUTPUT            (GY_REG_OUTPUT),
  .GY_SIM_LOSSLESS_GRAY_CHK (GY_SIM_LOSSLESS_GRAY_CHK),
  .GY_WIDTH                 (GY_WIDTH),

// cdc_handshake parameters
  .HS_DEST_EXT_HSK          (HS_DEST_EXT_HSK),
  .HS_DEST_SYNC_FF          (HS_DEST_SYNC_FF),
  .HS_SRC_SYNC_FF           (HS_SRC_SYNC_FF),
  .HS_WIDTH                 (HS_WIDTH),

// cdc_pulse parameters
  .PL_DEST_SYNC_FF          (PL_DEST_SYNC_FF),
  .PL_REG_OUTPUT            (PL_REG_OUTPUT),
  .PL_RST_USED              (PL_RST_USED),

// cdc_array_single parameters
  .AS_DEST_SYNC_FF          (AS_DEST_SYNC_FF),
  .AS_SRC_INPUT_REG         (AS_SRC_INPUT_REG),
  .AS_WIDTH                 (AS_WIDTH),

// cdc_srst parameters
  .SR_DEST_SYNC_FF          (SR_DEST_SYNC_FF),
  .SR_INIT                  (SR_INIT),

// cdc_arst parameters
  .AR_DEST_SYNC_FF          (AR_DEST_SYNC_FF),
  .AR_RST_ACTIVE_HIGH       (AR_RST_ACTIVE_HIGH)

) xpm_cdc_modules_inst (
//Port Declarations

//Master clock
  .src_clk          (src_clk),
  .dest_clk         (dest_clk),

// cdc_single ports
  .s_src_in         (s_src_in),
  .s_dest_out       (s_dest_out),

// cdc_array_single ports
  .as_src_in        (as_src_in),
  .as_dest_out      (as_dest_out),

// cdc_gray ports
  .gy_src_in_bin    (gy_src_in_bin),
  .gy_dest_out_bin  (gy_dest_out_bin),

// cdc_handshake ports
  .hs_src_in        (hs_src_in),
  .hs_src_send      (hs_src_send),
  .hs_src_rcv       (hs_src_rcv),
  .hs_dest_out      (hs_dest_out),
  .hs_dest_req      (hs_dest_req),
  .hs_dest_ack      (hs_dest_ack),

// cdc_pulse ports

  .pl_src_pulse     (pl_src_pulse),
  .pl_src_rst       (pl_src_rst),
  .pl_dest_rst      (pl_dest_rst),
  .pl_dest_pulse    (pl_dest_pulse),

// cdc_srst ports
  .sr_src_rst       (sr_src_rst),
  .sr_dest_rst      (sr_dest_rst),

// cdc_arst ports
  .ar_src_arst      (ar_src_arst),
  .ar_dest_arst     (ar_dest_arst)
);

endmodule

module xpm_cdc_modules #(

//Parameter Definitions
//Shared parameters (may change later)
  parameter SIM_ASSERT_CHK            = 1,

// cdc_single parameters
  parameter S_DEST_SYNC_FF            = 4,
  parameter S_SRC_INPUT_REG           = 1,

// cdc_gray parameters
  parameter GY_DEST_SYNC_FF           = 4,
  parameter GY_REG_OUTPUT             = 0,
  parameter GY_SIM_LOSSLESS_GRAY_CHK  = 0,
  parameter GY_WIDTH                  = 2,

// cdc_handshake parameters
  parameter HS_DEST_EXT_HSK           = 1,
  parameter HS_DEST_SYNC_FF           = 4,
  parameter HS_SRC_SYNC_FF            = 4,
  parameter HS_WIDTH                  = 1,

// cdc_pulse parameters
  parameter PL_DEST_SYNC_FF           = 4,
  parameter PL_REG_OUTPUT             = 0,
  parameter PL_RST_USED               = 1,

// cdc_array_single parameters
  parameter AS_DEST_SYNC_FF           = 4,
  parameter AS_SRC_INPUT_REG          = 1,
  parameter AS_WIDTH                  = 2,

// cdc_srst parameters
  parameter SR_DEST_SYNC_FF           = 4,
  parameter SR_INIT                   = 1,

// cdc_arst parameters
  parameter AR_DEST_SYNC_FF           = 4,
  parameter AR_RST_ACTIVE_HIGH        = 0

)(

//Port Declarations

//Master clock
  input                     src_clk,
  input                     dest_clk,

// cdc_single ports
  input                     s_src_in,
  output reg                s_dest_out,

// cdc_array_single ports
  input      [AS_WIDTH-1:0] as_src_in,
  output reg [AS_WIDTH-1:0] as_dest_out,

// cdc_gray ports
  input      [GY_WIDTH-1:0] gy_src_in_bin,
  output reg [GY_WIDTH-1:0] gy_dest_out_bin,

// cdc_handshake ports
  input      [HS_WIDTH-1:0] hs_src_in,
  input                     hs_src_send,
  output reg                hs_src_rcv,
  output reg [HS_WIDTH-1:0] hs_dest_out,
  output reg                hs_dest_req,
  input                     hs_dest_ack,

// cdc_pulse ports
  input                     pl_src_pulse,
  input                     pl_src_rst,
  input                     pl_dest_rst,
  output reg                pl_dest_pulse,

// cdc_srst ports
  input                     sr_src_rst,
  output reg                sr_dest_rst,

// cdc_arst ports
  input                     ar_src_arst,
  output reg                ar_dest_arst

);

//Instantiate cdc_single
  xpm_cdc_single #(
    .DEST_SYNC_FF          (S_DEST_SYNC_FF),
    .SIM_ASSERT_CHK        (SIM_ASSERT_CHK),
    .SRC_INPUT_REG         (S_SRC_INPUT_REG)
  ) single (
    .src_clk               (src_clk),
    .src_in                (s_src_in),
    .dest_clk              (dest_clk),
    .dest_out              (s_dest_out)
  );

//Instantiate cdc_gray
  xpm_cdc_gray #(
    .DEST_SYNC_FF          (GY_DEST_SYNC_FF),
    .REG_OUTPUT            (GY_REG_OUTPUT),
    .SIM_ASSERT_CHK        (SIM_ASSERT_CHK),
    .SIM_LOSSLESS_GRAY_CHK (GY_SIM_LOSSLESS_GRAY_CHK),
    .WIDTH                 (GY_WIDTH)
  ) gray (
    .src_clk               (src_clk),
    .src_in_bin            (gy_src_in_bin),
    .dest_clk              (dest_clk),
    .dest_out_bin          (gy_dest_out_bin)
  );

//Instantiate cdc_handshake
 xpm_cdc_handshake #(
    .DEST_EXT_HSK          (HS_DEST_EXT_HSK),
    .DEST_SYNC_FF          (HS_DEST_SYNC_FF),
    .SIM_ASSERT_CHK        (SIM_ASSERT_CHK),
    .SRC_SYNC_FF           (HS_SRC_SYNC_FF),
    .WIDTH                 (HS_WIDTH)
  ) handshake (
    .src_clk               (src_clk),
    .src_in                (hs_src_in),
    .src_send              (hs_src_send),
    .src_rcv               (hs_src_rcv),
    .dest_clk              (dest_clk),
    .dest_req              (hs_dest_req),
    .dest_ack              (hs_dest_ack),
    .dest_out              (hs_dest_out)
  );

//Instantiate cdc_pulse
  xpm_cdc_pulse #(
    .DEST_SYNC_FF          (PL_DEST_SYNC_FF),
    .REG_OUTPUT            (PL_REG_OUTPUT),
    .RST_USED              (PL_RST_USED),
    .SIM_ASSERT_CHK        (SIM_ASSERT_CHK)
  ) pulse (
    .src_clk               (src_clk),
    .src_pulse             (pl_src_pulse),
    .dest_clk              (dest_clk),
    .src_rst               (pl_src_rst),
    .dest_rst              (pl_dest_rst),
    .dest_pulse            (pl_dest_pulse)
  );

//Instantiate cdc_array_single
  xpm_cdc_array_single #(
    .DEST_SYNC_FF          (AS_DEST_SYNC_FF),
    .SIM_ASSERT_CHK        (SIM_ASSERT_CHK),
    .SRC_INPUT_REG         (AS_SRC_INPUT_REG),
    .WIDTH                 (AS_WIDTH)
  ) array (
    .src_clk               (src_clk),
    .src_in                (as_src_in),
    .dest_clk              (dest_clk),
    .dest_out              (as_dest_out)
  );


// Instantiate cdc_srst
  xpm_cdc_sync_rst #(
    .DEST_SYNC_FF          (SR_DEST_SYNC_FF),
    .INIT                  (SR_INIT),
    .SIM_ASSERT_CHK        (SIM_ASSERT_CHK)
  ) srst (
    .src_rst               (sr_src_rst),
    .dest_rst              (sr_dest_rst),
    .dest_clk              (dest_clk)
  );


// Instantiate cdc_arst
  xpm_cdc_async_rst #(
    .DEST_SYNC_FF          (AR_DEST_SYNC_FF),
    .RST_ACTIVE_HIGH       (AR_RST_ACTIVE_HIGH)
  ) arst (
    .src_arst              (ar_src_arst),
    .dest_arst             (ar_dest_arst),
    .dest_clk              (dest_clk)
  );

endmodule