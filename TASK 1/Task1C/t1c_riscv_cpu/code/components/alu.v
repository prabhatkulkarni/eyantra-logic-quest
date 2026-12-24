// alu.v - RV32I ALU

module alu #(parameter WIDTH = 32) (
    input       [WIDTH-1:0] a,
    input       [WIDTH-1:0] b,
    input       [2:0]        alu_ctrl,
    output reg  [WIDTH-1:0] alu_out,
    output                  zero
);

always @(*) begin
    case (alu_ctrl)

        3'b000: alu_out = a + b;                         // ADD

        3'b001: alu_out = a - b;                         // SUB

        3'b010: alu_out = a & b;                         // AND

        3'b011: alu_out = a | b;                         // OR

        3'b100: alu_out = a << b[4:0];                   // SLL

        3'b101: begin                                    // SLT
            if (a[31] != b[31])
                alu_out = a[31] ? 32'd1 : 32'd0;
            else
                alu_out = (a < b) ? 32'd1 : 32'd0;
        end

        3'b110: alu_out = (a < b) ? 32'd1 : 32'd0;       // SLTU

        3'b111: alu_out = a ^ b;                         // XOR

        default: alu_out = 32'b0;

    endcase
end

assign zero = (alu_out == 32'b0);

endmodule