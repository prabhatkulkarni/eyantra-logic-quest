/*
# Team ID:          6900
# Theme:            Logic Quest
# Author List:      Prabhat Kulkarni
# Filename:         riscv_cpu.v
# File Description: Pipelined RV32I processor top level integrating controller and datapath.
# Global variables: None
*/

// riscv_cpu.v - Top-level CPU Core

module riscv_cpu (
    input  wire        clk, reset,
    output wire [31:0] PC,
    input  wire [31:0] Instr,
    output wire        MemWrite,
    output wire [31:0] Mem_AddrE, Mem_WrAddr, Mem_WrData,
    input  wire [31:0] ReadData,
    output wire [31:0] Result,
    output wire [2:0]  funct3,
    output wire [31:0] PCW, ALUResultW, WriteDataW
);

    wire [31:0] InstrD;
    wire [1:0]  ResultSrc;
    wire [3:0]  ALUControl;
    wire        ALUSrc, RegWrite, MemWriteD;
    wire [2:0]  ImmSrc;
    wire        Branch, Jump;

    controller c (
        .op        (InstrD[6:0]),
        .funct3    (InstrD[14:12]),
        .funct7b5  (InstrD[30]),
        .opb5      (InstrD[5]),
        .regwrite  (RegWrite),
        .resultsrc (ResultSrc),
        .memwrite  (MemWriteD),
        .jump      (Jump),
        .branch    (Branch),
        .alucontrol(ALUControl),
        .alusrc    (ALUSrc),
        .immsrc    (ImmSrc)
    );

    datapath dp (
        .clk        (clk),
        .reset      (reset),
        .ResultSrc  (ResultSrc),
        .ALUSrc     (ALUSrc),
        .RegWrite   (RegWrite),
        .MemWrite   (MemWriteD),
        .ImmSrc     (ImmSrc),
        .ALUControl (ALUControl),
        .Branch     (Branch),
        .Jump       (Jump),
        .Jalr       (1'b0),
        .PC         (PC),
        .Instr      (Instr),
        .InstrD     (InstrD),
        .MemWriteM  (MemWrite),
        .Mem_AddrE  (Mem_AddrE),
        .Mem_WrAddr (Mem_WrAddr),
        .Mem_WrData (Mem_WrData),
        .ReadData   (ReadData),
        .Result     (Result),
        .Funct3M    (funct3),
        .PCW        (PCW),
        .ALUResultW (ALUResultW),
        .WriteDataW (WriteDataW)
    );

endmodule