/*
# Team ID:          6900
# Theme:            Logic Quest
# Author List:      Prabhat Kulkarni
# Filename:         main_decoder.v
# File Description: RTL component implementing main decoder functionality.
# Global variables: None
*/

module main_decoder (
    input  wire [6:0] opcode,
    output reg        branch,
    output reg        jump,
    output reg  [1:0] resultsrc,
    output reg        memwrite,
    output reg        alusrc,
    output reg  [2:0] immsrc,
    output reg        regwrite,
    output reg  [1:0] aluop
);
    always @(*) begin
        /*
        Purpose:
---
Compute combinational control or data outputs from the current inputs.
        */
        branch = 0; jump = 0; resultsrc = 2'b00;
        memwrite = 0; alusrc = 0; immsrc = 3'b000;
        regwrite = 0; aluop = 2'b00;

        case (opcode)
            7'b0000011: begin // LW
                regwrite = 1; alusrc = 1; resultsrc = 2'b01; immsrc = 3'b000;
            end
            7'b0100011: begin // SW
                memwrite = 1; alusrc = 1; immsrc = 3'b001;
            end
            7'b0110011: begin // R-type
                regwrite = 1; aluop = 2'b10;
            end
            7'b0010011: begin // I-type
                regwrite = 1; alusrc = 1; aluop = 2'b10; immsrc = 3'b000;
            end
            7'b1100011: begin // BEQ
                branch = 1; aluop = 2'b01; immsrc = 3'b010;
            end
            7'b1101111: begin // JAL
                jump = 1; regwrite = 1; resultsrc = 2'b10; immsrc = 3'b011;
            end
            7'b1100111: begin // JALR
                jump = 1; regwrite = 1; resultsrc = 2'b10;
                alusrc = 1; immsrc = 3'b000;
            end
            7'b0110111: begin // LUI
                regwrite = 1; resultsrc = 2'b11; immsrc = 3'b100;
            end
            7'b0010111: begin // AUIPC
                regwrite = 1; resultsrc = 2'b11; immsrc = 3'b100;
            end
            default: begin end // Unsupported opcodes keep all controls inactive.
        endcase
    end
endmodule
