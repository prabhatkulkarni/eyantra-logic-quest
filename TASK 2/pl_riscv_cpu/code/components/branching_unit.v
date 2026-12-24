// branching_unit.v - Branch comparison unit with proper signed/unsigned support

module branching_unit (
    input  wire [2:0]  funct3,
    input  wire [31:0] srca,
    input  wire [31:0] srcb,
    output reg         take_branch
);

    always @(*) begin
        case (funct3)
            3'b000:  take_branch = (srca == srcb);                      // BEQ
            3'b001:  take_branch = (srca != srcb);                      // BNE
            3'b100:  take_branch = ($signed(srca) < $signed(srcb));     // BLT (Signed)
            3'b101:  take_branch = ($signed(srca) >= $signed(srcb));    // BGE (Signed)
            3'b110:  take_branch = (srca < srcb);                       // BLTU (Unsigned)
            3'b111:  take_branch = (srca >= srcb);                      // BGEU (Unsigned)
            default: take_branch = 1'b0;
        endcase
    end

endmodule