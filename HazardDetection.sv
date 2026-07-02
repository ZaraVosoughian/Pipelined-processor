`timescale 1ns / 1ps

module HazardDetection (
    input logic [4:0] Rs1_ID,      
    input logic [4:0] Rs2_ID,      
    input logic [4:0] Rd_EX,      
    input logic [1:0] wb_sel_EX, 
    input logic PCSrc,             
    
    output logic PCWrite,          
    output logic IF_ID_Write,      
    output logic Stall_Control,   
    output logic Flush_ID,         
    output logic Flush_EX        
);

    always_comb begin
        PCWrite       = 1'b1; 
        IF_ID_Write   = 1'b1; 
        Stall_Control = 1'b0; 
        Flush_ID      = 1'b0; 
        Flush_EX      = 1'b0; 

        if (PCSrc) begin
            Flush_ID      = 1'b1; 
            Flush_EX      = 1'b1;
        end
        
        else if ((wb_sel_EX == 2'b01) && (Rd_EX != 5'b0) && 
                 ((Rd_EX == Rs1_ID) || (Rd_EX == Rs2_ID))) begin
            
            PCWrite       = 1'b0; 
            IF_ID_Write   = 1'b0; 
            Stall_Control = 1'b1; 
        end
    end

endmodule
