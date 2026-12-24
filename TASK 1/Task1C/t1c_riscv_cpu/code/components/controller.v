// controller.v - Top-level control unit for RISC-V single-cycle processor

module controller (
    input  [6:0] op,
    input  [2:0] funct3,
    input        funct7b5,
    input        zero,
    output       regwrite,
    output [1:0] resultsrc,
    output       jump,
    output       branch,
    output [3:0] alucontrol,
    output       alusrc,
    output [2:0] immsrc,
    output       memwrite
);

  wire [1:0] aluop;

  // Instantiate Main Decoder using standard positional mapping
  main_decoder md (
      op,
      regwrite,
      resultsrc,
      memwrite,
      branch,
      alusrc,
      immsrc,
      jump,
      aluop
  );

  // Instantiate ALU Decoder using standard positional mapping
  alu_decoder ad (
      op[5],
      funct3,
      funct7b5,
      aluop,
      alucontrol
  );

endmodule