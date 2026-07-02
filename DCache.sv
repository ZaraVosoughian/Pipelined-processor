`timescale 1ns / 1ps

module DCache #(
    parameter CACHE_LINES = 32,
    parameter TAG_BITS = 25,  
    parameter INDEX_BITS = 5,
    parameter OFFSET_BITS = 2
)(
    input  logic clk,
    input  logic reset,
    
    input  logic [31:0] addr,     
    input  logic [31:0] wdata,     
    input  logic [2:0]  mask,      
    input  logic        mem_read,  
    input  logic        mem_write, 
    output logic [31:0] rdata,    
    output logic        cpu_wait,  

    output logic [31:0] mem_addr,
    output logic [31:0] mem_wdata,
    output logic [2:0]  mem_mask,
    output logic        mem_wr_en,
    output logic        mem_rd_en,
    input  logic [31:0] mem_rdata
);

    logic valid_bits [CACHE_LINES-1:0];
    logic [TAG_BITS-1:0] tag_array [CACHE_LINES-1:0];
    logic [31:0] data_array [CACHE_LINES-1:0];

    logic [TAG_BITS-1:0]   addr_tag;
    logic [INDEX_BITS-1:0] addr_index;
    
    assign addr_tag   = addr[31 : 32-TAG_BITS];
    assign addr_index = addr[INDEX_BITS+1 : 2];

    logic hit;
    assign hit = valid_bits[addr_index] && (tag_array[addr_index] == addr_tag);

    // (FSM)
    typedef enum {IDLE, READ_MISS} state_t;
    state_t current_state, next_state;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) current_state <= IDLE;
        else       current_state <= next_state;
    end

    always_comb begin
        // Default
        next_state = current_state;
        cpu_wait = 1'b0;
        
        mem_addr  = addr;
        mem_wdata = wdata;
        mem_mask  = mask;
        mem_wr_en = 1'b0;
        mem_rd_en = 1'b0;

        case (current_state)
            IDLE: begin
                if (mem_read) begin
                    if (hit) begin
                        cpu_wait = 1'b0; 
                    end else begin
                        cpu_wait = 1'b1;
                        mem_rd_en = 1'b1; 
                        next_state = READ_MISS;
                    end
                end 
                else if (mem_write) begin
                    cpu_wait = 1'b0; 
                    mem_wr_en = 1'b1;
                end
            end

            READ_MISS: begin
                cpu_wait = 1'b1;
                mem_rd_en = 1'b1; 
                next_state = IDLE;
            end
        endcase
    end

    always_ff @(posedge clk) begin
        if (current_state == READ_MISS) begin
            valid_bits[addr_index] <= 1'b1;
            tag_array[addr_index]  <= addr_tag;
            data_array[addr_index] <= mem_rdata;
        end
        else if (mem_write && current_state == IDLE) begin
            if (hit) begin
                valid_bits[addr_index] <= 1'b0; 
            end
        end
    end
    
    logic [31:0] raw_data;
    assign raw_data = hit ? data_array[addr_index] : mem_rdata; 

    always_comb begin
        rdata = 32'b0;
        if (mem_read) begin
             case (mask)
                3'b000: begin // LB
                    case (addr[1:0])
                        0: rdata = {{24{raw_data[7]}}, raw_data[7:0]};
                        1: rdata = {{24{raw_data[15]}}, raw_data[15:8]};
                        2: rdata = {{24{raw_data[23]}}, raw_data[23:16]};
                        3: rdata = {{24{raw_data[31]}}, raw_data[31:24]};
                    endcase
                end
                3'b001: begin // LH
                    case (addr[1])
                        0: rdata = {{16{raw_data[15]}}, raw_data[15:0]};
                        1: rdata = {{16{raw_data[31]}}, raw_data[31:16]};
                    endcase
                end
                3'b010: begin // LW
                    rdata = raw_data;
                end
                3'b100: begin // LBU
                    case (addr[1:0])
                        0: rdata = {24'b0, raw_data[7:0]};
                        1: rdata = {24'b0, raw_data[15:8]};
                        2: rdata = {24'b0, raw_data[23:16]};
                        3: rdata = {24'b0, raw_data[31:24]};
                    endcase
                end
                3'b101: begin // LHU
                    case (addr[1])
                        0: rdata = {16'b0, raw_data[15:0]};
                        1: rdata = {16'b0, raw_data[31:16]};
                    endcase
                end
                default: rdata = 0;
            endcase
        end
    end

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            for (int i=0; i<CACHE_LINES; i++) valid_bits[i] <= 0;
        end
    end

endmodule
