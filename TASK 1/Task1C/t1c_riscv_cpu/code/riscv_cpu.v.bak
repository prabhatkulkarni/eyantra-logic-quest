// riscv_cpu.v - single-cycle RISC-V CPU Processor

module riscv_cpu (
    input         clk, reset,
    output [31:0] PC,
    input  [31:0] Instr,
    output        MemWrite,
    output [31:0] Mem_WrAddr, Mem_WrData,
    input  [31:0] ReadData,
    output [31:0] Result
);

wire       zero_flag;
wire       pcsrc_signal;
wire [1:0] resultsrc_signal;
wire       alusrc_signal;
wire       regwrite_signal;
wire       jump_signal;
wire [2:0] immsrc_signal;
wire [2:0] alucontrol_signal;

controller c (
    .op(Instr[6:0]),
    .funct3(Instr[14:12]),
    .funct7b5(Instr[30]),          // was Instr[31] - wrong bit
    .Zero(zero_flag),
    .ResultSrc(resultsrc_signal),
    .MemWrite(MemWrite),           // drive the module output
    .PCSrc(pcsrc_signal),
    .ALUSrc(alusrc_signal),
    .RegWrite(regwrite_signal),
    .Jump(jump_signal),
    .ImmSrc(immsrc_signal),
    .ALUControl(alucontrol_signal)
);

datapath dp (
    .clk(clk),
    .reset(reset),
    .resultsrc(resultsrc_signal),
    .pcsrc(pcsrc_signal),
    .alusrc(alusrc_signal),
    .regwrite(regwrite_signal),
    .immsrc(immsrc_signal),
    .alucontrol(alucontrol_signal),
    .zero(zero_flag),
    .pc(PC),                       // outputs/inputs wired to the module ports
    .instr(Instr),
    .aluout(Mem_WrAddr),
    .writedata(Mem_WrData),
    .readdata(ReadData),
    .result(Result)
);

endmodule