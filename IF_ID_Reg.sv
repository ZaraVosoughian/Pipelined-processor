module IF_ID_Reg (
    input logic clk,
    input logic reset,
    input logic stall, 
    input logic flush, 
    input logic [31:0] PC_in,
    input logic [31:0] Instr_in,
    output logic [31:0] PC_out,
    output logic [31:0] Instr_out
);

    always_ff @(posedge clk or posedge reset) begin
        if (reset || flush) begin
            PC_out <= 32'b0;
            Instr_out <= 32'b0;
        end
        else if (!stall) begin
            PC_out <= PC_in;
            Instr_out <= Instr_in;
        end
    end

endmodule
