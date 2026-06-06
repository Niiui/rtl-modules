//Divide by 3 clock using FSM//
module clk_3(clk,rst,clk_3);
  input clk,rst;
  output reg clk_3;
  reg[1:0] p_state_1,n_state_1,p_state_2,n_state_2;
  reg clk_1,clk_2;
  parameter s0=2'b00,s1=2'b01,s2=2'b10;
  
  //------Memory block for clk_1---------//
  
  always@(posedge clk)
    begin
      if(!rst)
        p_state_1 <= s0;
      else
        p_state_1 <= n_state_1;
    end
  //--------define next state block for clk_1--------//
  
  always@(p_state_1)
    begin
      case(p_state_1)
        s0 : n_state_1 = s1;
        s1 : n_state_1 = s2;
        s2 : n_state_1 = s0;
        default : n_state_1 = s0;
      endcase
    end
  //------output block for clk_1------------//
  
  always@(p_state_1)
    begin
      case(p_state_1)
        s0 : clk_1 = 1;
        s1 : clk_1 = 0;
        s2 : clk_1 = 0;
        default: clk_1 = 0;
      endcase
    end
  //------Memory block for clk_2---------//
  always@(posedge clk)
    begin
      if(!rst)
        p_state_2 <= s0;
      else
        p_state_2 <= n_state_2;
      end
    //---------Next state block clk_2--------//
        always@(p_state_2)
          begin
            case(p_state_2)
              s0 : n_state_2 = s1;
              s1 : n_state_2 = s2;
              s2 : n_state_2 = s0;
              default : n_state_2 = s0;
            endcase
          end
      //------output block for clk_2------------//
      always@(p_state_2)
        begin
          case(p_state_2)
            s0 : clk_2 = 1;
            s1 : clk_2 = 0;
            s2 : clk_2 = 0;
            default : clk_2=0;
          endcase
        // combining clk_1 and clk_2
          assign clk_3 = clk_1 | clk_2;
          
        end
      endmodule
