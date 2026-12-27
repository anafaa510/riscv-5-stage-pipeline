module id_ex (
    input clk, rst, flush,
    input reg_write_d, alu_src_d, mem_write_d, branch_d, jump_d,
    input [1:0] result_src_d,
    input [2:0] alu_op_d,
    input [31:0] pc_d, rd1_d, rd2_d, imm_d,
    input [4:0] rs1_d, rs2_d, rd_d,
    output reg reg_write_e, alu_src_e, mem_write_e, branch_e, jump_e,
    output reg [1:0] result_src_e,
    output reg [2:0] alu_op_e,
    output reg [31:0] pc_e, rd1_e, rd2_e, imm_e,
    output reg [4:0] rs1_e, rs2_e, rd_e
);
    always @(posedge clk)
        if (rst || flush) begin
            {reg_write_e, alu_src_e, mem_write_e, branch_e, jump_e} <= 0;
            {result_src_e, alu_op_e} <= 0;
            {pc_e, rd1_e, rd2_e, imm_e} <= 0;
            {rs1_e, rs2_e, rd_e} <= 0;
        end else begin
            {reg_write_e, alu_src_e, mem_write_e, branch_e, jump_e} <=
                {reg_write_d, alu_src_d, mem_write_d, branch_d, jump_d};
            {result_src_e, alu_op_e} <= {result_src_d, alu_op_d};
            {pc_e, rd1_e, rd2_e, imm_e} <= {pc_d, rd1_d, rd2_d, imm_d};
            {rs1_e, rs2_e, rd_e} <= {rs1_d, rs2_d, rd_d};
        end
endmodule