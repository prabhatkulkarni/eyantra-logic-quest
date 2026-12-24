/*
# Team ID:          6900
# Theme:            Logic Quest
# Author List:      Prabhat Kulkarni
# Filename:         id_ex_reg.v
# File Description: RTL component implementing id ex reg functionality.
# Global variables: None
*/

// id_ex_reg.v - ID/EX Pipeline Register

module id_ex_reg (
    input  wire        clk, reset, FlushE,
    input  wire [31:0] RD1D, RD2D, ImmExtD, PCD, PCPlus4D,
    input  wire [4:0]  Rs1D, Rs2D, RdD,
    input  wire [2:0]  Funct3D,
    input  wire        Opcode5D,
    input  wire        RegWriteD,
    input  wire [1:0]  ResultSrcD,
    input  wire        MemWriteD, JumpD, BranchD,
    input  wire [3:0]  ALUControlD,
    input  wire        ALUSrcD,

    output reg  [31:0] RD1E, RD2E, ImmExtE, PCE, PCPlus4E,
    output reg  [4:0]  Rs1E, Rs2E, RdE,
    output reg  [2:0]  Funct3E,
    output reg         Opcode5E,
    output reg         RegWriteE,
    output reg  [1:0]  ResultSrcE,
    output reg         MemWriteE, JumpE, BranchE,
    output reg  [3:0]  ALUControlE,
    output reg         ALUSrcE
);

    always @(posedge clk or posedge reset) begin
        /*
        Purpose:
---
Update sequential state or registered memory contents on the active clock edge.
        */
        if (reset) begin
            RD1E        <= 32'b0;
            RD2E        <= 32'b0;
            ImmExtE     <= 32'b0;
            PCE         <= 32'b0;
            PCPlus4E    <= 32'b0;
            Rs1E        <= 5'b0;
            Rs2E        <= 5'b0;
            RdE         <= 5'b0;
            Funct3E     <= 3'b0;
            Opcode5E    <= 1'b0;
            RegWriteE   <= 1'b0;
            ResultSrcE  <= 2'b0;
            MemWriteE   <= 1'b0;
            JumpE       <= 1'b0;
            BranchE     <= 1'b0;
            ALUControlE <= 4'b0;
            ALUSrcE     <= 1'b0;
        end else if (FlushE) begin
            RD1E        <= 32'b0;
            RD2E        <= 32'b0;
            ImmExtE     <= 32'b0;
            PCE         <= 32'b0;
            PCPlus4E    <= 32'b0;
            Rs1E        <= 5'b0;
            Rs2E        <= 5'b0;
            RdE         <= 5'b0;
            Funct3E     <= 3'b0;
            Opcode5E    <= 1'b0;
            RegWriteE   <= 1'b0;
            ResultSrcE  <= 2'b0;
            MemWriteE   <= 1'b0;
            JumpE       <= 1'b0;
            BranchE     <= 1'b0;
            ALUControlE <= 4'b0;
            ALUSrcE     <= 1'b0;
        end else begin
            RD1E        <= RD1D;
            RD2E        <= RD2D;
            ImmExtE     <= ImmExtD;
            PCE         <= PCD;
            PCPlus4E    <= PCPlus4D;
            Rs1E        <= Rs1D;
            Rs2E        <= Rs2D;
            RdE         <= RdD;
            Funct3E     <= Funct3D;
            Opcode5E    <= Opcode5D;
            RegWriteE   <= RegWriteD;
            ResultSrcE  <= ResultSrcD;
            MemWriteE   <= MemWriteD;
            JumpE       <= JumpD;
            BranchE     <= BranchD;
            ALUControlE <= ALUControlD;
            ALUSrcE     <= ALUSrcD;
        end
    end

endmodule