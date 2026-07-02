module ID_EX_Reg (
    input logic clk,
    input logic reset,
    input logic flush, 
    input logic stall,
    
    // Control Signals inputs 
    input logic reg_wr_in,      
    input logic [1:0] wb_sel_in,
    input logic rd_en_in,       
    input logic wr_en_in,       
    input logic [2:0] mask_in,  
    input logic [3:0] alu_op_in,
    input logic sel_A_in,      
    input logic sel_B_in,      
    input logic [2:0] br_type_in, 
    
    // Data Inputs
    input logic [31:0] PC_in,
    input logic [31:0] RegData1_in,
    input logic [31:0] RegData2_in,
    input logic [31:0] Imm_in,
    input logic [6:0] Opcode_in, 
    input logic [4:0] Rs1_in,
    input logic [4:0] Rs2_in,
    input logic [4:0] Rd_in,
    
    // Outputs
    output logic reg_wr_out,
    output logic [1:0] wb_sel_out,
    output logic rd_en_out,
    output logic wr_en_out,
    output logic [2:0] mask_out,
    output logic [3:0] alu_op_out,
    output logic sel_A_out,
    output logic sel_B_out,
    output logic [2:0] br_type_out,
    
    output logic [31:0] PC_out,
    output logic [31:0] RegData1_out,
    output logic [31:0] RegData2_out,
    output logic [31:0] Imm_out,
    output logic [6:0] Opcode_out,
    output logic [4:0] Rs1_out,
    output logic [4:0] Rs2_out,
    output logic [4:0] Rd_out
);

    always_ff @(posedge clk or posedge reset) begin
        if (reset || flush) begin
            reg_wr_out <= 0; wb_sel_out <= 0;
            rd_en_out <= 0; wr_en_out <= 0; mask_out <= 0;
            alu_op_out <= 0; sel_A_out <= 0; sel_B_out <= 0; br_type_out <= 0;
            PC_out <= 0; RegData1_out <= 0; RegData2_out <= 0; Imm_out <= 0;
            Opcode_out <= 0; Rs1_out <= 0; Rs2_out <= 0; Rd_out <= 0;
        end
        else if (!stall) begin
            reg_wr_out <= reg_wr_in; wb_sel_out <= wb_sel_in;
            rd_en_out <= rd_en_in; wr_en_out <= wr_en_in; mask_out <= mask_in;
            alu_op_out <= alu_op_in; sel_A_out <= sel_A_in; sel_B_out <= sel_B_in; br_type_out <= br_type_in;
            PC_out <= PC_in; RegData1_out <= RegData1_in; RegData2_out <= RegData2_in; Imm_out <= Imm_in;
            Opcode_out <= Opcode_in; Rs1_out <= Rs1_in; Rs2_out <= Rs2_in; Rd_out <= Rd_in;
        end
    end
endmodule
