module Mux2_1(input [31:0] a, input [31:0] b, input select, output reg [31:0] out);
    always @(*) begin
        out = select ? b : a;
    end
endmodule

module test();
    reg [31:0] a;
    reg [31:0] b;
    reg select;
    wire [31:0] out;

    Mux2_1 mux(a, b, select, out);

    initial begin
        $dumpfile("mux_text.vcd");
        $dumpvars;

        #10 
        a = 20;
        b = 30;
        select = 1;

        #10

        select = 0;
        b = 50;

        #10 

        select = 1;

        #10

        $finish;
    end

    always @(out) #1 $display("Out = %d", out);

endmodule