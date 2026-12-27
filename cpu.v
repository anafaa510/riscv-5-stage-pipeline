`include "alu.v"
`include "regfile.v"
`include "immgen.v"
`include "control.v"
`include "mem.v"

module cpu (input clk, rst);
    reg  [31:0] pc;
    wire [31:0] instr, rd1, rd2, imm, alu_y, mem_rd;
    wire        reg_write, alu_src, mem_write, branch, jump, zero;
    wire [1:0]  result_src;
    wire [2:0]  alu_op;

    imem im (.addr(pc), .instr(instr));

    control ctl (.opcode(instr[6:0]), .funct3(instr[14:12]), .funct7b5(instr[30]),
        .reg_write(reg_write), .alu_src(alu_src), .mem_write(mem_write),
        .result_src(result_src), .branch(branch), .jump(jump), .alu_op(alu_op));

    wire [31:0] result = (result_src == 2'b01) ? mem_rd :
                         (result_src == 2'b10) ? pc + 4 : alu_y;

    regfile rf (.clk(clk), .we(reg_write), .rs1(instr[19:15]), .rs2(instr[24:20]),
        .rd(instr[11:7]), .wd(result), .rd1(rd1), .rd2(rd2));

    immgen ig (.instr(instr), .imm(imm));

    alu al (.a(rd1), .b(alu_src ? imm : rd2), .op(alu_op), .y(alu_y), .zero(zero));

    dmem dm (.clk(clk), .we(mem_write), .addr(alu_y), .wd(rd2), .rd(mem_rd));

    always @(posedge clk)
        if (rst) pc <= 0;
        else     pc <= (jump | (branch & zero)) ? pc + imm : pc + 4;
endmodule