/*
# Team ID:          6900
# Theme:            Logic Quest
# Author List:      Prabhat Kulkarni
# Filename:         pl_reg_em.v
# File Description: Execute/Memory pipeline-register wrapper around the Task 2B ex_mem_reg.
# Global variables: None
*/

module pl_reg_em (
    input  wire        clk, reset,
    input  wire [31:0] ALUResultE, WriteDataE, PCE, PCPlus4E, lAuiPCE,
    input  wire [4:0]  RdE,
    input  wire [2:0]  Funct3E,
    input  wire        RegWriteE,
    input  wire [1:0]  ResultSrcE,
    input  wire        MemWriteE,
    output wire [31:0] ALUResultM, WriteDataM, PCM, PCPlus4M, lAuiPCM,
    output wire [4:0]  RdM,
    output wire [2:0]  Funct3M,
    output wire        RegWriteM,
    output wire [1:0]  ResultSrcM,
    output wire        MemWriteM
);
    ex_mem_reg task2b_register (
        .clk(clk), .reset(reset),
        .ALUResultE(ALUResultE), .WriteDataE(WriteDataE), .PCE(PCE),
        .PCPlus4E(PCPlus4E), .lAuiPCE(lAuiPCE), .RdE(RdE), .Funct3E(Funct3E),
        .RegWriteE(RegWriteE), .ResultSrcE(ResultSrcE), .MemWriteE(MemWriteE),
        .ALUResultM(ALUResultM), .WriteDataM(WriteDataM), .PCM(PCM),
        .PCPlus4M(PCPlus4M), .lAuiPCM(lAuiPCM), .RdM(RdM), .Funct3M(Funct3M),
        .RegWriteM(RegWriteM), .ResultSrcM(ResultSrcM), .MemWriteM(MemWriteM)
    );
endmodule
