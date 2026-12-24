// reg_file.v - Register file with hardwired x0 = 0

module reg_file (
    input         clk,
    input         we3,
    input  [4:0]  wa3,
    input  [4:0]  ra1,
    input  [4:0]  ra2,
    input  [31:0] wd3,
    output [31:0] rd1,
    output [31:0] rd2
);

reg [31:0] rf [31:0];

integer i;
initial begin
    for (i = 0; i < 32; i = i + 1)
        rf[i] = 32'd0;
end

always @(posedge clk) begin
    if (we3 && (wa3 != 5'd0)) 
        rf[wa3] <= wd3;
end

// Explicitly force register 0 to always output 0
assign rd1 = (ra1 == 5'd0) ? 32'd0 : rf[ra1];
assign rd2 = (ra2 == 5'd0) ? 32'd0 : rf[ra2];

endmodule