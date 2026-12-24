module pwm_generator(
    input clk_5MHz,
    input reset_n,
    input [4:0] pulse_width,
    output reg clk_500Hz,
    output reg pwm_signal
);

    reg [12:0] counter_500Hz;
    reg [13:0] pwm_counter;

    always @(posedge clk_5MHz or negedge reset_n) begin

        if (!reset_n) begin
            counter_500Hz <= 13'd4999;
            pwm_counter   <= 14'd9999;
            clk_500Hz     <= 1'b0;
        end

        else begin

            // 5 MHz -> 500 Hz
            if (counter_500Hz == 13'd4999) begin
                counter_500Hz <= 13'd0;
                clk_500Hz <= ~clk_500Hz;
            end
            else begin
                counter_500Hz <= counter_500Hz + 1'b1;
            end

            // PWM counter: 10000 counts = 2 ms = 500 Hz
            if (pwm_counter == 14'd9999) begin
                pwm_counter <= 14'd0;
            end
            else begin
                pwm_counter <= pwm_counter + 1'b1;
            end

        end
    end

    // PWM duty-cycle generation
    always @(*) begin

        if (!reset_n)
            pwm_signal = 1'b0;

        else if (pwm_counter < (pulse_width * 14'd500))
            pwm_signal = 1'b1;

        else
            pwm_signal = 1'b0;

    end

endmodule