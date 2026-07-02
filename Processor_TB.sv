`timescale 1ns / 1ps

module Processor_TB;
    logic clk, reset;
    
    Processor UUT (clk, reset);

    initial begin
        $dumpfile("cpu_wave.vcd"); 
        $dumpvars(0, Processor_TB); 
    end

    initial begin
        clk = 1;
        forever #1 clk = ~clk;
    end

    initial begin
        reset = 1;
        #2;
        reset = 0;
        #400;
        $stop; 
    end

    always @(posedge clk) begin
        if (!reset) begin
            if (UUT.reg_wr_WB && UUT.Rd_WB != 0) begin
                $display("Time: %4t ns | PC: %h | WriteBack: x%0d = %0d (Hex: %h)", 
                         $time, UUT.PC_Out_WB, UUT.Rd_WB, $signed(UUT.Result_WB), UUT.Result_WB);
            end

            if (UUT.PCSrc) begin
                $display("Time: %4t ns | Branch Taken! New PC Target: %h", $time, UUT.PC_In);
            end
        end
    end

endmodule
