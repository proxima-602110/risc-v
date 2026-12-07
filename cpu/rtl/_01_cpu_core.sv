module _01_cpu_core#(parameter REG_COUNT = 32,
                     parameter DATA_WIDTH = 32,
                     parameter INSTR_WIDTH = 32,
                     parameter ADDR_WIDTH = 32,
                     parameter REG_ADDR_WIDTH = $clog(REG_COUNT),
                     parameter PC_ADDR_WIDTH = 32,
                     parameter IMEM_DEPTH = 1024,
                     parameter MEM_ADDR_WIDTH = $clog2(IMEM_DEPTH))(

                     input logic clk,
                     input logic rst,
                     output logic[DATA_WIDTH-1:0] data_out
);

//Control unit signals
logic[3:0] alu_ctrl;
logic wr_enable;
logic pc_en;
logic imem_rd_en;

//Register file signals
logic[DATA_WIDTH-1:0] out_1;
logic[DATA_WIDTH-1:0] out_2;

//PC Signals
logic[ADDR_WIDTH-1:0] pc;

//ALU Signals
logic[DATA_WIDTH-1:0] wb_data; //Writeback data

//Instruction memory signals    
logic[INSTR_WIDTH-1:0] imem_wr_data;
logic[MEM_ADDR_WIDTH-1:0] imem_wr_address;    

//Decoder signals
logic[INSTR_WIDTH-1:0] instruction;
logic[REG_ADDR_WIDTH-1:0] rd;
logic[REG_ADDR_WIDTH-1:0] rs1_sel;
logic[REG_ADDR_WIDTH-1:0] rs2_sel;


logic[INSTR_WIDTH-1:0] instruction_reg; //Clocked instruction, to prevent incorrect instruction from being fetched and incorrect data to be written back

always_ff @(posedge clk or negedge rst) begin
    if(!rst)
        instruction_reg <= '0;
    else if(imem_rd_en)
        instruction_reg <= instruction; 
end

_02_regfile REGFILE_U0(.clk(clk),.rs1_sel(rs1_sel),.rs2_sel(rs2_sel),.data(wb_data),.addr_dst(rd),.wr_enable(wr_enable),.out_1(out_1),.out_2(out_2));
_03_alu ALU_U1(.src_1(out_1),.src_2(out_2),.alu_ctrl(alu_ctrl),.alu_result(wb_data));
_04_pc PROGRAM_COUNTER_U2(.clk(clk),.reset(rst),.pc_en(pc_en),.pc(pc));
_05_control_unit CONTROL_UNIT_U3(.clk(clk),.rst(rst),.alu_ctrl(alu_ctrl),.pc_en(pc_en),.imem_rd_en(imem_rd_en),.imem_wr_en(imem_wr_en));
_06_decoder INSTRUCTION_DECODER_U4(.instruction_data(instruction),.alu_ctrl(alu_ctrl),.rd(rd),.rs1_sel(rs1_sel),.rs2_sel(rs2_sel));
_07_imem PROGRAM_MEMORY_U5(.clk(clk),.rst(rst),.pc_address(pc),.imem_rd_en(imem_rd_en),.imem_wr_en(1'b0),.imem_wr_data(imem_wr_data),
                           .imem_wr_address(imem_wr_address),.instruction(instruction)); //To be connected via UART loader

assign data_out = wb_data;
endmodule