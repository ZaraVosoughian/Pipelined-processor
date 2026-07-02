   `timescale 1ns / 1ps

module Processor (
    input logic clk,
    input logic reset
);

    logic Stall_IF, Stall_ID;
    logic [1:0] ForwardA, ForwardB;

    logic PCWrite;
    logic IF_ID_Write;
    logic Stall_Control; 
    logic Flush_ID;      
    logic Flush_EX;     

    logic dcache_wait; 
    logic global_stall;

    assign Stall_IF = ~PCWrite;      
    assign Stall_ID = ~IF_ID_Write;

    assign global_stall = dcache_wait;
    assign final_PC_Write = PCWrite && !global_stall;
    assign final_IF_ID_Stall = Stall_ID || global_stall;

    logic [31:0] PC_In, PC_Out_IF, PC_Plus4_IF;
    logic [31:0] Instr_IF;
    logic PCSrc; 
    logic [31:0] PCTarget_EX; 

    logic [31:0] PC_Out_ID, Instr_ID;
    logic [31:0] Imm_Out_ID;
    logic [31:0] ReadData1_ID, ReadData2_ID;
    logic [4:0] Rd_ID, Rs1_ID, Rs2_ID;
    logic [6:0] Opcode_ID;
    
    logic [3:0] alu_op_ID;
    logic [2:0] mask_ID, br_type_ID;
    logic reg_wr_ID, sel_A_ID, sel_B_ID, rd_en_ID, wr_en_ID;
    logic [1:0] wb_sel_ID;

    logic reg_wr_EX, sel_A_EX, sel_B_EX, rd_en_EX, wr_en_EX;
    logic [1:0] wb_sel_EX;
    logic [2:0] mask_EX, br_type_EX;
    logic [3:0] alu_op_EX;
    logic [31:0] PC_Out_EX, RegData1_EX, RegData2_EX, Imm_EX;
    logic [6:0] Opcode_EX;
    logic [4:0] Rd_EX, Rs1_EX, Rs2_EX;
    
    logic [31:0] Forwarded_SrcA, Forwarded_SrcB; 
    logic [31:0] ALUInputA, ALUInputB, ALUResult_EX;
    logic Branch_Taken_EX; 

    logic reg_wr_MEM, rd_en_MEM, wr_en_MEM;
    logic [1:0] wb_sel_MEM;
    logic [2:0] mask_MEM;
    logic [31:0] ALUResult_MEM, WriteData_MEM, ReadData_MEM;
    logic [4:0] Rd_MEM;
    logic [31:0] PC_Out_MEM;

    logic reg_wr_WB;
    logic [1:0] wb_sel_WB;
    logic [31:0] ReadData_WB, ALUResult_WB;
    logic [4:0] Rd_WB;
    logic [31:0] PC_Out_WB;
    logic [31:0] Result_WB; 

    logic [31:0] Final_PC;

    
    Mux2 PCMux (
        .A(PC_Plus4_IF),
        .B(PCTarget_EX), 
        .sel(PCSrc),
        .C(PC_In)
    );

    PC ProgramCounter (
        .clk(clk),
        .reset(reset),
        .write_enable(final_PC_Write),
        .PC_in(PC_In),
        .PC_out(PC_Out_IF)
    );

    Add4 PCAdder (
        .A(PC_Out_IF),
        .B(PC_Plus4_IF)
    );

    InstructionMemory InstrMem (
        .addr(PC_Out_IF),
        .instruction(Instr_IF)
    );

    IF_ID_Reg IF_ID (
        .clk(clk),
        .reset(reset),
        .stall(final_IF_ID_Stall),
        .flush(Flush_ID),
        .PC_in(PC_Out_IF),
        .Instr_in(Instr_IF),
        .PC_out(PC_Out_ID),
        .Instr_out(Instr_ID)
    );


    assign Opcode_ID = Instr_ID[6:0];
    assign Rd_ID     = Instr_ID[11:7];
    assign Rs1_ID    = Instr_ID[19:15];
    assign Rs2_ID    = Instr_ID[24:20];

    logic [3:0] alu_op_ID_raw;
    logic [2:0] mask_ID_raw, br_type_ID_raw;
    logic reg_wr_ID_raw, sel_A_ID_raw, sel_B_ID_raw, rd_en_ID_raw, wr_en_ID_raw;
    logic [1:0] wb_sel_ID_raw;

    Controller ControlUnit (
        .instruction(Instr_ID),
        .alu_op(alu_op_ID_raw),
        .mask(mask_ID_raw),
        .br_type(br_type_ID_raw),
        .reg_wr(reg_wr_ID_raw),
        .sel_A(sel_A_ID_raw),
        .sel_B(sel_B_ID_raw),
        .rd_en(rd_en_ID_raw),
        .wr_en(wr_en_ID_raw),
        .wb_sel(wb_sel_ID_raw)
    );


    always_comb begin
        if (Stall_Control) begin
            reg_wr_ID = 1'b0;
            wr_en_ID  = 1'b0;  
            rd_en_ID  = 1'b0; 
            br_type_ID = 3'b0; 
            alu_op_ID = 4'b0;
            mask_ID   = 3'b0;
            sel_A_ID  = 1'b0;
            sel_B_ID  = 1'b0;
            wb_sel_ID = 2'b0;
        end else begin
            reg_wr_ID = reg_wr_ID_raw;
            wr_en_ID  = wr_en_ID_raw;
            rd_en_ID  = rd_en_ID_raw;
            br_type_ID = br_type_ID_raw;
            alu_op_ID = alu_op_ID_raw;
            mask_ID   = mask_ID_raw;
            sel_A_ID  = sel_A_ID_raw;
            sel_B_ID  = sel_B_ID_raw;
            wb_sel_ID = wb_sel_ID_raw;
        end
    end

    RegisterFile RegFile (
        .clk(clk),
        .reset(reset),
        .reg_wr(reg_wr_WB), 
        .raddr1(Rs1_ID),
        .raddr2(Rs2_ID),
        .waddr(Rd_WB),      
        .wdata(Result_WB),  
        .rdata1(ReadData1_ID),
        .rdata2(ReadData2_ID)
    );

    ImmediateGenerator ImmGen (
        .instruction(Instr_ID), 
        .imm_out(Imm_Out_ID)
    );

    ID_EX_Reg ID_EX (
        .clk(clk),
        .reset(reset),
        .flush(Flush_EX),
        .stall(global_stall),
        // Control
        .reg_wr_in(reg_wr_ID), .wb_sel_in(wb_sel_ID),
        .rd_en_in(rd_en_ID), .wr_en_in(wr_en_ID), .mask_in(mask_ID),
        .alu_op_in(alu_op_ID), .sel_A_in(sel_A_ID), .sel_B_in(sel_B_ID), .br_type_in(br_type_ID),
        // Data
        .PC_in(PC_Out_ID),
        .RegData1_in(ReadData1_ID),
        .RegData2_in(ReadData2_ID),
        .Imm_in(Imm_Out_ID),
        .Opcode_in(Opcode_ID),
        .Rs1_in(Rs1_ID), .Rs2_in(Rs2_ID), .Rd_in(Rd_ID),
        // Outputs
        .reg_wr_out(reg_wr_EX), .wb_sel_out(wb_sel_EX),
        .rd_en_out(rd_en_EX), .wr_en_out(wr_en_EX), .mask_out(mask_EX),
        .alu_op_out(alu_op_EX), .sel_A_out(sel_A_EX), .sel_B_out(sel_B_EX), .br_type_out(br_type_EX),
        .PC_out(PC_Out_EX),
        .RegData1_out(RegData1_EX), .RegData2_out(RegData2_EX), .Imm_out(Imm_EX),
        .Opcode_out(Opcode_EX),
        .Rs1_out(Rs1_EX), .Rs2_out(Rs2_EX), .Rd_out(Rd_EX)
    );


    ForwardingUnit ForwardingBlock (
        .Rs1_EX(Rs1_EX),
        .Rs2_EX(Rs2_EX),
        .Rd_MEM(Rd_MEM),
        .reg_wr_MEM(reg_wr_MEM),
        .Rd_WB(Rd_WB),
        .reg_wr_WB(reg_wr_WB),
        .ForwardA(ForwardA),
        .ForwardB(ForwardB)
    );

  
    HazardDetection HazardUnit (
        .Rs1_ID(Instr_ID[19:15]), 
        .Rs2_ID(Instr_ID[24:20]),
        .Rd_EX(Rd_EX),
        .wb_sel_EX(wb_sel_EX),
        .PCSrc(PCSrc),            
        
        .PCWrite(PCWrite),
        .IF_ID_Write(IF_ID_Write),
        .Stall_Control(Stall_Control),
        .Flush_ID(Flush_ID),       
        .Flush_EX(Flush_EX)       
    );


    always_comb begin
        case (ForwardA)
            2'b00: Forwarded_SrcA = RegData1_EX;
            2'b10: Forwarded_SrcA = ALUResult_MEM; 
            2'b01: Forwarded_SrcA = Result_WB;
            default: Forwarded_SrcA = RegData1_EX;
        endcase

        case (ForwardB)
            2'b00: Forwarded_SrcB = RegData2_EX;
            2'b10: Forwarded_SrcB = ALUResult_MEM;
            2'b01: Forwarded_SrcB = Result_WB;
            default: Forwarded_SrcB = RegData2_EX;
        endcase
    end
    
   
    Mux2 Select_A_Mux (
        .A(PC_Out_EX),      
        .B(Forwarded_SrcA),  
        .sel(sel_A_EX),
        .C(ALUInputA)
    );

    
    Mux2 Select_B_Mux (
        .A(Forwarded_SrcB),  
        .B(Imm_EX),          
        .sel(sel_B_EX),
        .C(ALUInputB)
    );

    
    ALU MainALU (
        .A(ALUInputA),
        .B(ALUInputB),
        .alu_op(alu_op_EX),
        .C(ALUResult_EX)
    );

   
    assign PCTarget_EX = PC_Out_EX + Imm_EX; 

    
    BranchCondition BranchUnit (
        .rs1(Forwarded_SrcA), 
        .rs2(Forwarded_SrcB),
        .br_type(br_type_EX),
        .opcode(Opcode_EX), 
        .br_taken(Branch_Taken_EX)
    );
    
    assign PCSrc = Branch_Taken_EX;

    EX_MEM_Reg EX_MEM (
        .clk(clk),
        .reset(reset),
        .stall(global_stall),
        // Control
        .reg_wr_in(reg_wr_EX), .wb_sel_in(wb_sel_EX),
        .rd_en_in(rd_en_EX), .wr_en_in(wr_en_EX), .mask_in(mask_EX),
        // Data
        .ALUResult_in(ALUResult_EX),
        .WriteData_in(Forwarded_SrcB), 
        .Rd_in(Rd_EX),
        .PC_in(PC_Out_EX),
        // Outputs
        .reg_wr_out(reg_wr_MEM), .wb_sel_out(wb_sel_MEM),
        .rd_en_out(rd_en_MEM), .wr_en_out(wr_en_MEM), .mask_out(mask_MEM),
        .ALUResult_out(ALUResult_MEM),
        .WriteData_out(WriteData_MEM),
        .Rd_out(Rd_MEM),
        .PC_out(PC_Out_MEM)
    );


    logic [31:0] mem_addr_wire;
    logic [31:0] mem_wdata_wire;
    logic [2:0]  mem_mask_wire;
    logic        mem_wr_en_wire;
    logic        mem_rd_en_wire;
    logic [31:0] mem_rdata_wire;

    DCache #(
        .CACHE_LINES(32)
    ) DataCache (
        .clk(clk),
        .reset(reset),
    
        .addr(ALUResult_MEM),      
        .wdata(WriteData_MEM),      
        .mask(mask_MEM),            
        .mem_read(rd_en_MEM),      
        .mem_write(wr_en_MEM),     
        .rdata(ReadData_MEM),       
        .cpu_wait(dcache_wait),    
     
        .mem_addr(mem_addr_wire),
        .mem_wdata(mem_wdata_wire),
        .mem_mask(mem_mask_wire),
        .mem_wr_en(mem_wr_en_wire),
        .mem_rd_en(mem_rd_en_wire),
        .mem_rdata(mem_rdata_wire)
    );

    DataMemory MainMemory (
        .clk(clk),
        .addr(mem_addr_wire),
        .wdata(mem_wdata_wire),
        .mask(mem_mask_wire),
        .wr_en(mem_wr_en_wire),
        .rd_en(mem_rd_en_wire),
        .rdata(mem_rdata_wire)
    );

    MEM_WB_Reg MEM_WB (
        .clk(clk),
        .reset(reset),
        .stall(global_stall),
        // Control
        .reg_wr_in(reg_wr_MEM), .wb_sel_in(wb_sel_MEM),
        // Data
        .ReadData_in(ReadData_MEM),
        .ALUResult_in(ALUResult_MEM),
        .Rd_in(Rd_MEM),
        .PC_in(PC_Out_MEM),
        // Outputs
        .reg_wr_out(reg_wr_WB), .wb_sel_out(wb_sel_WB),
        .ReadData_out(ReadData_WB),
        .ALUResult_out(ALUResult_WB),
        .Rd_out(Rd_WB),
        .PC_out(PC_Out_WB)
    );

    
    assign Final_PC = PC_Out_WB + 4;

    WriteBack Write_Back (
        .A(ALUResult_WB),
        .B(ReadData_WB),
        .C(Final_PC),
        .wb_sel(wb_sel_WB),
        .wdata(Result_WB)
    );


endmodule
