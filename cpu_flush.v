`include "alu.v"
`include "regfile.v"
`include "immgen.v"
`include "control.v"
`include "mem.v"
`include "if_id.v"
`include "id_ex.v"
`include "ex_mem.v"
`include "mem_wb.v"

module cpu_pipe (input clk, rst);
    // Fetch
    reg  [31:0] pc_f;
    wire [31:0] instr_f, pc_d, instr_d;
    // Decode
    wire reg_write_d, alu_src_d, mem_write_d, branch_d, jump_d;
    wire [1:0]  result_src_d;
    wire [2:0]  alu_op_d;
    wire [31:0] rd1_d, rd2_d, imm_d, rf_rd1, rf_rd2;
    // Execute
    wire reg_write_e, alu_src_e, mem_write_e, branch_e, jump_e, zero_e;
    wire [1:0]  result_src_e;
    wire [2:0]  alu_op_e;
    wire [31:0] pc_e, rd1_e, rd2_e, imm_e, alu_y_e;
    wire [4:0]  rs1_e, rs2_e, rd_e;
    // Memory
    wire reg_write_m, mem_write_m;
    wire [1:0]  result_src_m;
    wire [31:0] alu_y_m, wd_m, pc_m, mem_rd_m;
    wire [4:0]  rd_m;
    // Write back
    wire reg_write_w;
    wire [1:0]  result_src_w;
    wire [31:0] alu_y_w, mem_rd_w, pc_w;
    wire [4:0]  rd_w;

    wire pc_src_e = jump_e | (branch_e & zero_e);

    // Load-use: lw is in execute and the next instruction needs its result
    wire stall = (result_src_e == 2'b01) && (rd_e != 0) &&
                 (rd_e == instr_d[19:15] || rd_e == instr_d[24:20]);

    always @(posedge clk)
        if (rst)         pc_f <= 0;
        else if (!stall) pc_f <= pc_src_e ? pc_e + imm_e : pc_f + 4;

    imem im (.addr(pc_f), .instr(instr_f));

    if_id r1 (.clk(clk), .rst(rst), .stall(stall), .flush(pc_src_e),
        .pc_f(pc_f), .instr_f(instr_f), .pc_d(pc_d), .instr_d(instr_d));

    control ctl (.opcode(instr_d[6:0]), .funct3(instr_d[14:12]), .funct7b5(instr_d[30]),
        .reg_write(reg_write_d), .alu_src(alu_src_d), .mem_write(mem_write_d),
        .result_src(result_src_d), .branch(branch_d), .jump(jump_d), .alu_op(alu_op_d));

    wire [31:0] result_w = (result_src_w == 2'b01) ? mem_rd_w :
                           (result_src_w == 2'b10) ? pc_w + 4 : alu_y_w;

    regfile rf (.clk(clk), .we(reg_write_w), .rs1(instr_d[19:15]), .rs2(instr_d[24:20]),
        .rd(rd_w), .wd(result_w), .rd1(rf_rd1), .rd2(rf_rd2));

    // Pass a value being written back straight to decode
    assign rd1_d = (reg_write_w && rd_w != 0 && rd_w == instr_d[19:15]) ? result_w : rf_rd1;
    assign rd2_d = (reg_write_w && rd_w != 0 && rd_w == instr_d[24:20]) ? result_w : rf_rd2;

    immgen ig (.instr(instr_d), .imm(imm_d));

    id_ex r2 (.clk(clk), .rst(rst), .flush(stall | pc_src_e),
        .reg_write_d(reg_write_d), .alu_src_d(alu_src_d), .mem_write_d(mem_write_d),
        .branch_d(branch_d), .jump_d(jump_d),
        .result_src_d(result_src_d), .alu_op_d(alu_op_d),
        .pc_d(pc_d), .rd1_d(rd1_d), .rd2_d(rd2_d), .imm_d(imm_d),
        .rs1_d(instr_d[19:15]), .rs2_d(instr_d[24:20]), .rd_d(instr_d[11:7]),
        .reg_write_e(reg_write_e), .alu_src_e(alu_src_e), .mem_write_e(mem_write_e),
        .branch_e(branch_e), .jump_e(jump_e),
        .result_src_e(result_src_e), .alu_op_e(alu_op_e),
        .pc_e(pc_e), .rd1_e(rd1_e), .rd2_e(rd2_e), .imm_e(imm_e),
        .rs1_e(rs1_e), .rs2_e(rs2_e), .rd_e(rd_e));

    // Forwarding: take the newest value of rs1 and rs2
    wire [31:0] fwd_m = (result_src_m == 2'b10) ? pc_m + 4 : alu_y_m;

    wire [31:0] src_a = (reg_write_m && rd_m != 0 && rd_m == rs1_e) ? fwd_m :
                        (reg_write_w && rd_w != 0 && rd_w == rs1_e) ? result_w : rd1_e;
    wire [31:0] src_b = (reg_write_m && rd_m != 0 && rd_m == rs2_e) ? fwd_m :
                        (reg_write_w && rd_w != 0 && rd_w == rs2_e) ? result_w : rd2_e;

    alu al (.a(src_a), .b(alu_src_e ? imm_e : src_b), .op(alu_op_e),
        .y(alu_y_e), .zero(zero_e));

    ex_mem r3 (.clk(clk), .rst(rst),
        .reg_write_e(reg_write_e), .mem_write_e(mem_write_e), .result_src_e(result_src_e),
        .alu_y_e(alu_y_e), .wd_e(src_b), .pc_e(pc_e), .rd_e(rd_e),
        .reg_write_m(reg_write_m), .mem_write_m(mem_write_m), .result_src_m(result_src_m),
        .alu_y_m(alu_y_m), .wd_m(wd_m), .pc_m(pc_m), .rd_m(rd_m));

    dmem dm (.clk(clk), .we(mem_write_m), .addr(alu_y_m), .wd(wd_m), .rd(mem_rd_m));

    mem_wb r4 (.clk(clk), .rst(rst),
        .reg_write_m(reg_write_m), .result_src_m(result_src_m),
        .alu_y_m(alu_y_m), .mem_rd_m(mem_rd_m), .pc_m(pc_m), .rd_m(rd_m),
        .reg_write_w(reg_write_w), .result_src_w(result_src_w),
        .alu_y_w(alu_y_w), .mem_rd_w(mem_rd_w), .pc_w(pc_w), .rd_w(rd_w));
endmodule