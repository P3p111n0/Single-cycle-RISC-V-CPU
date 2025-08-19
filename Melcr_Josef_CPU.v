`default_nettype none
module processor( input         clk, reset,
                  output [31:0] PC,
                  input  [31:0] instruction,
                  output        WE,
                  output [31:0] address_to_mem,
                  output [31:0] data_to_mem,
                  input  [31:0] data_from_mem
                );

    wire auipc_write, bbeq, bjal, bjalr, reg_write, mem_to_reg, mem_write;
    wire [3:0] alu_control;
    wire alu_src;
    wire [2:0] imm_control;
    
    ControlUnit control_unit(instruction, {auipc_write, bbeq, bjal, bjalr, reg_write, mem_to_reg, mem_write, alu_control, alu_src, imm_control});
    assign WE = mem_write;

    wire [31:0] immediate;
    Imm_Decode imm_decoder(instruction[31:7], imm_control, immediate);

    wire [31:0] pc_plus_4;
    wire [31:0] branch_target;
    wire branch_outcome;
    wire [31:0] pc_n;
    Mux2_1 pc_mux(pc_plus_4, branch_target, branch_outcome, pc_n);

    Register PC_Reg(pc_n, clk, PC, reset);
    
    Adder program_counter_adder(PC, 4, pc_plus_4);

    wire [31:0] pc_plus_immediate;
    Adder pc_plus_imm(PC, immediate, pc_plus_immediate);

    wire [31:0] rs1;
    wire [31:0] rs2;
    wire [31:0] res;
    wire [31:0] auipc_or_res;

    Mux2_1 auipc_mux(res, branch_target, auipc_write, auipc_or_res);
    Regs32 registers(instruction[19:15], instruction[24:20], instruction[11:7], auipc_or_res, clk, reg_write, rs1, rs2, reset);

    assign data_to_mem = rs2;

    wire [31:0] alu_src_b;
    Mux2_1 alu_src_b_mux(rs2, immediate, alu_src, alu_src_b);

    wire zero;
    wire [31:0] alu_result;
    ALU alu(rs1, alu_src_b, alu_control, alu_result, zero);
    assign address_to_mem = alu_result;

    Mux2_1 branch_target_mux(pc_plus_immediate, alu_result, bjalr, branch_target);

    wire branch_outcome_helper;
    wire bjalx;
    OR bjalx_or(bjal, bjalr, bjalx);
    AND branch_outcome_and(zero, bbeq, branch_outcome_helper);
    OR branch_outcome_or(branch_outcome_helper, bjalx, branch_outcome);

    wire [31:0] alu_or_pc;
    Mux2_1 pc_alu_out_mux(alu_result, pc_plus_4, bjalx, alu_or_pc);
    Mux2_1 data_or_mux_res(alu_or_pc, data_from_mem, mem_to_reg, res);

endmodule

// +   b0000
// -   b0001
// /   b0010
// &   b0011
// |   b0100
// <   b0101
// %   b0110
// phi b0111
// <<  b1000
// >>  b1001
// >>> b1010
module ALU(input signed [31:0] a, 
           input signed [31:0] b, 
           input [3:0] alu_control, 
           output reg signed [31:0] alu_result, 
           output reg zero);
    always @(*) begin
        case(alu_control)
            4'b0000 : alu_result = a + b;
            4'b0001 : alu_result = a - b;
            4'b0010 : alu_result = a / b;
            4'b0011 : alu_result = a & b;
            4'b0100 : alu_result = a | b;
            4'b0101 : alu_result = a < b;
            4'b0110 : alu_result = a % b;
            4'b0111 : alu_result = b;
            4'b1000 : alu_result = a << b;
            4'b1001 : alu_result = a >> b;
            4'b1010 : alu_result = a >>> b;
            default : alu_result = 'h01baba10;
        endcase
        if (alu_control == 5) 
            zero = alu_result ? 1 : 0;
        else 
            zero = alu_result ? 0 : 1;
    end
endmodule

//    field    | width
// -----------|----
// AuipcWrite | 1b
// BranchBeq  | 1b
// BranchJal  | 1b
// BranchJalr | 1b
// RegWrite   | 1b
// MemToReg   | 1b
// MemWrite   | 1b
// ALUControl | 4b
// ALUSrc     | 1b
// immControl | 3b
// -----------|----
//    total:  | 15 bits => out_control is 15 bits wide
module ControlUnit(input [31:0] instruction, output reg [14:0] out_control);
    always @(instruction) begin
        case(instruction[6:0]) // bits 6:0 contain the opcode
            7'b0000011: out_control = 15'b0_0_0_0_1_1_0_0000_1_000; // lw
            7'b0100011: out_control = 15'b0_0_0_0_0_0_1_0000_1_001; // sw
            7'b0110011: begin
                case(instruction[14:12]) // func3
                    3'b000: begin
                        case (instruction[31:25]) // func7, add or sub
                            7'b0000000: out_control = 15'b0_0_0_0_1_0_0_0000_0_000; // add
                            7'b0100000: out_control = 15'b0_0_0_0_1_0_0_0001_0_000; // sub
                            default: out_control = 0;
                            endcase
                    end
                    3'b010: out_control = 15'b0_0_0_0_1_0_0_0101_0_000; // slt
                    3'b110: begin
                        case (instruction[31:25]) // func7, 'or' or rem
                            7'b0000000: out_control = 15'b0_0_0_0_1_0_0_0100_0_000; // or
                            7'b0000001: out_control = 15'b0_0_0_0_1_0_0_0110_0_000; // rem
                            default: out_control = 0;
                            endcase
                    end
                    3'b111: out_control = 15'b0_0_0_0_1_0_0_0011_0_000; // and
                    3'b100: out_control = 15'b0_0_0_0_1_0_0_0010_0_000; // div
                    3'b001: out_control = 15'b0_0_0_0_1_0_0_1000_0_000; // sll
                    3'b101: begin
                        case (instruction[31:25]) // func7, srl or sra
                            7'b0000000: out_control = 15'b0_0_0_0_1_0_0_1001_0_000; // srl
                            7'b0100000: out_control = 15'b0_0_0_0_1_0_0_1010_0_000; // sra
                            default: out_control = 0;
                            endcase
                    end
                    default: out_control = 0;
                    endcase
                end
            7'b1100011: begin
                case(instruction[14:12]) // func3
                3'b000: out_control = 15'b0_1_0_0_0_0_0_0001_0_010; // beq
                3'b100: out_control = 15'b0_1_0_0_0_0_0_0101_0_010; // blt
                default: out_control = 0;
                endcase
            end
            7'b1101111: out_control = 15'b0_0_1_0_1_0_0_0000_0_100; // jal
            7'b1100111: out_control = 15'b0_0_0_1_1_0_0_0000_1_000; // jalr
            7'b0010011: out_control = 15'b0_0_0_0_1_0_0_0000_1_000; // addi
            7'b0110111: out_control = 15'b0_0_0_0_1_0_0_0111_1_011; // lui
            7'b0010111: out_control = 15'b1_0_0_0_1_0_0_0000_0_011; // auipc
            default: out_control = 0;
            endcase
    end
endmodule

// I b000
// S b001
// B b010
// U b011
// J b100
module Imm_Decode(input [24:0] imm, input [2:0] control, output reg [31:0] out);
    always @(*) begin
        case(control)
            3'b000 : out = {{20{imm[24]}}, imm[24:13]}; // I
            3'b001 : out = {{20{imm[24]}}, imm[24:18], imm[4:0]}; // S
            3'b010 : out = {{19{imm[24]}}, imm[24], imm[0], imm[23:18], imm[4:1], 1'b0}; // B
            3'b011 : out = {imm[24:5], 12'b0}; // U
            3'b100 : out = {{11{imm[24]}}, imm[24], imm[12:5], imm[13], imm[23:14], 1'b0}; // J
            default : out = 'h01deda10;
        endcase
    end
endmodule

module Mux2_1(input [31:0] a, input [31:0] b, input select, output reg [31:0] out);
    always @(*) begin
        out = select ? b : a;
    end
endmodule

module Register(input [31:0] in, input clk, output [31:0] out, input reset);
    reg [31:0] r;
    assign out = r;
    always @(posedge clk) begin
        if (reset) r = 0;
        else r = in;
    end
endmodule

module Regs32(input [4:0] a1, 
              input [4:0] a2, 
              input[4:0] a3, 
              input [31:0] wd3, 
              input clk, 
              input we3, 
              output [31:0] rd1, 
              output [31:0] rd2,
              input reset);
    reg [31:0] rf[31:0];
    assign rd1 = rf[a1];
    assign rd2 = rf[a2];
    
    always @(posedge clk) begin
        if (reset) rf[0] = 0;
        else if (we3 && a3 != 0) begin
            rf[a3] = wd3;
        end
    end
endmodule

module AND(input a, input b, output out);
    assign out = a && b;
endmodule

module OR(input a, input b, output out);
    assign out = a || b;
endmodule

module Adder(input [31:0] a, input [31:0] b, output [31:0] res);
    assign res = a + b;
endmodule

`default_nettype wire