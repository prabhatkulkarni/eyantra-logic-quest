// main_decoder.v - Main control decoder for RV32I processor

module main_decoder (
    input  [6:0] op,
    output reg   regwrite,
    output reg [1:0] resultsrc,
    output reg   memwrite,
    output reg   branch,
    output reg   alusrc,
    output reg [2:0] immsrc,
    output reg   jump,
    output reg [1:0] aluop
);

always @(*) begin
    case(op)
        7'b0000011: // Load (lw, lb, lbu, lh, lhu)
            begin regwrite = 1'b1; resultsrc = 2'b01; memwrite = 1'b0; branch = 1'b0; alusrc = 1'b1; immsrc = 3'b000; jump = 1'b0; aluop = 2'b00; end
        7'b0100011: // Store (sw, sb, sh)
            begin regwrite = 1'b0; resultsrc = 2'b00; memwrite = 1'b1; branch = 1'b0; alusrc = 1'b1; immsrc = 3'b001; jump = 1'b0; aluop = 2'b00; end
        7'b0110011: // R-type (add, sub, sll, slt, xor, srl, sra, or, and)
            begin regwrite = 1'b1; resultsrc = 2'b00; memwrite = 1'b0; branch = 1'b0; alusrc = 1'b0; immsrc = 3'bxxx; jump = 1'b0; aluop = 2'b10; end
        7'b0010011: // I-type ALU (addi, slti, xori, ori, andi, slli, srli, srai)
            begin regwrite = 1'b1; resultsrc = 2'b00; memwrite = 1'b0; branch = 1'b0; alusrc = 1'b1; immsrc = 3'b000; jump = 1'b0; aluop = 2'b10; end
        7'b1100011: // B-type (beq, bne, blt, bge, bltu, bgeu)
            begin regwrite = 1'b0; resultsrc = 2'b00; memwrite = 1'b0; branch = 1'b1; alusrc = 1'b0; immsrc = 3'b010; jump = 1'b0; aluop = 2'b01; end
        7'b0110111: // LUI (Load Upper Immediate)
            begin regwrite = 1'b1; resultsrc = 2'b00; memwrite = 1'b0; branch = 1'b0; alusrc = 1'b1; immsrc = 3'b100; jump = 1'b0; aluop = 2'b00; end
        7'b0010111: // AUIPC
            begin regwrite = 1'b1; resultsrc = 2'b00; memwrite = 1'b0; branch = 1'b0; alusrc = 1'b1; immsrc = 3'b100; jump = 1'b0; aluop = 2'b00; end
        7'b1101111: // JAL
            begin regwrite = 1'b1; resultsrc = 2'b10; memwrite = 1'b0; branch = 1'b0; alusrc = 1'b0; immsrc = 3'b011; jump = 1'b1; aluop = 2'b00; end
        default: 
            begin regwrite = 1'b0; resultsrc = 2'b00; memwrite = 1'b0; branch = 1'b0; alusrc = 1'b0; immsrc = 3'b000; jump = 1'b0; aluop = 2'b00; end
    endcase
end

endmodule