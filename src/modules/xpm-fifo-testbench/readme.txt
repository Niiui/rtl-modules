*************************************************************************
   ____  ____ 
  /   /\/   / 
 /___/  \  /   
 \   \   \/    © Copyright 2015 Xilinx, Inc. All rights reserved.
  \   \        This file contains confidential and proprietary 
  /   /        information of Xilinx, Inc. and is protected under U.S. 
 /___/   /\    and international copyright and other intellectual 
 \   \  /  \   property laws. 
  \___\/\___\ 
 
*************************************************************************

Vendor: Xilinx 
Current readme.txt Version: 1.0.0
Date Last Modified:  23NOV2016
Date Created: 23NOV2016

Associated Filename: xpm_fifo_tb.zip
Associated Document: UG974,UG953

Supported Device(s): 7-series,ultrascale and ultrascaleplus device families
   
*************************************************************************

Disclaimer: 

      This disclaimer is not a license and does not grant any rights to 
      the materials distributed herewith. Except as otherwise provided in 
      a valid license issued to you by Xilinx, and to the maximum extent 
      permitted by applicable law: (1) THESE MATERIALS ARE MADE AVAILABLE 
      "AS IS" AND WITH ALL FAULTS, AND XILINX HEREBY DISCLAIMS ALL 
      WARRANTIES AND CONDITIONS, EXPRESS, IMPLIED, OR STATUTORY, 
      INCLUDING BUT NOT LIMITED TO WARRANTIES OF MERCHANTABILITY, 
      NON-INFRINGEMENT, OR FITNESS FOR ANY PARTICULAR PURPOSE; and 
      (2) Xilinx shall not be liable (whether in contract or tort, 
      including negligence, or under any other theory of liability) for 
      any loss or damage of any kind or nature related to, arising under 
      or in connection with these materials, including for any direct, or 
      any indirect, special, incidental, or consequential loss or damage 
      (including loss of data, profits, goodwill, or any type of loss or 
      damage suffered as a result of any action brought by a third party) 
      even if such damage or loss was reasonably foreseeable or Xilinx 
      had been advised of the possibility of the same.

Critical Applications:

      Xilinx products are not designed or intended to be fail-safe, or 
      for use in any application requiring fail-safe performance, such as 
      life-support or safety devices or systems, Class III medical 
      devices, nuclear facilities, applications related to the deployment 
      of airbags, or any other applications that could lead to death, 
      personal injury, or severe property or environmental damage 
      (individually and collectively, "Critical Applications"). Customer 
      assumes the sole risk and liability of any use of Xilinx products 
      in Critical Applications, subject only to applicable laws and 
      regulations governing limitations on product liability.

THIS COPYRIGHT NOTICE AND DISCLAIMER MUST BE RETAINED AS PART OF THIS 
FILE AT ALL TIMES.

*************************************************************************

This readme file contains these sections:

1. REVISION HISTORY
2. OVERVIEW
3. SOFTWARE TOOLS AND SYSTEM REQUIREMENTS
4. DESIGN FILE HIERARCHY
5. INSTALLATION AND OPERATING INSTRUCTIONS
6. OTHER INFORMATION (OPTIONAL)
7. SUPPORT


1. REVISION HISTORY 

            Readme  
Date        Version      Revision Description
=========================================================================
23NOV2016   1.0          Initial Xilinx release.
=========================================================================


2. OVERVIEW

This readme describes how to use the example design of XPM_FIFO. 
xpm_fifo_tb.sv is the example design top file. Edit the the parameters of 
xpm_fifo_tb module as per the configuration that needs to be exercised. 
Based on the parameter configurations, the example test bench performs 
a simple and basic write and read transactions and checks for the data 
integrity and also checks the correctness of full/empty flag assertions.


3. SOFTWARE TOOLS AND SYSTEM REQUIREMENTS

* Xilinx Vivado 2016.3 or higher
* Modelsim 10.5c or higher
* vcs L-2016.06 or higher
* ius 15.20.005 or higher

4. DESIGN FILE HIERARCHY

xpm_fifo_tb is the top level test bench file.


<For example:>
The directory structure underneath this top-level folder is described 
below:

      
\Source
 |
 +-----  \[systemverilog]
 |       xpm_fifo_tb.sv    


5. INSTALLATION AND OPERATING INSTRUCTIONS 

1) Install the Xilinx Vivado 2016.3 or later tools.
2) Add the test bench file xpm_fifo_tb.sv
3) Set the module xpm_fifo_tb as top
3) Modify the parameters of xpm_fifo_tb as required
4) Run simulation


6. OTHER INFORMATION (OPTIONAL) 


7. SUPPORT

To obtain technical support for this reference design, go to 
www.xilinx.com/support to locate answers to known issues in the Xilinx
Answers Database.  