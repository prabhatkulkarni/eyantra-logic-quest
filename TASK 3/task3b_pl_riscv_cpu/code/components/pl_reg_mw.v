/*
# Team ID:          6900
# Theme:            Logic Quest
# Author List:      Prabhat Kulkarni
# Filename:         pl_reg_mw.v
# File Description: Memory/Writeback pipeline-register wrapper around the Task 2B mem_wb_reg.
# Global variables: None
*/

module pl_reg_mw (
    input  wire        clk, reset,
    input  wire [31:0] ALUResultM, ReadDataM, PCM, PCPlus4M, lAuiPCM, WriteDataM,
    input  wire [4:0]  RdM,
    input  wire        RegWriteM,
    input  wire [1:0]  ResultSrcM,
    output wire [31:0] ALUResultW, ReadDataW, PCW, PCPlus4W, lAuiPCW, WriteDataW,
    output wire [4:0]  RdW,
    output wire        RegWriteW,
    output wire [1:0]  ResultSrcW
);
    mem_wb_reg task2b_register (
        .clk(clk), .reset(reset),
        .ALUResultM(ALUResultM), .ReadDataM(ReadDataM), .PCM(PCM),
        .PCPlus4M(PCPlus4M), .lAuiPCM(lAuiPCM), .WriteDataM(WriteDataM),
        .RdM(RdM), .RegWriteM(RegWriteM), .ResultSrcM(ResultSrcM),
        .ALUResultW(ALUResultW), .ReadDataW(ReadDataW), .PCW(PCW),
        .PCPlus4W(PCPlus4W), .lAuiPCW(lAuiPCW), .WriteDataW(WriteDataW),
        .RdW(RdW), .RegWriteW(RegWriteW), .ResultSrcW(ResultSrcW)
    );
endmodule
