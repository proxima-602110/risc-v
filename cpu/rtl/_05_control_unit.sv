module _05_control_unit#(parameter REG_COUNT = 32, 
                         parameter DATA_WIDTH = 32, 
                         parameter INSTR_WIDTH = 32,
                         parameter REG_ADDR_WIDTH = $clog2(REG_COUNT), 
                         parameter ADDR_WIDTH = 32)(
    input logic clk,
    input logic rst,
    output logic[3:0] alu_ctrl,
    output logic wr_enable, //For register file
    output logic pc_en,
    output logic imem_rd_en //For program memory  
);

//FSM States for fetch-decode and writeback
typedef enum logic {
    STATE_FETCH_DECODE = 1'b0,
    STATE_WRITEBACK = 1'b1
  } state_t;

state_t p_state, n_state;

always_ff @(posedge clk or negedge rst) begin
  if(!rst) begin
    p_state <= STATE_FETCH_DECODE;
  end else begin
    p_state <= n_state;
  end
end
    
always_comb begin
  n_state = p_state;

  case(p_state)
    STATE_FETCH_DECODE :
      n_state = STATE_WRITEBACK;
    
    STATE_WRITEBACK :
      n_state = STATE_FETCH_DECODE;

    default :
      n_state = STATE_FETCH_DECODE;
  endcase
end

assign wr_enable = (p_state == STATE_WRITEBACK);
assign pc_en = (p_state == STATE_FETCH_DECODE);
assign imem_rd_en = (p_state == STATE_FETCH_DECODE);

endmodule