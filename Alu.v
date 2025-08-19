// + b0000
// - b0001
// / b0010
// & b0011
// | b0100
// < b0101
// % b0110
// phi b0111

module ALU(input signed [31:0] a, 
           input signed [31:0] b, 
           input [3:0] alu_control, 
           output reg signed [31:0] alu_result, 
           output reg zero);
    always @(a, b, alu_control) begin
        case(alu_control)
            4'b0000 : alu_result = a + b;
            4'b0001 : alu_result = a - b;
            4'b0010 : alu_result = a / b;
            4'b0011 : alu_result = a & b;
            4'b0100 : alu_result = a | b;
            4'b0101 : alu_result = a < b;
            4'b0110 : alu_result = a % b;
            4'b0111 : alu_result = b;
            default : alu_result = 0;
        endcase
        if (alu_control == 5) 
            zero = alu_result ? 1 : 0;
        else 
            zero = alu_result ? 0 : 1;
    end
endmodule

module test();
    reg [31:0] a;
    reg [31:0] b;
    reg [3:0] control;
    wire [31:0] out;
    wire zero;

    ALU alu(a, b, control, out, zero);

    initial begin
        $dumpfile("alu_test.vcd");
        $dumpvars;

        #10

        a = 5;
        b = 5;
        control = 0;

        #10

        control = 1;

        #10

        a = 10;
        b = 2;
        control = 2;

        #10

        a = 2;
        b = 1;
        control = 3;

        #10

        control = 4;

        #10


        a = 5;
        b = 10;
        control = 5;

        #10

        a = 10;

        #10

        b = 3;
        control = 6;

        #10

        b = 1000;
        control = 7;

        #10
        $finish;
    end

    always @(out) #1 $display("Out = %d, zero = %d, a = %d, b = %d, control = %d", out, zero, a, b, control);
endmodule