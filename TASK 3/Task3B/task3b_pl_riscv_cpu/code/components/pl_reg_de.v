/*
# Team ID:          6900
# Theme:            Logic Quest
# Author List:      Prabhat Kulkarni
# Filename:         pl_reg_de.v
# File Description: Decode/Execute pipeline-register wrapper around the Task 2B id_ex_reg.
# Global variables: None
*/

module pl_reg_de (
    input  wire        clk, reset, FlushE,
    input  wire [31:0] RD1D, RD2D, ImmExtD, PCD, PCPlus4D,
    input  wire [4:0]  Rs1D, Rs2D, RdD,
    input  wire [2:0]  Funct3D,
    input  wire        Opcode5D, RegWriteD,
    input  wire [1:0]  ResultSrcD,
    input  wire        MemWriteD, JumpD, BranchD,
    input  wire [3:0]  ALUControlD,
    input  wire        ALUSrcD,
    output wire [31:0] RD1E, RD2E, ImmExtE, PCE, PCPlus4E,
    output wire [4:0]  Rs1E, Rs2E, RdE,
    output wire [2:0]  Funct3E,
    output wire        Opcode5E, RegWriteE,
    output wire [1:0]  ResultSrcE,
    output wire        MemWriteE, JumpE, BranchE,
    output wire [3:0]  ALUControlE,
    output wire        ALUSrcE
);
    id_ex_reg task2b_register (
        .clk(clk), .reset(reset), .FlushE(FlushE),
        .RD1D(RD1D), .RD2D(RD2D), .ImmExtD(ImmExtD), .PCD(PCD), .PCPlus4D(PCPlus4D),
        .Rs1D(Rs1D), .Rs2D(Rs2D), .RdD(RdD), .Funct3D(Funct3D), .Opcode5D(Opcode5D),
        .RegWriteD(RegWriteD), .ResultSrcD(ResultSrcD), .MemWriteD(MemWriteD),
        .JumpD(JumpD), .BranchD(BranchD), .ALUControlD(ALUControlD), .ALUSrcD(ALUSrcD),
        .RD1E(RD1E), .RD2E(RD2E), .ImmExtE(ImmExtE), .PCE(PCE), .PCPlus4E(PCPlus4E),
        .Rs1E(Rs1E), .Rs2E(Rs2E), .RdE(RdE), .Funct3E(Funct3E), .Opcode5E(Opcode5E),
        .RegWriteE(RegWriteE), .ResultSrcE(ResultSrcE), .MemWriteE(MemWriteE),
        .JumpE(JumpE), .BranchE(BranchE), .ALUControlE(ALUControlE), .ALUSrcE(ALUSrcE)
    );
endmodule
