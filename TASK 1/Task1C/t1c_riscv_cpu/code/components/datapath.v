// datapath.v - RV32I datapath supporting branches, jumps, shifts, and memory loads/stores

module datapath (
    input         clk,
    input         reset,
    input         reg_write,
    input  [1:0]  result_src,
    input         jump,          // Fixed: Connected jump control signal
    input         branch,
    input  [3:0]  alu_control,
    input         alu_src,
    input  [2:0]  imm_src,
    input  [2:0]  funct3,
    output        zero,
    output [31:0] pc,
    input  [31:0] instr,
    output [31:0] alu_result,
    output [31:0] write_data,
    input  [31:0] read_data
);

  wire [31:0] pc_next, pc_plus4, pc_target;
  wire [31:0] imm_ext;
  wire [31:0] srca, srcb;
  wire [31:0] result;
  reg         branch_condition;
  wire        pc_src;
  wire [31:0] read_data_ext;

  // PC Logic
  reset_ff #(32) pcreg (clk, reset, pc_next, pc);
  adder pcadd1 (pc, 32'd4, pc_plus4);
  adder pcadd2 (pc, imm_ext, pc_target);
  mux2 #(32) pcmux (pc_plus4, pc_target, pc_src, pc_next);

  // Register File
  reg_file rf (
      .clk(clk),
      .we3(reg_write),
      .wa3(instr[11:7]),
      .ra1(instr[19:15]),
      .ra2(instr[24:20]),
      .wd3(result),
      .rd1(srca),
      .rd2(write_data)
  );

  // Immediate Extension
  imm_extend ext (
      .instr(instr[31:7]),
      .immsrc(imm_src),
      .immext(imm_ext)
  );

  // ALU Source Mux
  mux2 #(32) srcbmux (write_data, imm_ext, alu_src, srcb);

  // ALU
  alu alu_unit (
      .a(srca),
      .b(srcb),
      .alucontrol(alu_control),
      .result(alu_result),
      .zero(zero)
  );

  // Branch Condition Evaluation (beq, bne, blt, bge, bltu, bgeu)
  always @(*) begin
      case (funct3)
          3'b000:  branch_condition = (srca == write_data);                      // BEQ
          3'b001:  branch_condition = (srca != write_data);                      // BNE
          3'b100:  branch_condition = ($signed(srca) < $signed(write_data));     // BLT
          3'b101:  branch_condition = ($signed(srca) >= $signed(write_data));    // BGE
          3'b110:  branch_condition = (srca < write_data);                       // BLTU
          3'b111:  branch_condition = (srca >= write_data);                      // BGEU
          default: branch_condition = zero;
      endcase
  end

  // PC Source combines branch condition and jump instruction
  assign pc_src = (branch & branch_condition) | jump;

  // Byte / Half-word Load Sign/Zero Extension Logic
  reg [31:0] loaded_val;
  always @(*) begin
      case (funct3)
          3'b000: loaded_val = {{24{read_data[7]}}, read_data[7:0]};     // LB
          3'b001: loaded_val = {{16{read_data[15]}}, read_data[15:0]};   // LH
          3'b010: loaded_val = read_data;                               // LW
          3'b100: loaded_val = {24'b0, read_data[7:0]};                 // LBU
          3'b101: loaded_val = {16'b0, read_data[15:0]};                // LHU
          default: loaded_val = read_data;
      endcase
  end

  // Result Selection Mux (ALU result, Loaded Data, or PC+4)
  mux3 #(32) resmux (
      .d0(alu_result),
      .d1(loaded_val),
      .d2(pc_plus4),
      .s(result_src),
      .y(result)
  );

endmodule