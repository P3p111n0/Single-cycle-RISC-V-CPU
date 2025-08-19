// I b000
// S b001
// B b010
// U b011
// J b100
module Imm_Decode(input [24:0] imm, input [2:0] control, output reg [31:0] out);
    always @(*) begin
        case(control)
            3'b000 : out = {{20{imm[24]}}, imm[24:13]}; // I
            3'b001 : out = {{20{imm[24]}}, imm[4:0] | (imm[24:18] << 5)}; // S
            3'b010 : out = {{19{imm[24]}}, (imm[24] << 12) | (imm[23:18] << 4) | (imm[4:1] << 1) | (imm[0] << 11)}; // B
            3'b011 : out = 0 | (imm[24:5] << 12); // U
            3'b100 : out = {{11{imm[20]}}, (imm[24] << 20) | (imm[23:14] << 1) | (imm[13] << 11) | (imm[12:5] << 12)}; // J
            default : out = 0;
        endcase
    end
endmodule