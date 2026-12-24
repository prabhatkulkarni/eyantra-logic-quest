
/*
eYRC 2026-27: Logic Quest
Task 2A: SPI Master
SPI Mode 0, MSB first
*/

module t2a_spi
#(
    parameter CPOL             = 1'b0,
    parameter CPHA             = 1'b0,
    parameter LSB_FIRST        = 1'b0,
    parameter SPI_WORD_LENGTH  = 8,
    parameter HALF_PERIOD      = 25
)
(
    input wire clk_50MHz,
    input wire rst_n,

    input wire start,
    input wire [SPI_WORD_LENGTH-1:0] tx_data,
    input wire miso_input,

    output reg sclk_out,
    output reg cs_out,
    output reg mosi_output,

    output reg [SPI_WORD_LENGTH-1:0] rx_data,
    output reg busy
);

//////////////////DO NOT MAKE ANY CHANGES ABOVE THIS LINE //////////////////

// Optimized counter widths
localparam HALF_COUNT_WIDTH =
    (HALF_PERIOD <= 1) ? 1 : $clog2(HALF_PERIOD + 1);

localparam BIT_COUNT_WIDTH =
    (SPI_WORD_LENGTH <= 1) ? 1 : $clog2(SPI_WORD_LENGTH);

reg [HALF_COUNT_WIDTH-1:0] half_count;
reg [BIT_COUNT_WIDTH-1:0] bit_count;

reg [SPI_WORD_LENGTH-1:0] tx_shift;
reg [SPI_WORD_LENGTH-1:0] rx_shift;

always @(posedge clk_50MHz or negedge rst_n) begin
    if (!rst_n) begin
        sclk_out    <= 1'b0;
        cs_out      <= 1'b1;
        mosi_output <= 1'b0;
        rx_data     <= {SPI_WORD_LENGTH{1'b0}};
        busy        <= 1'b0;

        half_count  <= 0;
        bit_count   <= 0;
        tx_shift    <= 0;
        rx_shift    <= 0;
    end
    else begin

        // IDLE
        if (!busy) begin
            sclk_out <= 1'b0;
            cs_out   <= 1'b1;

            if (start) begin
                busy        <= 1'b1;
                cs_out      <= 1'b0;

                tx_shift    <= tx_data;
                rx_shift    <= 0;
                bit_count   <= 0;
                half_count  <= 0;

                // Present MSB immediately when transfer starts
                mosi_output <= tx_data[SPI_WORD_LENGTH-1];
            end
        end

        // TRANSFER
        else begin
            if (half_count == HALF_PERIOD) begin
                half_count <= 1;
                sclk_out   <= ~sclk_out;

                // SCLK currently low: scheduled rising edge
                if (sclk_out == 1'b0) begin
                    rx_shift <=
                        (rx_shift << 1) | miso_input;
                end

                // SCLK currently high: scheduled falling edge
                else begin
                    if (bit_count == SPI_WORD_LENGTH - 1) begin
                        // Final falling edge
                        sclk_out <= 1'b0;
                        cs_out   <= 1'b1;
                        busy     <= 1'b0;

                        // Publish complete received word
                        rx_data <= rx_shift;
                    end
                    else begin
                        // Advance to next transmit bit
                        tx_shift <= tx_shift << 1;

                        mosi_output <=
                            tx_shift[SPI_WORD_LENGTH-2];

                        bit_count <= bit_count + 1'b1;
                    end
                end
            end
            else begin
                half_count <= half_count + 1'b1;
            end
        end
    end
end

//////////////////DO NOT MAKE ANY CHANGES BELOW THIS LINE //////////////////

endmodule
