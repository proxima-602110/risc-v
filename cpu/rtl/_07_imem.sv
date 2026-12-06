module _07_imem#(parameter INSTR_WIDTH = 32, parameter ADDR_WIDTH = 32, parameter IMEM_SIZE = 1024)(
    input logic rst,
    input logic[ADDR_WIDTH-1:0] pc_address,
    output logic[INSTR_WIDTH-1:0] instruction
);

logic[INSTR_WIDTH-1:0] imem[0:IMEM_SIZE-1]; //4 KiB

always_comb begin
    if(!rst)
        instruction = '0;
    else if
        instruction = imem[pc_address >> 2]; //pc address is a byte address but we need instruction index
end

initial begin
    $readmemh("instructions.hex",imem);
end
endmodule