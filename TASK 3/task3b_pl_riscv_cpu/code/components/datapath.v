/*
# Team ID:          6900
# Theme:            Logic Quest
# Author List:      Prabhat Kulkarni
# Filename:         datapath.v
# File Description: RTL component implementing datapath functionality.
# Global variables: None
*/

// datapath.v - Pipelined RISC-V Datapath

module datapath (
    input  wire        clk, reset,
    input  wire [1:0]  ResultSrc,
    input  wire        ALUSrc, RegWrite, MemWrite,
    input  wire [2:0]  ImmSrc,
    input  wire [3:0]  ALUControl,
    input  wire        Branch, Jump, Jalr,
    output wire [31:0] PC,
    input  wire [31:0] Instr,
    output wire [31:0] InstrD,
    output wire        MemWriteM,
    output wire [31:0] Mem_AddrE, Mem_WrAddr, Mem_WrData,
    input  wire [31:0] ReadData,
    output wire [31:0] Result,
    output wire [2:0]  Funct3M,
    output wire [31:0] PCW, ALUResultW, WriteDataW
);

    // Hazard Unit Signals
    wire        StallF, StallD, FlushD, FlushE;
    wire [1:0]  ForwardAE, ForwardBE;

    // Fetch Stage
    wire [31:0] PCF, PCNextF, PCPlus4F;
    wire [31:0] PCTargetE;
    wire        PCSrcE;

    // Decode Stage
    wire [31:0] PCD, PCPlus4D;
    wire [31:0] RD1D, RD2D, ImmExtD;
    wire [4:0]  Rs1D = InstrD[19:15];
    wire [4:0]  Rs2D = InstrD[24:20];
    wire [4:0]  RdD  = InstrD[11:7];
    wire [2:0]  Funct3D = InstrD[14:12];

    // Execute Stage
    wire [31:0] RD1E, RD2E, ImmExtE, PCE, PCPlus4E;
    wire [4:0]  Rs1E, Rs2E, RdE;
    wire [2:0]  Funct3E;
    wire        Opcode5E;
    wire        RegWriteE, MemWriteE, JumpE, BranchE, ALUSrcE;
    wire [1:0]  ResultSrcE;
    wire [3:0]  ALUControlE;
    wire [31:0] SrcAE, WriteDataE, SrcBE, ALUResultE;
    wire        ZeroE, TakeBranchE;
    wire [31:0] AuiPCE, lAuiPCE, PCTargetBranchE;

    // Memory Stage
    wire [31:0] ALUResultM, WriteDataM, PCM, PCPlus4M, lAuiPCM, ResultM;
    wire [4:0]  RdM;
    wire        RegWriteM;
    wire [1:0]  ResultSrcM;

    // Writeback Stage
    wire [31:0] ALUResultW_int, ReadDataW, PCW_int, PCPlus4W, lAuiPCW, WriteDataW_int, ResultW;
    wire [4:0]  RdW;
    wire        RegWriteW;
    wire [1:0]  ResultSrcW;


    // 1. FETCH STAGE
    mux2 #(32) pcmux (PCPlus4F, PCTargetE, PCSrcE, PCNextF);
    reset_ff #(32) pcreg (clk, reset, StallF, PCNextF, PCF);
    adder pcadd4 (PCF, 32'd4, PCPlus4F);

    assign PC = PCF;

    if_id_reg reg_IF_ID (
        .clk(clk), .reset(reset),
        .StallD(StallD), .FlushD(FlushD),
        .InstrF(Instr), .PCF(PCF), .PCPlus4F(PCPlus4F),
        .InstrD(InstrD), .PCD(PCD), .PCPlus4D(PCPlus4D)
    );


    // 2. DECODE STAGE
    reg_file rf (
        .clk(clk),
        .wr_en(RegWriteW),
        .rd_addr1(Rs1D), .rd_addr2(Rs2D),
        .wr_addr(RdW), .wr_data(ResultW),
        .rd_data1(RD1D), .rd_data2(RD2D)
    );

    imm_extend ext (InstrD[31:7], ImmSrc, ImmExtD);

    pl_reg_de reg_ID_EX (
        .clk(clk), .reset(reset), .FlushE(FlushE),
        .RD1D(RD1D), .RD2D(RD2D), .ImmExtD(ImmExtD), .PCD(PCD), .PCPlus4D(PCPlus4D),
        .Rs1D(Rs1D), .Rs2D(Rs2D), .RdD(RdD), .Funct3D(Funct3D), .Opcode5D(InstrD[5]),
        .RegWriteD(RegWrite), .ResultSrcD(ResultSrc), .MemWriteD(MemWrite),
        .JumpD(Jump), .BranchD(Branch), .ALUControlD(ALUControl), .ALUSrcD(ALUSrc),
        .RD1E(RD1E), .RD2E(RD2E), .ImmExtE(ImmExtE), .PCE(PCE), .PCPlus4E(PCPlus4E),
        .Rs1E(Rs1E), .Rs2E(Rs2E), .RdE(RdE), .Funct3E(Funct3E), .Opcode5E(Opcode5E),
        .RegWriteE(RegWriteE), .ResultSrcE(ResultSrcE), .MemWriteE(MemWriteE),
        .JumpE(JumpE), .BranchE(BranchE), .ALUControlE(ALUControlE), .ALUSrcE(ALUSrcE)
    );


    // 3. EXECUTE STAGE
    assign SrcAE = (ForwardAE == 2'b10) ? ResultM :
                   (ForwardAE == 2'b01) ? ResultW : RD1E;

    assign WriteDataE = (ForwardBE == 2'b10) ? ResultM :
                        (ForwardBE == 2'b01) ? ResultW : RD2E;

    mux2 #(32) srcbmux (WriteDataE, ImmExtE, ALUSrcE, SrcBE);
    alu alu_inst (SrcAE, SrcBE, ALUControlE, ALUResultE, ZeroE);

    assign Mem_AddrE = ALUResultE; // Routed to data_mem.addr_e

    adder pcaddbranch (PCE, ImmExtE, PCTargetBranchE);
    assign PCTargetE = (JumpE && ALUSrcE) ? (ALUResultE & ~32'b1) : PCTargetBranchE;

    branching_unit bu (Funct3E, SrcAE, WriteDataE, TakeBranchE);
    assign PCSrcE = (BranchE & TakeBranchE) | JumpE;

    adder #(32) auipcadder ({ImmExtE[31:12], 12'b0}, PCE, AuiPCE);
    mux2 #(32)  lauipcmux (AuiPCE, ImmExtE, Opcode5E, lAuiPCE);

    pl_reg_em reg_EX_MEM (
        .clk(clk), .reset(reset),
        .ALUResultE(ALUResultE), .WriteDataE(WriteDataE), .PCE(PCE), .PCPlus4E(PCPlus4E), .lAuiPCE(lAuiPCE),
        .RdE(RdE), .Funct3E(Funct3E),
        .RegWriteE(RegWriteE), .ResultSrcE(ResultSrcE), .MemWriteE(MemWriteE),
        .ALUResultM(ALUResultM), .WriteDataM(WriteDataM), .PCM(PCM), .PCPlus4M(PCPlus4M), .lAuiPCM(lAuiPCM),
        .RdM(RdM), .Funct3M(Funct3M),
        .RegWriteM(RegWriteM), .ResultSrcM(ResultSrcM), .MemWriteM(MemWriteM)
    );


    // 4. MEMORY STAGE
    assign Mem_WrAddr = ALUResultM;
    assign Mem_WrData = WriteDataM;

    mux4 #(32) resultmuxM (ALUResultM, ReadData, PCPlus4M, lAuiPCM, ResultSrcM, ResultM);

    pl_reg_mw reg_MEM_WB (
        .clk(clk), .reset(reset),
        .ALUResultM(ALUResultM), .ReadDataM(ReadData), .PCM(PCM), .PCPlus4M(PCPlus4M), .lAuiPCM(lAuiPCM), .WriteDataM(WriteDataM),
        .RdM(RdM),
        .RegWriteM(RegWriteM), .ResultSrcM(ResultSrcM),
        .ALUResultW(ALUResultW_int), .ReadDataW(ReadDataW), .PCW(PCW_int), .PCPlus4W(PCPlus4W), .lAuiPCW(lAuiPCW), .WriteDataW(WriteDataW_int),
        .RdW(RdW),
        .RegWriteW(RegWriteW), .ResultSrcW(ResultSrcW)
    );


    // 5. WRITEBACK STAGE
    mux4 #(32) resultmuxW (ALUResultW_int, ReadDataW, PCPlus4W, lAuiPCW, ResultSrcW, ResultW);

    assign Result     = ResultW;
    assign PCW        = PCW_int;
    assign ALUResultW = ALUResultW_int;
    assign WriteDataW = WriteDataW_int;


    // 6. HAZARD UNIT
    hazard_unit hu (
        .Rs1E(Rs1E), .Rs2E(Rs2E),
        .RdM(RdM), .RdW(RdW),
        .RegWriteM(RegWriteM), .RegWriteW(RegWriteW),
        .Rs1D(Rs1D), .Rs2D(Rs2D), .RdE(RdE),
        .ResultSrcE0(ResultSrcE[0]),
        .PCSrcE(PCSrcE),
        .ForwardAE(ForwardAE), .ForwardBE(ForwardBE),
        .StallF(StallF), .StallD(StallD),
        .FlushD(FlushD), .FlushE(FlushE)
    );

endmodule