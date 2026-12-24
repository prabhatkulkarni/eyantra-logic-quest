/*
# Team ID:          6900
# Theme:            Logic Quest
# Author List:      Prabhat Kulkarni
# Filename:         mem_wb_reg.v
# File Description: RTL component implementing mem wb reg functionality.
# Global variables: None
*/

// mem_wb_reg.v - MEM/WB Pipeline Register

module mem_wb_reg (
    input  wire        clk, reset,
    input  wire [31:0] ALUResultM, ReadDataM, PCM, PCPlus4M, lAuiPCM, WriteDataM,
    input  wire [4:0]  RdM,
    input  wire        RegWriteM,
    input  wire [1:0]  ResultSrcM,

    output reg  [31:0] ALUResultW, ReadDataW, PCW, PCPlus4W, lAuiPCW, WriteDataW,
    output reg  [4:0]  RdW,
    output reg         RegWriteW,
    output reg  [1:0]  ResultSrcW
);

    always @(posedge clk or posedge reset) begin
        /*
        Purpose:
---
Update sequential state or registered memory contents on the active clock edge.
        */
        if (reset) begin
            ALUResultW <= 32'b0;
            ReadDataW  <= 32'b0;
            PCW        <= 32'b0;
            PCPlus4W   <= 32'b0;
            lAuiPCW    <= 32'b0;
            WriteDataW <= 32'b0;
            RdW        <= 5'b0;
            RegWriteW  <= 1'b0;
            ResultSrcW <= 2'b0;
        end else begin
            ALUResultW <= ALUResultM;
            ReadDataW  <= ReadDataM;
            PCW        <= PCM;
            PCPlus4W   <= PCPlus4M;
            lAuiPCW    <= lAuiPCM;
            WriteDataW <= WriteDataM;
            RdW        <= RdM;
            RegWriteW  <= RegWriteM;
            ResultSrcW <= ResultSrcM;
        end
    end

endmodule