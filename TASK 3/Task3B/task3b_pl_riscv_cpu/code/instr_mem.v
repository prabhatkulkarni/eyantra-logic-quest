/*
# Team ID:          6900
# Theme:            Logic Quest
# Author List:      Prabhat Kulkarni
# Filename:         instr_mem.v
# File Description: 4 KB instruction memory initialized from the Task 3A program image.
# Global variables: None
*/

module instr_mem #(
    parameter DATA_WIDTH = 32,
    parameter MEM_SIZE   = 1024
) (
    input  wire [31:0] PC,
    output wire [DATA_WIDTH-1:0] Instr
);

    // 1024 instruction words provide the 4 KB program space required by Task 3B.
    reg [DATA_WIDTH-1:0] instr_ram [0:MEM_SIZE-1];

    initial begin
        $readmemh("program.hex", instr_ram);
    end

    // RISC-V instructions are word-aligned; PC[31:2] selects the instruction word.
    assign Instr = instr_ram[PC[11:2]];

endmodule
