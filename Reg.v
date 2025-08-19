module Register(input [31:0] in, input clk, output reg [31:0] out);
    always @(posedge clk) begin
        out = in;
    end
endmodule

module test();
    reg [31:0] in;
    reg clk;
    wire [31:0] out;

    Register r(in, clk, out);

    initial begin
        $dumpfile("test.vcd");
        $dumpvars;

        clk = 0;

        #10

        in = 1000;

        #10

        in = 500;

        #10

        in = 1;

        #2

        $finish;
    end

    always #1 clk = ~clk;
    always @(out) #1 $display("Out = %d, time = %d", out, $time);

endmodule