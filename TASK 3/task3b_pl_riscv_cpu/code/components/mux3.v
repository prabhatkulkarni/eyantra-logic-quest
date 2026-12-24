/*
# Team ID:          6900
# Theme:            Logic Quest
# Author List:      Prabhat Kulkarni
# Filename:         mux3.v
# File Description: RTL component implementing mux3 functionality.
# Global variables: None
*/

// mux3.v - 3-to-1 Multiplexer

module mux3 #(parameter WIDTH = 32) (
    input  wire [WIDTH-1:0] d0, d1, d2,
    input  wire [1:0]       s,
    output wire [WIDTH-1:0] y
);

    assign y = (s == 2'b00) ? d0 :
               (s == 2'b01) ? d1 : d2;

endmodule
