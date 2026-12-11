module uart_rtl#(parameter WORD_LENGTH = 8,parameter INSTR_SIZE = 32,parameter IMEM_DEPTH = 1024, parameter IMEM_ADDR_WIDTH = $clog2(IMEM_DEPTH))(
    input logic clk,
    input logic rst,
    input logic imem_wr_en,
    input logic[WORD_LENGTH-1:0] data,
    output logic[INSTR_SIZE-1:0] imem_wr_data,
    output logic[IMEM_ADDR_WIDTH-1:0] imem_wr_address
);


typedef enum logic[1:0] {
    STATE_IDLE = 2'b00,
    STATE_START_TX = 2'b01,
    STATE_SEND_DATA = 2'b10,
    STATE_STOP_TX = 2'b11
} uart_tx_state_t;

uart_tx_state_t p_state,n_state;
       
logic[$clog2(WORD_LENGTH)-1:0] bit_count; 
logic[1:0] word_count; //When this count reaches 4, a complete instruction has been written
logic tx_line; //Initially the tx line is held high before the stop bit arrives
logic baud_en;
logic[WORD_LENGTH-1:0] instruction_word;

logic[WORD_LENGTH-1:0] instruction_data[0:5]; //Write address + instruction
_09_baud_generator BAUD_GENERATOR(.clk(clk),.rst(rst),.baud_en(baud_en));   


always_ff @(posedge clk or negedge rst) begin 
    if(!rst) begin
        p_state <= STATE_IDLE; 
    end else begin
        p_state <= n_state;
    end
end
         
//State logic for the transmitter. 
always_comb begin
    n_state = p_state;
    
    case(p_state)
        STATE_IDLE : begin
          if(imem_wr_en) begin
                n_state = STATE_START_TX;
          end 
        end
        
        STATE_START_TX : begin
            if(baud_en) begin
                n_state = STATE_SEND_DATA;
            end 
         end
         
         STATE_SEND_DATA : begin
            if(baud_en && (bit_count == WORD_LENGTH-1)) begin
                n_state= STATE_STOP_TX;    //Once the 8-bit data is transmitted completely, the transmission process ends
            end 
         end
         
         STATE_STOP_TX : begin
            if(baud_en) begin
                n_state = STATE_IDLE;    //At the next baud signal, the stop bit is received and the tx line is pulled back high
            end 
         end

         default : 
            n_state = STATE_IDLE;
    endcase
end


always_ff @(posedge clk or negedge rst) begin 
    if(!rst) begin
        bit_count <= '0;
        word_count <= '0;
        tx_line <= 1'b1;
        instruction_word <= '0;
        instruction_data <= '0'
        
    end else begin
        case(p_state)
            STATE_IDLE: begin 
              tx_line<=1'b1;
              if(imem_wr_en)
                instruction_word <= data;
              
            end
            
            STATE_START_TX: begin
                tx_line<=1'b0;
            end
            
            STATE_SEND_DATA: begin
                tx_line<=instruction_word[0];    //Load the LSB bit into the shift register

                if(baud_en && (bit_count == WORD_LENGTH-1)) begin
                    instruction_word <= instruction_word >> 1;  //Shift the last bit (MSB) out and reset the bit count
                    word_count <= word_count + 1;
                end else if(baud_en) begin
                    instruction_word <= instruction_word >> 1; //Shift the data until all the 8 bits are passed
                    bit_count <= bit_count + 1;
                end 
             end
             
             STATE_STOP_TX: begin
                tx_line<=1'b1;
                if(word_count > 0 && word_count <= 4)
                    instruction[word_count-1] <= instruction_word;
             end

             default : begin
                instruction_word <= '0;
                tx_line <= 1'b1;
                bit_count <= '0;
                word_count <= '0;
             end
        endcase
   end
end

assign imem_wr_data = {instruction[3],instruction[2],instruction[1],instruction[0]};
assign imem_wr_address = {instruction[5][1:0],instruction[4]};

endmodule
