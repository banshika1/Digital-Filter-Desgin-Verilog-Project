module fir_tb;

reg clk = 0;
reg rst;
reg signed [7:0] x_in;
wire signed [15:0] y_out;

fir_filter uut (
    .clk(clk),
    .rst(rst),
    .x_in(x_in),
    .y_out(y_out)
);

// clock
always #5 clk = ~clk;

initial begin
    rst = 1;
    x_in = 0;
    #20 rst = 0;

    // input sequence
    #10 x_in = 1;
    #10 x_in = 2;
    #10 x_in = 3;
    #10 x_in = 4;
    #10 x_in = 5;
    #10 x_in = 0;

    #100 $finish;
end

endmodule