/*
# Team ID:          6900
# Theme:            Logic Quest
# Author List:      Prabhat Kulkarni
# Filename:         reset_ff.v
# File Description: RTL component implementing reset ff functionality.
# Global variables: None
*/


// reset_ff.v - 32-bit resettable D flip-flop

module reset_ff #(parameter WIDTH = 32) (
    input       clk, rst, clr,
    input       [WIDTH-1:0] d,
    output reg  [WIDTH-1:0] q
);

initial begin
    q = 0;
end

always @(posedge clk) begin
        /*
        Purpose:
---
Update sequential state or registered memory contents on the active clock edge.
        */
    if (rst) q <= 0;
    else if (!clr) q <= d;
end

endmodule
