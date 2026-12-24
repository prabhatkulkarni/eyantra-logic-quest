/*
# Team ID:          6900
# Theme:            Logic Quest
# Author List:      Prabhat Kulkarni
# Filename:         hazard_unit.v
# File Description: RTL component implementing hazard unit functionality.
# Global variables: None
*/

// hazard_unit.v - Hazard Detection and Forwarding Unit

module hazard_unit (
    // Forwarding inputs
    input  [4:0] Rs1E, Rs2E,
    input  [4:0] RdM, RdW,
    input        RegWriteM, RegWriteW,

    // Stall / Load-Use inputs
    input  [4:0] Rs1D, Rs2D, RdE,
    input        ResultSrcE0, // ResultSrcE[0] (High if Load instruction)

    // Control hazard input
    input        PCSrcE,      // Branch taken signal from Execute

    // Forwarding outputs
    output reg [1:0] ForwardAE, ForwardBE,

    // Stall and Flush outputs
    output       StallF, StallD,
    output       FlushD, FlushE
);

    // 1. Data Hazard Forwarding for ALU Operand A
    always @(*) begin
        /*
        Purpose:
---
Compute combinational control or data outputs from the current inputs.
        */
        if (((Rs1E == RdM) && RegWriteM) && (Rs1E != 5'b0)) begin
            ForwardAE = 2'b10; // Forward from Memory stage (ALUResultM)
        end else if (((Rs1E == RdW) && RegWriteW) && (Rs1E != 5'b0)) begin
            ForwardAE = 2'b01; // Forward from Writeback stage (ResultW)
        end else begin
            ForwardAE = 2'b00; // No forwarding
        end
    end

    // 2. Data Hazard Forwarding for ALU Operand B
    always @(*) begin
        /*
        Purpose:
---
Compute combinational control or data outputs from the current inputs.
        */
        if (((Rs2E == RdM) && RegWriteM) && (Rs2E != 5'b0)) begin
            ForwardBE = 2'b10; // Forward from Memory stage (ALUResultM)
        end else if (((Rs2E == RdW) && RegWriteW) && (Rs2E != 5'b0)) begin
            ForwardBE = 2'b01; // Forward from Writeback stage (ResultW)
        end else begin
            ForwardBE = 2'b00; // No forwarding
        end
    end

    // 3. Load-Use Hazard Detection
    wire lwStall;
    assign lwStall = ResultSrcE0 && ((Rs1D == RdE) || (Rs2D == RdE)) && (RdE != 5'b0);

    // 4. Stall & Flush Output Control Logic
    assign StallF = lwStall;
    assign StallD = lwStall;

    assign FlushD = PCSrcE;
    assign FlushE = lwStall | PCSrcE;

endmodule