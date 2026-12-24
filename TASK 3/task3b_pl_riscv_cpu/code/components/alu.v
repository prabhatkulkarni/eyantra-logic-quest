/*
# Team ID:          6900
# Theme:            Logic Quest
# Author List:      Prabhat Kulkarni
# Filename:         alu.v
# File Description: RTL component implementing alu functionality.
# Global variables: None
*/

// alu.v - 32-bit RISC-V ALU (4-bit control)

module alu (
    input  [31:0] a, b,
    input  [3:0]  alu_ctrl,
    output reg [31:0] result,
    output        zero
);

    always @(*) begin
        /*
        Purpose:
---
Compute combinational control or data outputs from the current inputs.
        */
        case (alu_ctrl)
            4'b0000: result = a + b;                                      // ADD / ADDI
            4'b0001: result = a - b;                                      // SUB
            4'b0010: result = a & b;                                      // AND / ANDI
            4'b0011: result = a | b;                                      // OR / ORI
            4'b0100: result = a ^ b;                                      // XOR / XORI
            4'b0101: result = ($signed(a) < $signed(b)) ? 32'b1 : 32'b0;  // SLT / SLTI
            4'b0110: result = a << b[4:0];                                // SLL / SLLI
            4'b0111: result = (a < b) ? 32'b1 : 32'b0;                    // SLTU / SLTIU
            4'b1000: result = $signed(a) >>> b[4:0];                      // SRA / SRAI
            4'b1001: result = a >> b[4:0];                                // SRL / SRLI
            default: result = 32'b0;
        endcase
    end

    assign zero = (result == 32'b0);

endmodule