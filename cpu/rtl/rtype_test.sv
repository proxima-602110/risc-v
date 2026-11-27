module rtype_test#(parameter F_CLK = 27_000_000, parameter REG_COUNT = 32, parameter DATA_WIDTH = 32, parameter INSTR_COUNT = 10, parameter INSTR_WIDTH = 32)(
    input logic clk,
    input logic rst,
    output logic[DATA_WIDTH-1:0] data_out
);

//FSM States for fetch-decode and writeback
typedef enum logic {
    STATE_FETCH_DECODE = 1'b0,
    STATE_WRITEBACK = 1'b1
  } state_t;

state_t p_state, n_state;

localparam INSTR_ENTRIES = 32;
//Register file signals
logic wr_enable;
logic[DATA_WIDTH-1:0] out_1;
logic[DATA_WIDTH-1:0] out_2;

//ALU Signals
logic[DATA_WIDTH-1:0] wb_data; //Writeback data

//Decoder signals
logic[INSTR_WIDTH-1:0] instruction;
logic[3:0] alu_ctrl;
logic[$clog2(REG_COUNT)-1:0] rd;
logic[$clog2(REG_COUNT)-1:0] rs1_sel;
logic[$clog2(REG_COUNT)-1:0] rs2_sel;

_02_regfile REGFILE_U0(.clk(clk),.rs1_sel(rs1_sel),.rs2_sel(rs2_sel),.data(wb_data),.addr_dst(rd),.wr_enable(wr_enable),.out_1(out_1),.out_2(out_2));
_03_alu ALU_U1(.src_1(out_1),.src_2(out_2),.alu_ctrl(alu_ctrl),.alu_result(wb_data));
_06_decoder DECODER_U3(.instruction_data(instruction),.alu_ctrl(alu_ctrl),.rd(rd),.rs1_sel(rs1_sel),.rs2_sel(rs2_sel));


logic[INSTR_WIDTH-1:0] instructions[0:INSTR_ENTRIES-1];
logic[$clog2(INSTR_ENTRIES)-1:0] instruction_index;

initial begin
    $readmemh("instructions.hex",instructions);
end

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

always_ff @(posedge clk or negedge rst) begin
  if(!rst)
    instruction <= '0;
    instruction_index <= '0;
  else begin
    case(p_state)
      STATE_FETCH_DECODE : begin
        instruction <= instructions[instruction_index];
      end

      STATE_WRITEBACK : begin
        if(wr_enable) begin
          instruction_index <= instruction_index + 1;
        end
      end
    endcase
  end
end

assign data_out = wb_data;
endmodule