module datapath (
    input  wire        clk,
    input  wire        reset,
    input  wire [1:0]  resultsrc,
    input  wire        pcsrc,
    input  wire        alusrc,
    input  wire        regwrite,
    input  wire [2:0]  immsrc,
    input  wire [2:0]  alucontrol,
    output wire        zero,
    output wire [31:0] pc,
    input  wire [31:0] instr,
    output wire [31:0] aluout,
    output wire [31:0] writedata,
    input  wire [31:0] readdata,
    output reg  [31:0] result
);

    wire [31:0] pcnext, pcplus4, pctarget;
    wire [31:0] immext;
    wire [31:0] srca, srcb;

    // Identify instructions internally
    wire is_jalr  = (instr[6:0] == 7'b1100111);
    wire is_auipc = (instr[6:0] == 7'b0010111);

    // PC Next Logic
    assign pcplus4 = pc + 32'd4;
    assign pctarget = is_jalr ? ((srca + immext) & 32'hFFFFFFFE) : (pc + immext);
    assign pcnext   = pcsrc ? pctarget : pcplus4;

    reset_ff #(32) pcreg (clk, reset, pcnext, pc);

    reg_file rf (clk, regwrite, instr[19:15], instr[24:20], instr[11:7], result, srca, writedata);

    imm_extend ext (instr[31:7], immsrc, immext);

    assign srcb = alusrc ? immext : writedata;
    alu alu_unit (srca, srcb, alucontrol, aluout, zero);

    // Writeback Mux
    wire [31:0] lui_auipc_val = is_auipc ? (pc + immext) : immext;

    always @(*) begin
        case (resultsrc)
            2'b00: result = aluout;
            2'b01: result = readdata;
            2'b10: result = pcplus4;
            2'b11: result = lui_auipc_val;
            default: result = 32'b0;
        endcase
    end
endmodule