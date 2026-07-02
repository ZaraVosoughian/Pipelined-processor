module MEM_WB_Reg (
    input logic clk,
    input logic reset,
    input logic stall,
    
    // Control Signals inputs
    input logic reg_wr_in,
    input logic [1:0] wb_sel_in,
    
    input logic [31:0] ReadData_in,
    input logic [31:0] ALUResult_in,
    input logic [4:0] Rd_in,
    input logic [31:0] PC_in,
    
    // Outputs
    output logic reg_wr_out,
    output logic [1:0] wb_sel_out,
    output logic [31:0] ReadData_out,
    output logic [31:0] ALUResult_out,
    output logic [4:0] Rd_out,
    output logic [31:0] PC_out
);

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            reg_wr_out <= 0; wb_sel_out <= 0;
            ReadData_out <= 0; ALUResult_out <= 0; Rd_out <= 0; PC_out <= 0;
        end
        else if (!stall) begin
            reg_wr_out <= reg_wr_in; wb_sel_out <= wb_sel_in;
            ReadData_out <= ReadData_in; ALUResult_out <= ALUResult_in; Rd_out <= Rd_in; PC_out <= PC_in;
        end
    end
endmodule
