// alu_decoder.v - logic for ALU decoder

module alu_decoder (
    input            opb5,
    input [2:0]      funct3,
    input            funct7b5,
    input [1:0]      ALUOp,
    output reg [2:0] ALUControl
);

always @(*) begin
    case (ALUOp)

        // Load/store/address calculation
        2'b00: ALUControl = 3'b000; // ADD

        // Branch comparison
        2'b01: ALUControl = 3'b001; // SUB

        // R-type / I-type ALU instructions
        default: begin
            case (funct3)

                3'b000: begin
                    // ADD / ADDI / SUB
                    if (funct7b5 & opb5)
                        ALUControl = 3'b001; // SUB
                    else
                        ALUControl = 3'b000; // ADD
                end

                3'b001:
                    ALUControl = 3'b100; // SLL / SLLI

                3'b010:
                    ALUControl = 3'b101; // SLT / SLTI

                3'b011:
                    ALUControl = 3'b110; // SLTU / SLTIU

                3'b100:
                    ALUControl = 3'b111; // XOR / XORI

                3'b101: begin
                    // SRL/SRLI vs SRA/SRAI
                    if (funct7b5)
                        ALUControl = 3'b1000; // SRA
                    else
                        ALUControl = 3'b1001; // SRL
                end

                3'b110:
                    ALUControl = 3'b011; // OR / ORI

                3'b111:
                    ALUControl = 3'b010; // AND / ANDI

                default:
                    ALUControl = 3'b000;

            endcase
        end

    endcase
end

endmodule