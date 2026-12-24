/*
# Team ID:          6900
# Theme:            Logic Quest
# Author List:      Prabhat Kulkarni
# Filename:         controller.v
# File Description: RTL component implementing controller functionality.
# Global variables: None
*/

// controller.v

module controller (
    input  wire [6:0] op,
    input  wire [2:0] funct3,
    input  wire       funct7b5,
    input  wire       opb5,
    output wire       regwrite,
    output wire [1:0] resultsrc,
    output wire       memwrite,
    output wire       jump,
    output wire       branch,
    output wire [3:0] alucontrol,
    output wire       alusrc,
    output wire [2:0] immsrc
);

    wire [1:0] aluop;

    main_decoder md (
        .opcode   (op),
        .branch   (branch),
        .jump     (jump),
        .resultsrc(resultsrc),
        .memwrite (memwrite),
        .alusrc   (alusrc),
        .immsrc   (immsrc),
        .regwrite (regwrite),
        .aluop    (aluop)
    );

    alu_decoder ad (
        .opb5      (opb5),
        .funct3    (funct3),
        .funct7b5  (funct7b5),
        .aluop     (aluop),
        .alucontrol(alucontrol)
    );

endmodule