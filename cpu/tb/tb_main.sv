`timescale 1ns/1ps
module tb_main#(parameter DATA_WIDTH = 32,parameter N = 32);

logic clk;
logic rst;
logic[DATA_WIDTH-1:0] data_out;
logic[DATA_WIDTH-1:0] result_prev_clk;
logic[$clog2(N)-1:0] prev_rd;
logic[$clog2(N)-1:0] err = '0;

_07_control_unit DUT(.clk(clk),.rst(rst),.data_out(data_out));

always #5 begin
    clk = ~clk;
end

initial begin
    //Assert reset
    rst = 1'b0;
    clk = 1'b0;
    repeat (2) @(posedge clk); //Wait 1 clock cycle
    rst = 1'b1; //Release reset

    for(int cycles=0; cycles<=N; cycles++) begin
        
        @(negedge clk); //To avoid checking signals when they may be changing at the positive clock edge and let them settle

        if(DUT.wr_enable == 1'b1) begin
            result_prev_clk = DUT.wb_data;
            prev_rd = DUT.rd;
            @(posedge clk); //Verify register data at next clock edge
            #1;

            if(DUT.REGFILE_U0.registers_isa[prev_rd] == result_prev_clk) begin 
                $display("Writeback success for data %h at write address %h",result_prev_clk, DUT.rd);
                err = '0;
            end else begin
                $display("Writeback failed for data %h at write address %h",result_prev_clk, DUT.rd);
                err = err + 1;
            end
        end
    end

    $display("Total successful writes = %0d",N-err);
    $display("Total failed writes = %0d",err);
    $finish;
end
endmodule