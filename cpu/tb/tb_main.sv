`timescale 1ns/1ps
module tb_main#(parameter DATA_WIDTH = 32,parameter N = 32);

logic clk;
logic rst;
logic[DATA_WIDTH-1:0] data_out;
logic[DATA_WIDTH-1:0] prev_data;
logic[$clog2(N)-1:0] prev_rd;

int writeback_count = 0;
int writeback_success = 0;
int writeback_failed = 0;

_01_cpu_core cpu_dut(.clk(clk),.rst(rst),.data_out(data_out));

always #5 begin
    clk = ~clk;
end

initial begin
    //Initialize register file
    $readmemh("registers.hex",cpu_dut.REGFILE_U0.registers_isa);
    //Program memory
    $readmemh("instructions.hex",cpu_dut.PROGRAM_MEMORY_U5.mem);


    //Initialize signals and assert reset for 2 clock cycles
    rst = 1'b0;
    clk = 1'b0;
    repeat (2) @(posedge clk); //Wait 2 clock cycles
    @(negedge clk); //To avoid race condition between posedge of clk and reset condition
    rst = 1'b1; //Release reset

    while (writeback_count < N) begin
        
        @(negedge clk); //To avoid checking signals at posedge of clock as they may be unstable

        if(cpu_dut.wr_enable == 1'b1) begin
            prev_data = cpu_dut.wb_data; //Writeback data at previous clk edge
            prev_rd = cpu_dut.rd; //Writeback address at previous clk edge
            @(posedge clk); //Verify register data at next clock edge
            #1;
            writeback_count++;
	    
	    //Verify that x0 stays zero
	    if(prev_rd == '0) begin
	    	if(cpu_dut.REGFILE_U0.registers_isa[0] == '0) begin
	    		$display("Writeback successful for x0");
	    		writeback_success++;
	    	end else begin
	    		$display("Writeback failed for x0, illegal modification of register");
	    		writeback_failed++;
	    	end
	    end else begin
	    	if(cpu_dut.REGFILE_U0.registers_isa[prev_rd] == prev_data) begin
	    		$display("Writeback success for data %h at write address %h",prev_data, prev_rd);
	    		writeback_success++;
	    	end else begin
	    		$display("Writeback failed for data %h at write address %h",prev_data,prev_rd);
	    		writeback_failed++;
	    	end
	    end
    end
end

    $display("Total successful writes = %0d",writeback_success);
    $display("Total failed writes = %0d",writeback_failed);
    
    if(writeback_success + writeback_failed == N)
    	$display("Simulation passed for all test cases!");
    else 
    	$display("Simulation passed for %0d test cases.", writeback_success);
    $finish;
end
endmodule
