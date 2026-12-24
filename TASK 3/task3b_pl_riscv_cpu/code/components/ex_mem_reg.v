/*
# Team ID:          6900
# Theme:            Logic Quest
# Author List:      Prabhat Kulkarni
# Filename:         ex_mem_reg.v
# File Description: RTL component implementing ex mem reg functionality.
# Global variables: None
*/

// ex_mem_reg.v - EX/MEM Pipeline Register

module ex_mem_reg (
    input  wire        clk, reset,
    input  wire [31:0] ALUResultE, WriteDataE, PCE, PCPlus4E, lAuiPCE,
    input  wire [4:0]  RdE,
    input  wire [2:0]  Funct3E,
    input  wire        RegWriteE,
    input  wire [1:0]  ResultSrcE,
    input  wire        MemWriteE,

    output reg  [31:0] ALUResultM, WriteDataM, PCM, PCPlus4M, lAuiPCM,
    output reg  [4:0]  RdM,
    output reg  [2:0]  Funct3M,
    output reg         RegWriteM,
    output reg  [1:0]  ResultSrcM,
    output reg         MemWriteM
);

    always @(posedge clk or posedge reset) begin
        /*
        Purpose:
---
Update sequential state or registered memory contents on the active clock edge.
        */
        if (reset) begin
            ALUResultM <= 32'b0;
            WriteDataM <= 32'b0;
            PCM        <= 32'b0;
            PCPlus4M   <= 32'b0;
            lAuiPCM    <= 32'b0;
            RdM        <= 5'b0;
            Funct3M    <= 3'b0;
            RegWriteM  <= 1'b0;
            ResultSrcM <= 2'b0;
            MemWriteM  <= 1'b0;
        end else begin
            ALUResultM <= ALUResultE;
            WriteDataM <= WriteDataE;
            PCM        <= PCE;
            PCPlus4M   <= PCPlus4E;
            lAuiPCM    <= lAuiPCE;
            RdM        <= RdE;
            Funct3M    <= Funct3E;
            RegWriteM  <= RegWriteE;
            ResultSrcM <= ResultSrcE;
            MemWriteM  <= MemWriteE;
        end
    end

endmodule