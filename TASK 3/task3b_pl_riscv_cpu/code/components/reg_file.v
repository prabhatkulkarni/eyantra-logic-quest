/*
# Team ID:          6900
# Theme:            Logic Quest
# Author List:      Prabhat Kulkarni
# Filename:         reg_file.v
# File Description: RTL component implementing reg file functionality.
# Global variables: None
*/

// reg_file.v - 32-bit Register File with Internal Write-to-Read Forwarding

module reg_file (
    input  wire        clk,
    input  wire        wr_en,
    input  wire [4:0]  rd_addr1,
    input  wire [4:0]  rd_addr2,
    input  wire [4:0]  wr_addr,
    input  wire [31:0] wr_data,
    output wire [31:0] rd_data1,
    output wire [31:0] rd_data2
);

    reg [31:0] reg_file_arr [31:1]; // x0 omitted to save 32 registers

    // Internal Write-to-Read Forwarding (resolves WB -> ID write race)
    assign rd_data1 = (rd_addr1 == 5'b0) ? 32'b0 :
                      ((rd_addr1 == wr_addr) && wr_en) ? wr_data :
                      reg_file_arr[rd_addr1];

    assign rd_data2 = (rd_addr2 == 5'b0) ? 32'b0 :
                      ((rd_addr2 == wr_addr) && wr_en) ? wr_data :
                      reg_file_arr[rd_addr2];

    always @(posedge clk) begin
        /*
        Purpose:
---
Update sequential state or registered memory contents on the active clock edge.
        */
        if (wr_en && (wr_addr != 5'b0)) begin
            reg_file_arr[wr_addr] <= wr_data;
        end
    end

endmodule