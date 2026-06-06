module spectroscopy_restoration(clk, rst_n,
                                sdata_in,
                                sdata_dump,
                                sdata_valid,
                                spdata_out,
                                spdata_dump,
                                spdata_valid);

  parameter N = 16;

  input                clk, rst_n;
  input signed [N-1:0] sdata_in;
  output               sdata_dump;
  input                sdata_valid;
  output       [N-1:0] spdata_out;
  input                spdata_dump;
  output               spdata_valid;

  // system
  wire aclk, aclken, aresetn;
  assign aclk = clk;
  assign aclken = 1;
  assign aresetn = rst_n;

  // config channel
  wire [N-1:0] s_axis_config_tdata;
  wire         s_axis_config_tvalid;
  wire         s_axis_config_tready;

  reg [N-1:0] config_data;
  reg         config_valid;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      config_data <= 0;
      config_valid <= 0;
    end
    else begin
      if (s_axis_config_tready) begin
        config_data <= 16'b00000_10_10_10_10_10_1;
        config_valid <= 1;
      end
      else begin
        config_data <= 16'b0;
        config_valid <= 1;
      end
    end

  assign s_axis_config_tdata  = config_data;
  assign s_axis_config_tvalid = config_valid;

  // slave (input) channel
  wire [2*N-1:0] s_axis_data_tdata;
  wire           s_axis_data_tvalid;
  wire           s_axis_data_tready;
  wire           s_axis_data_tlast;

  parameter IDLE = 2'b00;
  parameter WRTE = 2'b01;
  parameter WAIT = 2'b10;
  parameter LAST = 2'b11;
  parameter XXX  =  'bx;

  reg [1:0] state, next;
  reg valid, n_valid;
  reg dump, n_dump;
  reg last, n_last;
  reg signed [15:0] data, n_data;

  always @(posedge clk, negedge rst_n)
    if (!rst_n) state <= IDLE;
    else        state <= next;

  always @(*)
    next = XXX;
    case (state)
      IDLE : if (sdata_valid & s_axis_data_tready)
               next = WRITE;
             else
               next = IDLE;
      WRTE : if (!s_axis_data_tready)
               next = WAIT;
             else if (cnt == FFT_NUM - 1)
               next = LAST;
             else
               next = WRTE;
      WAIT : if (s_axis_data_tready)
               next = WRTE;
             else
               next = WAIT;
      LAST :   next = IDLE;
      default: next = XXX;
    endcase

  always @(*) begin
    n_valid = 0;
    n_dump = 0;
    n_last = 0;
    n_data = 0;
    case (state)
      IDLE : if (sdata_valid & s_axis_data_tready) begin
               n_valid = 1;
               n_dump = 1;
               n_data = sdata_in;
             end
             else ;
      WRTE : n_valid = 1;
             n_data = sdata_in;
             if (!s_axis_data_tready) begin
               n_dump = 0;
               n_last = 0;
             end
             else if (cnt == FFT_NUM - 1) begin
               n_dump = 1;
               n_last = 1;
             end
             else begin
               n_dump = 1;
               n_last = 0;
             end
      WAIT : n_valid = 1;
             n_last = 0;
             n_data = sdata_in;
             if (s_axis_data_tready) begin
               n_dump = 1;
             end
             else begin
               n_dump = 0;
             end
      LAST : ;
      default: 
    endcase
  end

  always @(posedge clk, negedge rst_n)
    if (!rst_n) begin
      valid <= 0;
      dump <= 0;
      data <= 0;
      last <= 0;
    end
    else begin
      dump <= n_dump;
      valid <= n_valid;
      last <= n_last;
      data <= n_data;
    end

  assign sdata_dump = dump;
  assign s_axis_data_tvalid = valid;
  assign s_axis_data_tlast = last;
  assign s_axis_data_tdata = {16'b0, data};

  // master (output) channel
  wire [2*N:0] m_axis_data_tdata;
  wire m_axis_data_tvalid;
  wire m_axis_data_tready;
  wire m_axis_data_tlast;






  // event
  wire event_frame_started;
  wire event_tlast_unexpected;
  wire event_tlast_missing;
  wire event_status_channel_halt;
  wire event_data_in_channel_halt;
  wire event_data_out_channel_halt;

  xfft_0 fft_8192 (
    .aclk(aclk),                                                // input wire aclk
    .aclken(aclken),                                            // input wire aclken
    .aresetn(aresetn),                                          // input wire aresetn
    .s_axis_config_tdata(s_axis_config_tdata),                  // input wire [15 : 0] s_axis_config_tdata
    .s_axis_config_tvalid(s_axis_config_tvalid),                // input wire s_axis_config_tvalid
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


  // cordic input channel
  wire           s_axis_cartesian_tvalid;
  wire [2*N-1:0] s_axis_cartesian_tdata;

  assign s_axis_cartesian_tvalid = m_axis_data_tvalid;
  assign s_axis_cartesian_tdata  = m_axis_data_tdata;

  // cordic output channel
  wire           m_axis_dout_tvalid;
  wire [2*N-1:0] m_axis_dout_tdata;

  cordic_0 u_cordic_0 (
    .aclk(aclk),                                        // input wire aclk
    .s_axis_cartesian_tvalid(s_axis_cartesian_tvalid),  // input wire s_axis_cartesian_tvalid
    .s_axis_cartesian_tdata(s_axis_cartesian_tdata),    // input wire [31 : 0] s_axis_cartesian_tdata
    .m_axis_dout_tvalid(m_axis_dout_tvalid),            // output wire m_axis_dout_tvalid
    .m_axis_dout_tdata(m_axis_dout_tdata)              // output wire [31 : 0] m_axis_dout_tdata
  );

endmodule
