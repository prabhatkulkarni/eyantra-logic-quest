// instr_mem.v - Instruction Memory

module instr_mem (
    input  wire [31:0] PC,
    output wire [31:0] Instr
);

    reg [31:0] RAM [511:0];

    initial begin
        $readmemh("rv32i_test.hex", RAM);
    end

    assign Instr = RAM[PC[31:2]];

endmodule