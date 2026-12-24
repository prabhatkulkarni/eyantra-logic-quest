/*
# Team ID:          6900
# Theme:            Logic Quest
# Author List:      Prabhat Kulkarni
# Filename:         imm_extend.v
# File Description: RTL component implementing imm extend functionality.
# Global variables: None
*/

module imm_extend (
    input  wire [31:7] instr,
    input  wire [2:0]  immsrc,
    output reg  [31:0] immext
);

    always @(*) begin
        /*
        Purpose:
---
Compute combinational control or data outputs from the current inputs.
        */
        case (immsrc)
            // I-type (ADDI, LW, JALR)
            3'b000: immext = {{20{instr[31]}}, instr[31:20]};
            
            // S-type (SW)
            3'b001: immext = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            
            // B-type (BEQ)
            3'b010: immext = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};
            
            // J-type (JAL)
            3'b011: immext = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0};
            
            // U-type (LUI, AUIPC)
            3'b100: immext = {instr[31:12], 12'b0};
            
            default: immext = 32'b0;
        endcase
    end

endmodule