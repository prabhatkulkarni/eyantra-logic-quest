// riscv_cpu.v - Single-cycle RISC-V processor core

module riscv_cpu (
    input         clk,
    input         reset,
    output [31:0] pc,
    input  [31:0] instr,
    output        mem_write,
    output [31:0] data_adr,
    output [31:0] write_data,
    input  [31:0] read_data,
    output [31:0] result
);

wire         reg_write;
wire [1:0]   result_src;
wire         jump;
wire         branch;
wire [3:0]   alu_control;
wire         alu_src;
wire [2:0]   imm_src;
wire [2:0]   funct3;
wire         zero;

assign funct3 = instr[14:12];

// Instantiate Controller using standard positional mapping matching controller.v
controller c (
    instr[6:0],    // op
    funct3,        // funct3
    instr[30],     // funct7b5
    zero,          // zero
    reg_write,     // regwrite
    result_src,    // resultsrc
    jump,          // jump
    branch,        // branch
    alu_control,   // alucontrol
    alu_src,       // alusrc
    imm_src,       // immsrc
    mem_write      // memwrite
);

// Instantiate Datapath using named mapping
datapath dp (
    .clk(clk),
    .reset(reset),
    .reg_write(reg_write),
    .result_src(result_src),
    .jump(jump),         // Passed correctly here
    .branch(branch),
    .alu_control(alu_control),
    .alu_src(alu_src),
    .imm_src(imm_src),
    .funct3(funct3),
    .zero(zero),
    .pc(pc),
    .instr(instr),
    .alu_result(data_adr),
    .write_data(write_data),
    .read_data(read_data)
);
endmodule