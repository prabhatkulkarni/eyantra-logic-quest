// data_mem.v - Dual-Address Data Memory (Infers 1 M9K Block RAM)

module data_mem (
    input  wire        clk,
    input  wire        MemWrite,
    input  wire [2:0]  Store,
    input  wire [31:0] addr_e,    // EX-stage address (ALUResultE) for M9K read clock sampling
    input  wire [31:0] DataAdr,   // MEM-stage address (ALUResultM) for writes & byte formatting
    input  wire [31:0] WriteData, // MEM-stage write data
    output reg  [31:0] ReadData
);

    reg [31:0] RAM [63:0];
    reg [31:0] word;

    // Port B: Registered Read Address (samples addr_e on posedge clk -> Infers M9K Block RAM)
    always @(posedge clk) begin
        word <= RAM[addr_e[7:2]];
    end

    // Port A: Registered Write (samples DataAdr on posedge clk when MemWrite is high)
    always @(posedge clk) begin
        if (MemWrite) begin
            case (Store)
                3'b000: begin // SB
                    case (DataAdr[1:0])
                        2'b00: RAM[DataAdr[7:2]][7:0]   <= WriteData[7:0];
                        2'b01: RAM[DataAdr[7:2]][15:8]  <= WriteData[7:0];
                        2'b10: RAM[DataAdr[7:2]][23:16] <= WriteData[7:0];
                        2'b11: RAM[DataAdr[7:2]][31:24] <= WriteData[7:0];
                    endcase
                end
                3'b001: begin // SH
                    case (DataAdr[1])
                        1'b0: RAM[DataAdr[7:2]][15:0]  <= WriteData[15:0];
                        1'b1: RAM[DataAdr[7:2]][31:16] <= WriteData[15:0];
                    endcase
                end
                3'b010: RAM[DataAdr[7:2]] <= WriteData; // SW
                default: RAM[DataAdr[7:2]] <= WriteData;
            endcase
        end
    end

    // Combinational Load Data Formatting (LB, LH, LW, LBU, LHU)
    always @(*) begin
        case (Store)
            3'b000: begin // LB - Load Byte (Signed)
                case (DataAdr[1:0])
                    2'b00: ReadData = {{24{word[7]}},   word[7:0]};
                    2'b01: ReadData = {{24{word[15]}},  word[15:8]};
                    2'b10: ReadData = {{24{word[23]}},  word[23:16]};
                    2'b11: ReadData = {{24{word[31]}},  word[31:24]};
                endcase
            end
            3'b001: begin // LH - Load Halfword (Signed)
                case (DataAdr[1])
                    1'b0: ReadData = {{16{word[15]}}, word[15:0]};
                    1'b1: ReadData = {{16{word[31]}}, word[31:16]};
                endcase
            end
            3'b010: ReadData = word; // LW - Load Word
            3'b100: begin // LBU - Load Byte (Unsigned)
                case (DataAdr[1:0])
                    2'b00: ReadData = {24'b0, word[7:0]};
                    2'b01: ReadData = {24'b0, word[15:8]};
                    2'b10: ReadData = {24'b0, word[23:16]};
                    2'b11: ReadData = {24'b0, word[31:24]};
                endcase
            end
            3'b101: begin // LHU - Load Halfword (Unsigned)
                case (DataAdr[1])
                    1'b0: ReadData = {16'b0, word[15:0]};
                    1'b1: ReadData = {16'b0, word[31:16]};
                endcase
            end
            default: ReadData = word;
        endcase
    end

endmodule