module fsm_4x(clk, rst_n, rd, ds, go, ws);

  output rd, ds,
  input  go, ws, clk, rst_n);

  wire n_rd, n_ds; // next combinatorial outputs

  import fsm_pkg_b::*;
  reg [1:0] state, next;


  wire n_dump, n_ep0, n_ep1, n_ep0_1, n_ep1_1;
  wire n_load, n_winc;
  wire signed [N-1:0] n_y3, n_y2, n_y1, n_y0;
  wire [2:0] n_cnt;
  wire [2:0] n_sel;
  wire signed [N-1:0] n_xin;
  wire signed [N-1:0] n_sdata_out_fsm;
  wire signed [N-1:0] n_interp_data [0:INTERP_NUM];

  always @(posedge clk, negedge rst_n)
    if (!rst_n) state <= IDLE;
    else        state <= next;

  always begin
    next = XXX;
    case (state)
      IDLE : if (valid_pos)           next = READ;
             else                     next = IDLE;
      READ : if (ep0) begin
               if (cnt == 4)          next = INTP;
               else                   next = READ;
             end
             else                     next = INTP;
      INTP : if (done_pos) begin
               if (cnt == INTERP_NUM) next = WRTE;
               else                   next = INTP;
             end
             else                     next = INTP;
      WRTE : if (!ep1_1) begin
               if (cnt == INTERP_NUM+1) next = READ;
               else                     next = WRTE;
             end
             else begin
              if (cnt ==INTERP_NUM+2) begin
                if (wfull) next = IDLE;
                else next = WRTE;
              end
              else next = WRTE;
             end
      
      default: next = XXX;
    endcase
  end

  integer i;
  always begin
    n_dump = 0;
    n_ep0 = 0;
    n_ep1 = 0;
    n_ep0_1 = 0;
    n_ep1_1 = 0;
    n_load = 0;
    n_y3 = 0;
    n_y2 = 0;
    n_y1 = 0;
    n_y0 = 0;
    n_cnt = 0;
    n_sel = 0;
    n_xin = 0;
    n_winc = 0;
    n_sdata_out_fsm = 0;
    for (i = 0; i < INTERP_NUM + 1; i = i + 1)
      n_interp_data[i] = 0;
    case (state)
      IDLE : if (valid_pos) begin
               n_ep0 = 1;
               n_ep0_1 = 0;
               n_sel = 3'b001;
             end
             else ;
      READ : n_load = 1;
             if (ep0) begin
               n_dump = 1;
               n_y3 = sdata_in;
               n_y2 = y3;
               n_y1 = y2;
               n_y0 = y1;
               n_cnt = cnt + 1;
               if (cnt == 4) begin
                 n_dump = 0;
                 n_xin = x0 + 1;
                 n_cnt = 0;
               end
             end
             else if (ep0_1) begin
               n_sel = 3'b010;
               n_xin = x1 + 1;
               n_cnt = 0;
             end
             else if (ep1) begin
               n_ep1_1 = 1;
               n_dump = 0;
               n_sel = 3'b100;
               n_xin = x2 + 1;
             end
             else begin
               n_dump = 1;
               n_y3 = sdata_in;
               n_y2 = y3;
               n_y1 = y2;
               n_y0 = y1;
               n_xin = x1 + 1;
               n_cnt = 0;
             end
      INTP : if (done_pos) begin
               n_load = 1;
               if (cnt < INTERP_NUM-1) begin
                 n_xin = xin + 1;
               end
               else begin
                n_xin = xin;
               end
               n_interp_data[cnt+1] = y;
               if (cnt == INTERP_NUM) begin
                 n_cnt = 0;
                 if (ep0) begin
                   n_interp_data[0] = y0;
                   n_ep0 = 0;
                   n_ep0_1 = 1;
                 end
                 else if (ep0_1) begin
                   n_interp_data[0] = y1;
                   n_ep0_1 = 0;
                 end
                 else if (ep1_1) begin
                   n_interp_data[0] = y2;
                 end
                 else begin
                   n_interp_data[0] = y1;
                 end
               end
               else begin
                 n_cnt = cnt + 1;
               end
             end
             if (valid_neg) begin
               n_ep1 = 1;
             end
      WRTE : n_winc = 1;
             n_load = 1;
             if (cnt <= INTERP_NUM) begin
               n_sdata_out_fsm = interp_data[cnt];
             end
             else begin
               n_sdata_out_fsm = y3;
             end
             n_cnt = cnt + 1;
             
             if (!ep1_1) begin
               if (cnt == INTERP_NUM+1) begin
                 n_cnt = 0;
                 n_sdata_out_fsm = 0;
                 n_winc = 0;
               end
             end
             else begin
               if (cnt == INTERP_NUM+2) begin
                 n_xin = 0;
                 n_sdata_out_fsm = 0;
                 n_cnt = cnt;
                 n_ep1 = 0;
                 n_ep1_1 = 1;
                 n_load = 0;
                 if (wfull) begin
                   n_ep1_1 = 0;
                   n_winc = 0;
                 end
               end
             end
      default: n_dump = 'x;
               n_ep0 = 'x;
               n_ep1 = 'x;
               n_ep0_1 = 'x;
               n_ep1_1 = 'x;
               n_load = 'x;
               n_y3 = 'x;
               n_y2 = 'x;
               n_y1 = 'x;
               n_y0 = 'x;
               n_cnt = 'x;
               n_sel = 'x;
               n_xin = 'x;
               n_winc = 'x;
               n_sdata_out_fsm = 'x;
               for (i = 0; i < INTERP_NUM + 1; i = i + 1)
                 n_interp_data[i] = 'x;
    endcase
  end

  always @(posedge clk, negedge rst_n)
    if (!rst_n) begin
      dump_r <= 0;
      ep0 <= 0;
      ep1 <= 0;
      ep0_1 <= 0;
      ep1_1 <= 0;
      load <= 0;
      y3 <= 0;
      y2 <= 0;
      y1 <= 0;
      y0 <= 0;
      cnt <= 0;
      sel <= 0;
      xin <= 0;
      winc_r <= 0;
      sdata_out_fsm <= 0;
      for (i = 0; i < INTERP_NUM + 1; i = i + 1)
        interp_data[i] <= 0;
    end
    else begin

      dump_r <= n_dump;
      ep0 <= n_ep0;
      ep1 <= n_ep1;
      ep0_1 <= n_ep0_1;
      ep1_1 <= n_ep1_1;
      load <= n_load;
      y3 <= n_y3;
      y2 <= n_y2;
      y1 <= n_y1;
      y0 <= n_y0;
      cnt <= n_cnt;
      sel <= n_sel;
      xin <= n_xin;
      winc_r <= n_winc;
      sdata_out_fsm <= n_sdata_out_fsm;
      for (i = 0; i < INTERP_NUM + 1; i = i + 1)
        interp_data[i] <= n_interp_data[i];
    end

endmodule : fsm_4x


endmodule
