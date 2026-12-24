/*
# Team ID:          6900
# Theme:            Logic Quest
# Author List:      Prabhat Kulkarni
# Filename:         data_mem.v
# File Description: 512-byte data memory supporting byte, halfword, and word access.
# Global variables: None
*/

module data_mem (
    input  wire        clk,
    input  wire        MemWrite,
    input  wire [2:0]  Store,
    input  wire [31:0] addr_e,       // EX-stage address used to sample the memory read.
    input  wire [31:0] DataAdr,     // MEM-stage address used for writes and load formatting.
    input  wire [31:0] WriteData,
    output reg  [31:0] ReadData
);

    // 128 words x 4 bytes = 512 bytes, mapped from 0x02000000 to 0x020001FF.
    // The low nine address bits select a byte within this memory region.
    reg [31:0] data_ram [0:127];
    reg [31:0] read_word;

    // Port B: synchronous read. The EX-stage address is sampled at the clock edge.
    always @(posedge clk) begin
        /*
        Purpose:
---
Update sequential state or registered memory contents on the active clock edge.
        */
        read_word <= data_ram[addr_e[8:2]];
    end

    // Port A: synchronous write with byte enables implemented by part-selects.
    always @(posedge clk) begin
        /*
        Purpose:
---
Update sequential state or registered memory contents on the active clock edge.
        */
        if (MemWrite) begin
            case (Store)
                3'b000: begin // SB: store one byte.
                    case (DataAdr[1:0])
                        2'b00: data_ram[DataAdr[8:2]][7:0]   <= WriteData[7:0];
                        2'b01: data_ram[DataAdr[8:2]][15:8]  <= WriteData[7:0];
                        2'b10: data_ram[DataAdr[8:2]][23:16] <= WriteData[7:0];
                        2'b11: data_ram[DataAdr[8:2]][31:24] <= WriteData[7:0];
                    endcase
                end

                3'b001: begin // SH: store one halfword.
                    case (DataAdr[1])
                        1'b0: data_ram[DataAdr[8:2]][15:0]  <= WriteData[15:0];
                        1'b1: data_ram[DataAdr[8:2]][31:16] <= WriteData[15:0];
                    endcase
                end

                3'b010: data_ram[DataAdr[8:2]] <= WriteData; // SW
                default: ;
            endcase
        end
    end

    // Load formatting uses the registered word and the MEM-stage byte offset.
    always @(*) begin
        /*
        Purpose:
---
Compute combinational control or data outputs from the current inputs.
        */
        case (Store)
            3'b000: begin // LB: sign-extend the selected byte.
                case (DataAdr[1:0])
                    2'b00: ReadData = {{24{read_word[7]}},   read_word[7:0]};
                    2'b01: ReadData = {{24{read_word[15]}},  read_word[15:8]};
                    2'b10: ReadData = {{24{read_word[23]}},  read_word[23:16]};
                    2'b11: ReadData = {{24{read_word[31]}},  read_word[31:24]};
                endcase
            end

            3'b001: begin // LH: sign-extend the selected halfword.
                case (DataAdr[1])
                    1'b0: ReadData = {{16{read_word[15]}}, read_word[15:0]};
                    1'b1: ReadData = {{16{read_word[31]}}, read_word[31:16]};
                endcase
            end

            3'b010: ReadData = read_word; // LW

            3'b100: begin // LBU: zero-extend the selected byte.
                case (DataAdr[1:0])
                    2'b00: ReadData = {24'b0, read_word[7:0]};
                    2'b01: ReadData = {24'b0, read_word[15:8]};
                    2'b10: ReadData = {24'b0, read_word[23:16]};
                    2'b11: ReadData = {24'b0, read_word[31:24]};
                endcase
            end

            3'b101: begin // LHU: zero-extend the selected halfword.
                case (DataAdr[1])
                    1'b0: ReadData = {16'b0, read_word[15:0]};
                    1'b1: ReadData = {16'b0, read_word[31:16]};
                endcase
            end

            default: ReadData = read_word;
        endcase
    end

endmodule
