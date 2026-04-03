module fir_filter(
    input clk,
    input rst,
    input signed [7:0] x_in,
    output reg signed [15:0] y_out
);

// coefficients
parameter b0 = 1;
parameter b1 = 2;
parameter b2 = 2;
parameter b3 = 1;

// shift registers (delay line)
reg signed [7:0] x1, x2, x3;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        x1 <= 0;
        x2 <= 0;
        x3 <= 0;
        y_out <= 0;
    end else begin
        // shift
        x3 <= x2;
        x2 <= x1;
        x1 <= x_in;

        // FIR equation
        y_out <= (b0 * x_in) +
                 (b1 * x1) +
                 (b2 * x2) +
                 (b3 * x3);
    end
end

endmodule