module _07_imem#(parameter INSTR_WIDTH = 32, parameter IMEM_DEPTH = 1024, parameter PC_ADDR_WIDTH = 32, parameter MEM_ADDR_WIDTH = $clog2(IMEM_DEPTH))(
    input logic clk,
    input logic rst,
    input logic[PC_ADDR_WIDTH-1:0] pc_address,      
    input logic imem_rd_en,
    input logic imem_wr_en,  
    input logic[INSTR_WIDTH-1:0] imem_wr_data,
    input logic[MEM_ADDR_WIDTH-1:0] imem_wr_address,    
    output logic[INSTR_WIDTH-1:0] instruction  
);

logic[INSTR_WIDTH-1:0] mem[0:IMEM_DEPTH-1]; //1024 locations x 32-bit bus width = 4 KiB

initial begin
    $readmemh("instructions.hex",mem);
end

//Read port logic (Asynchronous)
always_comb begin
    instruction = '0;
    if(rst && imem_rd_en)
        instruction = mem[pc_address >> 2];
end

//Write port logic (Synchronous)
always_ff @(posedge clk) begin
    if(rst && imem_wr_en)
        mem[imem_wr_address] <= imem_wr_data;
end
endmodule