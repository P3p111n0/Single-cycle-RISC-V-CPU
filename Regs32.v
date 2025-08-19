module Regs32(input [4:0] a1, 
              input [4:0] a2, 
              input[4:0] a3, 
              input [31:0] wd3, 
              input clk, 
              input we3, 
              output [31:0] rd1, 
              output [31:0] rd2);

    reg [31:0] rf[31:0];
    assign rd1 = rf[a1];
    assign rd2 = rf[a2];

    initial begin
        for (integer i = 0; i < 32; i = i + 1) begin
            rf[i] = 0;
        end
    end
    
    always @(posedge clk) begin
        if (we3 && a3 != 0) begin
            rf[a3] = wd3;
        end
    end
endmodule

module test();
    reg [4:0] a1, a2, a3;
    reg [31:0] wd3;
    reg clk, we3;
    wire [31:0] rd1, rd2;

    Regs32 regs(a1, a2, a3, wd3, clk, we3, rd1, rd2);

    initial begin
        $dumpfile("test.vcd");
        $dumpvars;

        clk = 0;
        a1 = 0;
        a2 = 1;
        a3 = 10;
        we3 = 1;
        wd3 = 1000;

        #10

        a2 = 10;
        we3 = 0;

        #10 

        we3 = 1;
        wd3 = 50;
        a3 = 2;

        #10

        a1 = 2;

        #10
        $finish;
    end

    always #1 clk = ~clk;

    always @(*) #1 $display ("Output changed: rd1 = %d, rd2 = %d, a1 = %d, a2 = %d, a3 = %d, wd3 = %d, we3 = %b.", rd1, rd2, a1, a2, a3, wd3, we3);

endmodule