module EX_MEM_Reg (
    input logic clk,
    input logic reset,
    input logic stall,
    
    // Control Signals inputs
    input logic reg_wr_in, 
    input logic [1:0] wb_sel_in,
    input logic rd_en_in, 
    input logic wr_en_in,
    input logic [2:0] mask_in,
    
    input logic [31:0] ALUResult_in,
    input logic [31:0] WriteData_in, 
    input logic [4:0] Rd_in,
    input logic [31:0] PC_in, 
    
    // Outputs
    output logic reg_wr_out,
    output logic [1:0] wb_sel_out,
    output logic rd_en_out,
    output logic wr_en_out,
    output logic [2:0] mask_out,
    
    output logic [31:0] ALUResult_out,
    output logic [31:0] WriteData_out,
    output logic [4:0] Rd_out,
    output logic [31:0] PC_out
);

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            reg_wr_out <= 0; wb_sel_out <= 0;
            rd_en_out <= 0; wr_en_out <= 0; mask_out <= 0;
            ALUResult_out <= 0; WriteData_out <= 0; Rd_out <= 0; PC_out <= 0;
        end
        else if (!stall) begin
            reg_wr_out <= reg_wr_in; wb_sel_out <= wb_sel_in;
            rd_en_out <= rd_en_in; wr_en_out <= wr_en_in; mask_out <= mask_in;
            ALUResult_out <= ALUResult_in; WriteData_out <= WriteData_in; Rd_out <= Rd_in; PC_out <= PC_in;
        end
    end
endmodule
