module _02_regfile#(parameter DATA_WIDTH = 32,
                    parameter REG_COUNT = 32)(
    input logic clk,
    input logic[$clog2(REG_COUNT)-1:0] rs1_sel,  //Source 1 address
    input logic[$clog2(REG_COUNT)-1:0] rs2_sel,  //Source 2 address
    input logic[DATA_WIDTH-1:0] data,             //Input data
    input logic[$clog2(REG_COUNT)-1:0] addr_dst, //Destination register address                             
    input logic wr_enable,                       //Write enable
    output logic[DATA_WIDTH-1:0] out_1,           //Output 1 (src_1 to alu)
    output logic[DATA_WIDTH-1:0] out_2            //Output 2 (src_2 to alu)
);

logic[DATA_WIDTH-1:0] registers_isa[0:REG_COUNT-1];

initial begin
    $readmemh("registers.hex",registers_isa);
end
//Writing into registers is a sequential process and occurs at every positive edge of the clock    
always_ff @(posedge clk) begin
   if(wr_enable && (addr_dst != '0)) //Prevents writes to register x0 
        registers_isa[addr_dst] <= data;
end

//Reading from registers is a combinational task
assign out_1 = (rs1_sel == '0) ? '0 : registers_isa[rs1_sel];
assign out_2 = (rs2_sel == '0) ? '0 : registers_isa[rs2_sel];
endmodule
