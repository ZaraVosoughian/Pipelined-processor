module PC (
    input logic clk,
    input logic reset,
    input logic write_enable, 
    input logic [31:0] PC_in,
    output logic [31:0] PC_out
);

    always_ff @(posedge clk) begin
        if (reset) begin
            PC_out <= 32'b0;
        end
        else if (write_enable) begin 
            PC_out <= PC_in;
        end
    end

endmodule
