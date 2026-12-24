/*
# Team ID:          6900
# Theme:            Logic Quest
# Author List:      Prabhat Kulkarni
# Filename:         if_id_reg.v
# File Description: RTL component implementing if id reg functionality.
# Global variables: None
*/

// if_id_reg.v - IF/ID Pipeline Register

module if_id_reg (
    input  wire        clk, reset,
    input  wire        StallD, FlushD,
    input  wire [31:0] InstrF, PCF, PCPlus4F,
    output reg  [31:0] InstrD, PCD, PCPlus4D
);

    always @(posedge clk or posedge reset) begin
        /*
        Purpose:
---
Update sequential state or registered memory contents on the active clock edge.
        */
        if (reset) begin
            InstrD   <= 32'b0;
            PCD      <= 32'b0;
            PCPlus4D <= 32'b0;
        end else if (FlushD) begin
            InstrD   <= 32'b0;
            PCD      <= 32'b0;
            PCPlus4D <= 32'b0;
        end else if (!StallD) begin
            InstrD   <= InstrF;
            PCD      <= PCF;
            PCPlus4D <= PCPlus4F;
        end
    end

endmodule