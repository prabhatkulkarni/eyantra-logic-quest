// alu.v - ALU module with corrected blocking assignments

module alu #(parameter WIDTH = 32) (
    input       [WIDTH-1:0] a, b,       // operands
    input       [2:0] alu_ctrl,         // ALU control
    output reg  [WIDTH-1:0] alu_out,    // ALU output
    output      zero                    // zero flag
);

always @(*) begin
    case (alu_ctrl)
        3'b000:  alu_out = a + b;       // ADD (changed to =)
        3'b001:  alu_out = a + ~b + 1;  // SUB (changed to =)
        3'b010:  alu_out = a & b;       // AND (changed to =)
        3'b011:  alu_out = a | b;       // OR  (changed to =)
        3'b101:  begin                   // SLT
                     if (a[31] != b[31]) alu_out = a[31] ? 0 : 1;
                     else alu_out = a < b ? 1 : 0;
                 end
        default: alu_out = 32'b0;
    endcase
end

assign zero = (alu_out == 0) ? 1'b1 : 1'b0;

endmodule