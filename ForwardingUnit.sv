`timescale 1ns / 1ps

module ForwardingUnit (
    input logic [4:0] Rs1_EX,     
    input logic [4:0] Rs2_EX,     
    input logic [4:0] Rd_MEM,     
    input logic reg_wr_MEM,       
    input logic [4:0] Rd_WB,      
    input logic reg_wr_WB,       
    
    output logic [1:0] ForwardA,  
    output logic [1:0] ForwardB   
);

    always_comb begin
        ForwardA = 2'b00; // Default

        // EX Hazard 
        if (reg_wr_MEM && (Rd_MEM != 5'b0) && (Rd_MEM == Rs1_EX)) begin
            ForwardA = 2'b10;
        end
        // MEM Hazard 
        else if (reg_wr_WB && (Rd_WB != 5'b0) && (Rd_WB == Rs1_EX)) begin
            ForwardA = 2'b01;
        end


        
        ForwardB = 2'b00; // Default

        // EX Hazard
        if (reg_wr_MEM && (Rd_MEM != 5'b0) && (Rd_MEM == Rs2_EX)) begin
            ForwardB = 2'b10;
        end
        // MEM Hazard
        else if (reg_wr_WB && (Rd_WB != 5'b0) && (Rd_WB == Rs2_EX)) begin
            ForwardB = 2'b01;
        end
    end

endmodule
