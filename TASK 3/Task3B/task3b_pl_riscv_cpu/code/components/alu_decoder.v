/*
# Team ID:          6900
# Theme:            Logic Quest
# Author List:      Prabhat Kulkarni
# Filename:         alu_decoder.v
# File Description: RTL component implementing alu decoder functionality.
# Global variables: None
*/

// alu_decoder.v - 4-bit ALU decoder

module alu_decoder (
    input  wire       opb5,
    input  wire [2:0] funct3,
    input  wire       funct7b5,
    input  wire [1:0] aluop,
    output reg  [3:0] alucontrol
);

    wire RtypeSub;
    assign RtypeSub = funct7b5 & opb5;

    always @(*) begin
        /*
        Purpose:
---
Compute combinational control or data outputs from the current inputs.
        */
        case (aluop)
            2'b00: alucontrol = 4'b0000; // ADD (LW, SW, AUIPC, etc.)
            2'b01: alucontrol = 4'b0001; // SUB (BEQ, BNE, etc.)
            default: begin // R-type / I-type
                case (funct3)
                    3'b000: begin
                        if (RtypeSub)
                            alucontrol = 4'b0001; // SUB
                        else
                            alucontrol = 4'b0000; // ADD / ADDI
                    end
                    3'b001: alucontrol = 4'b0110; // SLL / SLLI
                    3'b010: alucontrol = 4'b0101; // SLT / SLTI
                    3'b011: alucontrol = 4'b0111; // SLTU / SLTIU
                    3'b100: alucontrol = 4'b0100; // XOR / XORI
                    3'b101: begin
                        if (funct7b5)
                            alucontrol = 4'b1000; // SRA / SRAI
                        else
                            alucontrol = 4'b1001; // SRL / SRLI
                    end
                    3'b110: alucontrol = 4'b0011; // OR / ORI
                    3'b111: alucontrol = 4'b0010; // AND / ANDI
                    default: alucontrol = 4'b0000;
                endcase
            end
        endcase
    end

endmodule